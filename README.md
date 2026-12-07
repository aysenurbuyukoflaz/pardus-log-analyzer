# Pardus Log Analyzer (Sistem Günlük Analiz ve Raporlama Aracı)

PARDUS işletim sistemi üzerinde çalışan sistem günlüklerini (`/var/log/auth.log`, `syslog` vb.) analiz eden, başarısız giriş denemelerini ve sık tekrarlanan hataları tespit ederek raporlayan modüler Bash sistem yönetim aracıdır.

## Tanıtım Videosu
* **YouTube Bağlantısı:** [Tanıtım Videosunu İzle](https://youtube.com/...) *(Video yüklendikten sonra link güncellenecektir)*

## Kurulum ve Bağımlılıklar

Araç **PARDUS** üzerinde test edilmiştir. Grafik ve terminal arayüzleri için `zenity` ve `whiptail` paketleri gereklidir:

```bash
sudo apt update
sudo apt install -y zenity whiptail cron
git clone [https://github.com/](https://github.com/)aysenurbuyukoflaz/pardus-log-analyzer.git
cd pardus-log-analyzer
chmod +x main.sh lib/*.sh ui/*.sh