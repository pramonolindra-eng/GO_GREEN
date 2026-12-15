# Go Green

Aplikasi mobile Flutter untuk mendorong kebiasaan ramah lingkungan melalui pencatatan aktivitas pemilahan sampah, sistem poin, penukaran reward, dan artikel edukasi.

## Fitur Utama

- **Autentikasi & Sesi**: Splash check sesi otomatis, Login, Daftar akun, Lupa Password, dan Reset Password dengan persistensi lokal (`shared_preferences`).
- **Beranda (Home)**: Kartu poin dan level (`Pemula`, `Penjaga Bumi`, `Eco Warrior`), statistik aktivitas & berat sampah, filter kategori, aksi terbaru, serta ringkasan notifikasi.
- **Upload Aktivitas**: Ambil foto dari kamera/galeri (`image_picker`), pilih kategori sampah, isi perkiraan berat (kg) & deskripsi tervalidasi, dan pantau status verifikasi.
- **Riwayat & Detail Aktivitas**: Ringkasan status (`Terverifikasi`, `Menunggu`, `Ditolak`), pencarian, filter tab status, dan detail aktivitas (termasuk foto bukti dan alasan penolakan).
- **Reward & Riwayat Penukaran**: Filter reward (`Semua`, `Terjangkau`, `Termurah`), guard stok & poin saat redeem, serta riwayat voucher lengkap dengan kode yang bisa disalin.
- **Artikel Edukasi**: Pencarian & filter kategori (`Semua`, `Panduan`, `Tips`, `Edukasi`, `Tersimpan`), bookmark tersimpan lokal/API, dan bagikan ringkasan artikel.
- **Profil & Notifikasi**: Edit profil, ganti password, daftar notifikasi dengan status baca, bantuan, tentang aplikasi, dan konfirmasi logout.

## Teknologi

- **Flutter / Dart** (`>=3.0.0 <4.0.0`)
- **State Management**: `provider` (`AppStore` berbasis `ChangeNotifier`)
- **HTTP Client**: `http` (`ApiClient`, `GoGreenApi`, `ApiException`)
- **Persistensi Lokal**: `shared_preferences` (profil, bookmark, notifikasi) + `flutter_secure_storage` (token auth)
- **Media & UI**: `image_picker`, `google_fonts`

## Cara Menjalankan

### 1. Mode Demo / Offline (Default)

Tanpa server backend, aplikasi otomatis memakai `SeedData` dan menyimpan sesi, profil, serta bookmark secara lokal:

```bash
flutter pub get
flutter run
```

Di mode demo, login menerima email dan password apa pun yang valid (password minimal 6 karakter).

### 2. Mode Live API (Laravel Backend)

Backend sudah tersedia di `C:\laragon\www\go-green-api` (Laravel 13 + Sanctum + MySQL `go_green`).
Panduan setup/run ada di [docs/backend/README.md](docs/backend/README.md), kontrak lengkap di:

- [docs/backend/api-contract.md](docs/backend/api-contract.md)
- [docs/backend/schema.md](docs/backend/schema.md)

Akun demo backend: `rawr@gmail.com` / `password`.

Jalankan backend:

```powershell
cd C:\laragon\www\go-green-api
php artisan serve --host=0.0.0.0 --port=8000
```

Lalu jalankan aplikasi dengan flag `USE_LIVE_API`:

```bash
# Menggunakan default host per platform (Android emulator: 10.0.2.2:8000/api, Desktop/iOS: 127.0.0.1:8000/api)
flutter run --dart-define=USE_LIVE_API=true

# Atau tentukan base URL custom (misalnya HP fisik dalam 1 WiFi)
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api
```

Catatan development: Android debug/profile mengizinkan HTTP lokal (`usesCleartextTraffic`) dan iOS mengizinkan local networking. Untuk build release gunakan HTTPS.

## Pengujian & Analisis

```bash
flutter analyze
flutter test
```
