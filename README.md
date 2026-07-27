# Platform Triase Forensik Memori

Platform desktop berbasis Python untuk menjalankan enam plugin Volatility 3,
menganalisis artefak memori Windows, dan menampilkan hasil triase melalui GUI.

Platform ditujukan untuk Kali Linux di WSL 2. Analisis dan file memory dump tetap
berada di perangkat pengguna. Koneksi internet diperlukan saat instalasi awal dan
dapat diperlukan ketika Volatility pertama kali mengambil simbol Windows yang
belum tersedia di cache lokal.

## Persyaratan

- Windows 10 Build 19044 atau lebih baru, atau Windows 11.
- WSL 2 dan WSLg untuk menampilkan GUI Linux.
- Kali Linux pada WSL.
- Koneksi internet saat instalasi.
- File memory dump Windows berformat `.raw`, `.dmp`, `.mem`, atau `.vmem`.

Dokumentasi resmi:

- [Instalasi WSL](https://learn.microsoft.com/windows/wsl/install)
- [Menjalankan aplikasi GUI Linux melalui WSL](https://learn.microsoft.com/windows/wsl/tutorials/gui-apps)

## Instalasi pada perangkat baru

### 1. Siapkan WSL dan Kali Linux

Buka PowerShell sebagai Administrator:

```powershell
wsl --install -d kali-linux
wsl --update
```

Restart Windows apabila diminta. Setelah Kali Linux dibuka untuk pertama kali,
buat username dan password Linux. Password tersebut digunakan ketika perintah
`sudo` meminta autentikasi.

Jika WSL dan Kali sudah terpasang, langkah ini tidak perlu diulang.

### 2. Unduh platform dari GitHub

Jalankan seluruh perintah berikut di terminal Kali Linux, bukan di PowerShell:

```bash
sudo apt-get update
sudo apt-get install -y git
cd ~
git clone https://github.com/kvnsiburian/forensic-triase.git
cd forensic-triase
chmod +x install.sh run.sh
```

### 3. Pasang dependensi

Masih dari folder `forensic-triase`, jalankan:

```bash
./install.sh
```

Installer akan:

1. memasang Python, `venv`, dan Tkinter;
2. membuat virtual environment `.venv`;
3. memasang Volatility 3 dan `openpyxl`;
4. memverifikasi seluruh dependensi; dan
5. memasang perintah global `triase`.

Menjalankan installer lagi tidak membuat salinan virtual environment baru.
Dependensi akan diperiksa dan diperbarui di folder `.venv` yang sama.

### 4. Buka GUI

Setelah muncul pesan `Instalasi berhasil`, jalankan dari folder mana pun:

```bash
triase
```

Alternatifnya, dari folder repository:

```bash
./run.sh
```

Pada GUI, pilih file memory dump, pilih mode analisis, lalu mulai analisis.
Durasi bergantung pada ukuran dump dan kemampuan perangkat.

## Pemeriksaan instalasi

Perintah berikut dapat digunakan bila ingin memverifikasi instalasi tanpa
menjalankan analisis:

```bash
cd ~/forensic-triase
./.venv/bin/python -c "import tkinter, openpyxl, volatility3; print('OK')"
./.venv/bin/vol --help
readlink -f /usr/local/bin/triase
```

Perintah terakhir seharusnya menunjuk ke `run.sh` di folder repository.

## Memperbarui platform

```bash
cd ~/forensic-triase
git pull
./install.sh
```

Jika folder repository dipindahkan, jalankan kembali `./install.sh` dari lokasi
baru agar launcher `triase` diperbarui.

## Pemecahan masalah

### `triase: command not found`

Jalankan platform langsung dan pasang ulang launchernya:

```bash
cd ~/forensic-triase
./run.sh
./install.sh
```

### `Platform belum dipasang`

Virtual environment belum tersedia atau tidak lengkap:

```bash
cd ~/forensic-triase
./install.sh
```

### `Lingkungan grafis tidak terdeteksi`

Jalankan berikut dari PowerShell, kemudian buka kembali Kali:

```powershell
wsl --update
wsl --shutdown
```

Pastikan distro memakai WSL 2:

```powershell
wsl --list --verbose
```

### Volatility gagal menemukan simbol Windows

Pastikan internet tersedia pada analisis pertama. Simbol dan cache yang berhasil
diperoleh Volatility akan menggunakan folder `cache` milik repository. Paket
simbol tambahan dapat ditempatkan di folder `symbols`.

## Catatan untuk pengujian installer

Opsi berikut memasang seluruh dependensi tanpa mengubah launcher global. Opsi ini
berguna ketika menguji installer dari salinan repository:

```bash
./install.sh --no-launcher
```
