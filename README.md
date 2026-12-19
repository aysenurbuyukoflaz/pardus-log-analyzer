markdown

# Pardus Log Analyzer (Sistem Günlük Analiz ve Raporlama Aracı)
PARDUS işletim sistemi üzerinde çalışan sistem günlüklerini (`/var/log/auth.log`, `syslog` vb.) analiz eden, başarısız giriş denemelerini ve sık tekrarlanan hataları tespit ederek raporlayan modüler Bash sistem yönetim aracıdır.

## Tanıtım Videosu 
* **YouTube Bağlantısı:** [Tanıtım Videosunu İzle](https://youtu.be/rWxdsIm6ew0?si=1Qs1Kmd0P3Vy9HVb)

## Kurulum ve Bağımlılıklar
Araç PARDUS üzerinde test edilmiştir. Grafik ve terminal arayüzleri için `zenity` ve `whiptail` paketleri gereklidir:

```bash
sudo apt update
sudo apt install -y zenity whiptail cron
git clone [https://github.com/aysenurbuyukoflaz/pardus-log-analyzer.git](https://github.com/aysenurbuyukoflaz/pardus-log-analyzer.git)
cd pardus-log-analyzer
chmod +x main.sh lib/*.sh ui/*.sh
```


## Ekran Görüntüleri
### Komut Satırı (CLI) Analiz Çıktısı
![CLI Analiz](docs/screenshots/01_cli_analiz.png)

### Terminal Kullanıcı Arayüzü (TUI - Whiptail)
![TUI Menü](docs/screenshots/02_tui_menu.png)

### Grafik Kullanıcı Arayüzü (GUI - Zenity)
![GUI Arayüz](docs/screenshots/03_gui_arayuz.png)

### Üretilen Özet Rapor ve Cron Zamanlayıcı
![Rapor ve Cron](docs/screenshots/04_rapor_ve_cron.png)

## Zorunlu Özellikler Tablosu

| No | Özellik | Karşılandığı Dosya ve Satır | Açıklama |
| :--- | :--- | :--- | :--- |
| 1 | Üç çalışma kipi (CLI, TUI, GUI) | `main.sh` (satır 17, 39), `ui/cli.sh` (satır 40, 98), `ui/tui.sh` (satır 22), `ui/gui.sh` (satır 25) | `--cli`, `--tui`, `--gui` parametreleriyle kip seçimi ve ortak `lib/` fonksiyonlarının çağrılması |
| 2 | Cron ile zamanlama | `lib/cron.sh` (satır 5, 15), `ui/cli.sh` (satır 112, 115), `ui/tui.sh` (satır 56, 60), `ui/gui.sh` (satır 62, 66) | `add_cron_job` ve `remove_cron_job` fonksiyonlarıyla `crontab` görev yönetimi |
| 3 | Günlük (log) tutma | `lib/utils.sh` (satır 24, 30, 33, 35) | `log_action` fonksiyonuyla işlem ve hata kayıtlarının tarih damgasıyla dosyaya yazılması (`>>` ve `2>>`) |
| 4 | Fonksiyonlar (en az 3) | `lib/core.sh` (satır 3, 40), `lib/cron.sh` (satır 5, 15), `lib/utils.sh` (satır 7, 24, 40, 69) | `load_config`, `log_action`, `check_dependencies`, `validate_log_file`, `analyze_failed_logins`, `generate_summary_report`, `add_cron_job`, `remove_cron_job` |
| 5 | Koşul ve döngüler | `main.sh` (satır 17, 39), `lib/utils.sh` (satır 53), `ui/cli.sh` (satır 39–40, 98), `ui/tui.sh` (satır 7, 22, 28), `ui/gui.sh` (satır 8, 25, 30) | `if`, `case`, `while` ve `for` döngüsü kullanımı |
| 6 | Bash dizisi | `lib/utils.sh` (satır 42, 53, 60) | `local missing=()` dizisi ile eksik bağımlılıkların ve `tools` dizisinin kontrolü |
| 7 | Pipe zinciri (en az 3 komut) | `lib/core.sh` (satır 14–15, 66–67) | `grep -oE \| sort \| uniq -c \| sort -nr \| head -n 10` pipe zinciri |
| 8 | Düzenli ifade (Regex) | `lib/core.sh` (satır 14, 66) | `grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}'` ile IPv4 adresi ayrıştırma |
| 9 | Ayar dosyası | `config/settings.conf`, `lib/utils.sh` (satır 7), `main.sh` (satır 12) | `load_config` ile varsayılan ayarların okunması |
| 10 | Hata kontrolü | `main.sh` (satır 37), `lib/utils.sh` (satır 40, 69–80), `lib/core.sh` (satır 5, 20, 31, 42) | Bağımlılık kontrolü, dosya varlığı/okuma izni doğrulaması ve çıkış kodu denetimi (`\|\| return 1`, `\|\| exit 1`) |

