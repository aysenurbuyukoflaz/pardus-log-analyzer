#!/usr/bin/env bash

# Sistemde Zenity varsa onu kullan (PARDUS depolarında standarttır)
run_gui() {
    local current_log="$DEFAULT_LOG_FILE"
    local choice output

    while true; do
        choice=$(zenity --list \
            --title="Pardus Log Analiz ve Raporlama Aracı" \
            --text="Aktif Log Dosyası: <b>$current_log</b>\nLütfen yapmak istediğiniz işlemi seçin:" \
            --width=560 --height=360 \
            --column="Kod" --column="İşlem Açıklaması" \
            "1" "Log Dosyası Seç" \
            "2" "Başarısız Giriş ve IP Analizi" \
            "3" "En Sık Görülen Hata Mesajları" \
            "4" "Tarih ve Anahtar Kelimeye Göre Süz" \
            "5" "Özet Rapor Oluştur ve Dosyaya Yaz" \
            "6" "Otomatik Raporlamayı Cron'a Ekle (Saatlik)" \
            "7" "Otomatik Raporlamayı Cron'dan Kaldır" \
            "0" "Çıkış" 2>/dev/null)

        [[ $? -ne 0 || -z "$choice" || "$choice" == "0" ]] && break

        case "$choice" in
            1)
                local selected
                selected=$(zenity --file-selection --title="Analiz Edilecek Log Dosyasını Seçin" --filename="$current_log" 2>/dev/null)
                if [[ -n "$selected" ]]; then
                    if validate_log_file "$selected" >/dev/null 2>&1; then
                        current_log="$selected"
                        zenity --info --title="Dosya Seçildi" --text="Yeni hedef dosya:\n$current_log" --width=400 2>/dev/null
                    else
                        zenity --error --title="Erişim Hatası" --text="Dosya okunamıyor veya mevcut değil (Yetki gerekebilir)." --width=400 2>/dev/null
                    fi
                fi
                ;;
            2)
                output=$(analyze_failed_logins "$current_log" 2>&1)
                echo "$output" | zenity --text-info --title="Başarısız Giriş ve IP Analizi" --width=650 --height=420 --font="Monospace 10" 2>/dev/null
                ;;
            3)
                output=$(analyze_top_errors "$current_log" 2>&1)
                echo "$output" | zenity --text-info --title="En Sık Görülen Hata Mesajları" --width=650 --height=420 --font="Monospace 10" 2>/dev/null
                ;;
            4)
                local form_data d_pat k_word
                form_data=$(zenity --forms --title="Log Filtreleme" \
                    --text="Filtreleme ölçütlerini giriniz:" \
                    --add-entry="Tarih Deseni (Örn: Nov 28)" \
                    --add-entry="Anahtar Kelime (Örn: ssh)" 2>/dev/null) || continue
                d_pat=$(echo "$form_data" | cut -d'|' -f1)
                k_word=$(echo "$form_data" | cut -d'|' -f2)
                output=$(filter_logs "$current_log" "$d_pat" "$k_word" 2>&1)
                echo "$output" | zenity --text-info --title="Filtrelenmiş Kayıtlar" --width=700 --height=450 --font="Monospace 10" 2>/dev/null
                ;;
            5)
                output=$(generate_summary_report "$current_log" 2>&1)
                zenity --info --title="Özet Rapor" --text="$output" --width=450 2>/dev/null
                ;;
            6)
                output=$(add_cron_job "0 * * * *" "$current_log" 2>&1)
                zenity --info --title="Cron Zamanlama" --text="$output" --width=450 2>/dev/null
                ;;
            7)
                output=$(remove_cron_job 2>&1)
                zenity --info --title="Cron Kaldırma" --text="$output" --width=400 2>/dev/null
                ;;
        esac
    done
}