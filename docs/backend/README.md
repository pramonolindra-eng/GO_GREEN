# Backend â€” Laravel + Laragon (Go Green API)

Backend **sudah diimplementasikan** di folder [`backend/`](../../backend) pada repo ini.
Dokumen ini menjelaskan cara menjalankan, akun demo, dan status kontrak.

- Kontrak endpoint: [api-contract.md](./api-contract.md)
- Skema database: [schema.md](./schema.md)

## 1. Stack & prasyarat

| Kebutuhan | Versi |
|---|---|
| PHP | **>= 8.4.1** |
| Laravel | 13.x |
| Auth | Laravel Sanctum (Bearer token) |
| Database | MySQL 8 â€” `go_green` (Laragon) |
| Composer | 2.x |

> Laragon di mesin ini memakai MySQL 8.4 dan PHP 8.3. Karena Laravel 13
> membutuhkan PHP >= 8.4.1, jalankan `artisan` dengan PHP Herd 8.5 yang ada di
> PATH, atau tambahkan PHP 8.4+ ke Laragon.

## 2. Setup singkat

```powershell
cd backend
composer install
copy .env.example .env
php artisan key:generate
php artisan migrate --seed
php artisan storage:link
php artisan serve --host=0.0.0.0 --port=8000
```

Database dibuat sekali:

```sql
CREATE DATABASE go_green CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

## 3. Akun demo & data awal

| Email | Password |
|---|---|
| `rawr@gmail.com` | `password` |

Seeder menghasilkan: 1.250 poin, level **Eco Warrior**, 5 aktivitas
(3 verified, 1 pending, 1 rejected), 6 reward, 4 artikel, dan 2 notifikasi.
Data mengikuti `lib/data/dummy_data.dart` di repo aplikasi.

## 4. Status implementasi

| Area | Endpoint | Status |
|---|---|---|
| Health | `GET /api/health` | âœ… |
| Auth | register, login, me, logout, forgot/reset password | âœ… |
| Dashboard | `GET /api/dashboard` | âœ… |
| Aktivitas | list/filter/search, upload multipart, detail | âœ… |
| Reward | list/filter, detail, redeem | âœ… |
| Riwayat | `GET /api/redemptions` | âœ… |
| Artikel | list/search/filter, detail, bookmark/unbookmark | âœ… |
| Profil | update profil, ganti password | âœ… |
| Notifikasi | list, tandai dibaca | âœ… |
| Pagination | semua list (`per_page` maks 100) | âœ… |
| Ledger poin | `point_transactions` + transaksi redeem | âœ… |
| Test | 34 feature test + Pint | âœ… |

Semua route privat memakai middleware `auth:sanctum`.

## 5. Struktur aktual

```
app/
  Http/Controllers/Api/V1/
    AuthController.php DashboardController.php ActivityController.php
    RewardController.php RedemptionController.php ArticleController.php
    ProfileController.php NotificationController.php HealthController.php
  Http/Resources/        # bentuk JSON sesuai kontrak
  Services/
    PointService.php       # perubahan poin + ledger
    RedemptionService.php  # transaksi redeem, guard stok & poin
  Support/
    ApiResponse.php        # envelope sukses + pagination
    DateLabel.php          # label tanggal Indonesia
  Notifications/
    ResetPasswordNotification.php  # email berisi kode reset
routes/api.php
database/seeders/         # category, reward, article, demo user
tests/Feature/            # test kontrak per area
```

Catatan: notifikasi aplikasi memakai tabel `app_notifications` agar tidak
bentrok dengan tabel `notifications` bawaan Laravel (dipakai reset password).

## 6. Menjalankan & base URL

```powershell
php artisan serve --host=0.0.0.0 --port=8000
```

| Target Flutter | Base URL |
|---|---|
| Web / Windows | `http://127.0.0.1:8000/api` |
| Android emulator | `http://10.0.2.2:8000/api` |
| HP fisik (1 WiFi) | `http://<IP-LAN-PC>:8000/api` |
| iOS simulator | `http://127.0.0.1:8000/api` |

Catatan:
- Jangan pakai `localhost` di Android emulator.
- `--host=0.0.0.0` wajib untuk akses dari emulator/HP.
- `photo_url` mengikuti host request, jadi otomatis cocok dengan base URL app.
- CORS sudah aktif (`*` untuk development).

## 7. Reset password

Kode reset dikirim lewat email. Pada development `MAIL_MAILER=log`, jadi kode
bisa dibaca di `storage/logs/laravel.log`. Masukkan kode tersebut di layar
**Lupa/Reset Password** aplikasi.

## 8. Konvensi response

Sukses:

```json
{ "success": true, "message": "OK", "data": {} }
```

Validasi (422):

```json
{ "success": false, "message": "Data tidak valid.", "errors": { "photo": ["..."] } }
```

Bisnis (409/403):

```json
{ "success": false, "message": "Poin tidak cukup." }
```

Paginated:

```json
{
  "success": true,
  "data": [],
  "meta": { "current_page": 1, "per_page": 20, "total": 42, "last_page": 3 }
}
```

## 9. Test & style

```powershell
php artisan test
php vendor/bin/pint --test
```

## Verifikasi pengajuan otomatis (V1.0)

Alur pengajuan kini kamera langsung + GPS dan diputuskan oleh job Laravel melalui ML FastAPI. Status yang aktif adalah `processing`, `approved`, `rejected`, `resubmit_required`, dan `failed`; poin baru ditambahkan setelah `approved`. Jalankan queue worker dan ML service untuk memproses pengajuan. Lihat [automatic-verification.md](./automatic-verification.md) untuk setup, field API, model, database, testing, dan batasan spoofing.
