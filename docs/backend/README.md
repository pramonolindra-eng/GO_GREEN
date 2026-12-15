# Backend — Laravel + Laragon (Go Green API)

Backend **sudah diimplementasikan** di `C:\laragon\www\go-green-api`.
Dokumen ini menjelaskan cara menjalankan, akun demo, dan status kontrak.

- Kontrak endpoint: [api-contract.md](./api-contract.md)
- Skema database: [schema.md](./schema.md)

## 1. Stack & prasyarat

| Kebutuhan | Versi |
|---|---|
| PHP | **>= 8.4.1** |
| Laravel | 13.x |
| Auth | Laravel Sanctum (Bearer token) |
| Database | MySQL 8 — `go_green` (Laragon) |
| Composer | 2.x |

> Laragon di mesin ini memakai MySQL 8.4 dan PHP 8.3. Karena Laravel 13
> membutuhkan PHP >= 8.4.1, jalankan `artisan` dengan PHP Herd 8.5 yang ada di
> PATH, atau tambahkan PHP 8.4+ ke Laragon.

## 2. Setup singkat

```powershell
cd C:\laragon\www\go-green-api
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
| Health | `GET /api/health` | ✅ |
| Auth | register, login, me, logout, forgot/reset password | ✅ |
| Dashboard | `GET /api/dashboard` | ✅ |
| Aktivitas | list/filter/search, upload multipart, detail | ✅ |
| Reward | list/filter, detail, redeem | ✅ |
| Riwayat | `GET /api/redemptions` | ✅ |
| Artikel | list/search/filter, detail, bookmark/unbookmark | ✅ |
| Profil | update profil, ganti password | ✅ |
| Notifikasi | list, tandai dibaca | ✅ |
| Pagination | semua list (`per_page` maks 100) | ✅ |
| Ledger poin | `point_transactions` + transaksi redeem | ✅ |
| Test | 34 feature test + Pint | ✅ |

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
