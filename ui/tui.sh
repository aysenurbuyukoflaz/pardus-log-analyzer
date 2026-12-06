#!/usr/bin/env bash

run_tui() {
    local current_log="$DEFAULT_LOG_FILE"
    local choice output

    while true; do
        choice=$(whiptail --title "Pardus Log Analiz Aracı (TUI)" \
            --menu "Aktif Log: $current_log\nBir işlem seçiniz:" 18 70 8 \
            "1" "Log Dosyası Seç / Değiştir" \
            "2" "Başarısız Giriş & IP Analizi" \
            "3" "En Sık Görülen Hata Mesajları" \
            "4" "Tarih ve Anahtar Kelime Filtrele" \
            "5" "Özet Rapor Oluştur ve Kaydet" \
            "6" "Cron Zamanlayıcı Ekle (Saatlik)" \
            "7" "Cron Zamanlayıcı Kaldır" \
            "0" "Çıkış" 3>&1 1>&2 2>&3)

        # İptal veya ESC basıldıysa çık
        [[ $? -ne 0 || "$choice" == "0" ]] && break

        case "$choice" in
            1)
                local new_path
                new_path=$(whiptail --title "Log Dosyası Seçimi" \
                    --inputbox "Analiz edilecek log dosyasının tam yolunu girin:" 10 65 "$current_log" 3>&1 1>&2 2>&3)
                if [[ $? -eq 0 && -n "$new_path" ]]; then
                    if validate_log_file "$new_path" >/dev/null 2>&1; then
                        current_log="$new_path"
                        whiptail --title "Başarılı" --msgbox "Aktif dosya güncellendi:\n$current_log" 8 60
                    else
                        whiptail --title "Hata" --msgbox "Dosya bulunamadı veya okuma izni yok:\n$new_path" 9 60
                    fi
                fi
                ;;
            2)
                output=$(analyze_failed_logins "$current_log" 2>&1)
                whiptail --title "Başarısız Giriş Analizi" --scrolltext --msgbox "$output" 20 75
                ;;
            3)
                output=$(analyze_top_errors "$current_log" 2>&1)
                whiptail --title "En Sık Hata Mesajları" --scrolltext --msgbox "$output" 20 75
                ;;
            4)
                local d_pat k_word
                d_pat=$(whiptail --title "Tarih Filtresi" --inputbox "Tarih deseni girin (Boş bırakılabilir, örn: Nov 28):" 10 60 3>&1 1>&2 2>&3) || continue
                k_word=$(whiptail --title "Kelime Filtresi" --inputbox "Anahtar kelime girin (Boş bırakılabilir, örn: ssh):" 10 60 3>&1 1>&2 2>&3) || continue
                output=$(filter_logs "$current_log" "$d_pat" "$k_word" 2>&1)
                whiptail --title "Filtreleme Sonuçları" --scrolltext --msgbox "$output" 22 78
                ;;
            5)
                output=$(generate_summary_report "$current_log" 2>&1)
                whiptail --title "Rapor Sonucu" --msgbox "$output" 10 65
                ;;
            6)
                output=$(add_cron_job "0 * * * *" "$current_log" 2>&1)
                whiptail --title "Cron Zamanlama" --msgbox "$output" 10 65
                ;;
            7)
                output=$(remove_cron_job 2>&1)
                whiptail --title "Cron Kaldırma" --msgbox "$output" 10 60
                ;;
        esac
    done
}