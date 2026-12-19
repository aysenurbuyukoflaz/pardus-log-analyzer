````markdown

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

````

GitHub üzerinden kalem (**Edit**) simgesine tıklayıp yapıştırdıktan sonra **Commit changes** diyerek kaydedebilirsiniz. *(Bilgisayarınızdaki yerel klasörle senkron kalması için daha sonra PowerShell'de `git pull` çalıştırmanız yeterlidir.)*
