#!/usr/bin/env bash

show_cli_help() {
    cat << 'EOF'
Kullanım: ./main.sh [KİP] [SEÇENEKLER]

Çalışma Kipleri:
  --cli                 Komut satırı kipi (Varsayılan)
  --tui                 Terminal arayüzü (whiptail)
  --gui                 Grafik arayüz (Zenity / YAD)

CLI Seçenekleri:
  -f, --file <dosya>    Analiz edilecek log dosyası (Varsayılan: settings.conf)
  -a, --failed          Başarısız giriş denemelerini ve IP adreslerini analiz et
  -e, --errors          En sık görülen hata mesajlarını listele
  --filter              Kayıtları tarih veya anahtar kelimeye göre süz
  -d, --date <desen>    Filtreleme için tarih deseni (Örn: "Nov 28")
  -k, --keyword <kelime> Filtreleme için anahtar kelime (Örn: "ssh")
  -r, --report          Özet analiz raporunu dosyaya kaydet
  --cron-add [zaman]    Otomatik raporlamayı crontab'a ekle (Varsayılan: "0 * * * *")
  --cron-remove         Otomatik raporlama görevini crontab'dan kaldır
  --cron-status         Aktif zamanlanmış görevi göster
  -h, --help            Bu yardım mesajını göster
EOF
}

run_cli() {
    local target_file="$DEFAULT_LOG_FILE"
    local action=""
    local date_pattern=""
    local keyword=""
    local cron_schedule="0 * * * *"

    if [[ $# -eq 0 ]]; then
        show_cli_help
        return 0
    fi

    while [[ $# -gt 0 ]]; do
        case "$1" in
            -f|--file)
                target_file="$2"
                shift 2
                ;;
            -a|--failed)
                action="failed"
                shift
                ;;
            -e|--errors)
                action="errors"
                shift
                ;;
            --filter)
                action="filter"
                shift
                ;;
            -d|--date)
                date_pattern="$2"
                shift 2
                ;;
            -k|--keyword)
                keyword="$2"
                shift 2
                ;;
            -r|--report)
                action="report"
                shift
                ;;
            --cron-add)
                action="cron_add"
                if [[ -n "$2" && "$2" != -* ]]; then
                    cron_schedule="$2"
                    shift 2
                else
                    shift
                fi
                ;;
            --cron-remove)
                action="cron_remove"
                shift
                ;;
            --cron-status)
                action="cron_status"
                shift
                ;;
            -h|--help)
                show_cli_help
                return 0
                ;;
            *)
                echo "Hata: Bilinmeyen parametre '$1'" >&2
                show_cli_help
                return 1
                ;;
        esac
    done

    case "$action" in
        failed)
            analyze_failed_logins "$target_file"
            ;;
        errors)
            analyze_top_errors "$target_file"
            ;;
        filter)
            filter_logs "$target_file" "$date_pattern" "$keyword"
            ;;
        report)
            generate_summary_report "$target_file"
            ;;
        cron_add)
            add_cron_job "$cron_schedule" "$target_file"
            ;;
        cron_remove)
            remove_cron_job
            ;;
        cron_status)
            show_cron_status
            ;;
        *)
            echo "Hata: Bir işlem parametresi belirtmelisiniz (Örn: --failed, --report)." >&2
            return 1
            ;;
    esac
}