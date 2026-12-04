#!/usr/bin/env bash

# Proje kök dizinini dinamik olarak belirle
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Yapılandırma dosyasını yükle
load_config() {
    local config_file="${PROJECT_ROOT}/config/settings.conf"
    if [[ -f "$config_file" ]]; then
        # shellcheck source=/dev/null
        source "$config_file"
    else
        echo "[HATA] Yapılandırma dosyası bulunamadı: $config_file" >&2
        exit 1
    fi

    # Göreli yolları mutlak yola çevir (cron çalışması için zorunlu)
    [[ "$DEFAULT_LOG_FILE" == ./* ]] && DEFAULT_LOG_FILE="${PROJECT_ROOT}/${DEFAULT_LOG_FILE#./}"
    [[ "$REPORT_DIR" == ./* ]] && REPORT_DIR="${PROJECT_ROOT}/${REPORT_DIR#./}"
    [[ "$APP_LOG_FILE" == ./* ]] && APP_LOG_FILE="${PROJECT_ROOT}/${APP_LOG_FILE#./}"
}

# İşlem ve hata loglama fonksiyonu (>> ve 2>> kullanımı)
log_action() {
    local level="$1"
    local message="$2"
    local timestamp
    timestamp=$(date "+%Y-%m-%d %H:%M:%S")

    mkdir -p "$(dirname "$APP_LOG_FILE")" 2>>"$APP_LOG_FILE"

    if [[ "$level" == "ERROR" ]]; then
        echo "[$timestamp] [ERROR] $message" >>"$APP_LOG_FILE" 2>&1
    else
        echo "[$timestamp] [$level] $message" >>"$APP_LOG_FILE"
    fi
}

# Gerekli komut satırı araçlarını kontrol et
check_dependencies() {
    local mode="${1:-cli}"
    local missing=()
    local tools=("awk" "grep" "sed" "crontab")

    if [[ "$mode" == "tui" ]]; then
        tools+=("whiptail")
    elif [[ "$mode" == "gui" ]]; then
        if ! command -v zenity >/dev/null 2>&1 && ! command -v yad >/dev/null 2>&1; then
            missing+=("zenity (veya yad)")
        fi
    fi

    for tool in "${tools[@]}"; do
        if ! command -v "$tool" >/dev/null 2>&1; then
            missing+=("$tool")
        fi
    done

    if [[ ${#missing[@]} -gt 0 ]]; then
        log_action "ERROR" "Eksik bağımlılıklar: ${missing[*]}"
        echo "Hata: Eksik araçlar tespit edildi -> ${missing[*]}" >&2
        echo "Kurulum komutu: sudo apt update && sudo apt install -y ${missing[*]}" >&2
        return 1
    fi
    return 0
}

# Log dosyasının varlığını ve okuma iznini doğrula
validate_log_file() {
    local target_file="$1"
    if [[ -z "$target_file" ]]; then
        log_action "ERROR" "Log dosyası yolu boş belirtildi."
        echo "Hata: Analiz edilecek dosya yolu belirtilmedi." >&2
        return 1
    elif [[ ! -e "$target_file" ]]; then
        log_action "ERROR" "Dosya bulunamadı: $target_file"
        echo "Hata: '$target_file' dosyası mevcut değil." >&2
        return 1
    elif [[ ! -r "$target_file" ]]; then
        log_action "ERROR" "Okuma izni reddedildi: $target_file"
        echo "Hata: '$target_file' dosyasını okumak için yetkiniz yok (sudo ile çalıştırın)." >&2
        return 1
    fi
    return 0
}