#!/usr/bin/env bash

# Kök dizini belirle ve ortak kütüphaneleri yükle
BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "${BASE_DIR}/lib/utils.sh"
source "${BASE_DIR}/lib/core.sh"
source "${BASE_DIR}/lib/cron.sh"

# Yapılandırma ayarlarını yükle
load_config

# Parametre verilmezse varsayılan olarak CLI yardımını göster
MODE="cli"
if [[ $# -gt 0 ]]; then
    case "$1" in
        --cli)
            MODE="cli"
            shift
            ;;
        --tui)
            MODE="tui"
            shift
            ;;
        --gui)
            MODE="gui"
            shift
            ;;
        -h|--help)
            MODE="cli"
            ;;
    esac
fi

# Seçilen arayüz için bağımlılıkları kontrol et ve başlat
check_dependencies "$MODE" || exit 1

case "$MODE" in
    cli)
        source "${BASE_DIR}/ui/cli.sh"
        run_cli "$@"
        ;;
    tui)
        source "${BASE_DIR}/ui/tui.sh"
        run_tui
        ;;
    gui)
        source "${BASE_DIR}/ui/gui.sh"
        run_gui
        ;;
    *)
        echo "Geçersiz çalışma kipi: $MODE" >&2
        exit 1
        ;;
esac