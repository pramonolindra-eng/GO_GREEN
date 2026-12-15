# Go Green API

Backend Laravel untuk aplikasi mobile **Go Green**. Menyediakan autentikasi token
(Sanctum), dashboard, aktivitas + upload foto, reward & penukaran poin, artikel +
bookmark, profil, serta notifikasi.

Kontrak API lengkap ada di repo aplikasi:
[`docs/backend/api-contract.md`](https://github.com/pramonolindra-eng/GO_GREEN/blob/main/docs/backend/api-contract.md).

## Stack

| Komponen | Versi |
|---|---|
| PHP | >= 8.4.1 (di mesin ini: Herd PHP 8.5) |
| Laravel | 13.x |
| Auth | Laravel Sanctum (Bearer token) |
| Database | MySQL 8 (`go_green`) via Laragon |
| Storage | disk `public` + symlink `storage:link` |

> Laragon di mesin ini menyediakan MySQL 8.4 dan PHP 8.3. Karena Laravel 13
> membutuhkan PHP >= 8.4.1, jalankan `artisan` dengan PHP Herd 8.5
> (`php` di PATH) atau tambahkan PHP 8.4+ ke Laragon.

## Setup

```powershell
cd backend
composer install
copy .env.example .env
php artisan key:generate
php artisan migrate --seed
php artisan storage:link
php artisan serve --host=0.0.0.0 --port=8000
```

Buat database lebih dulu jika belum ada:

```sql
CREATE DATABASE go_green CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

## Akun demo

| Email | Password |
|---|---|
| `rawr@gmail.com` | `password` |

Data awal: 1.250 poin, level **Eco Warrior**, 5 aktivitas, 6 reward, 4 artikel,
2 notifikasi.

## Endpoint

Semua response memakai envelope:

```json
{ "success": true, "message": "OK", "data": {}, "meta": {} }
```

Error validasi (`422`):

```json
{ "success": false, "message": "Data tidak valid.", "errors": { "email": ["..."] } }
```

| Method | Endpoint | Auth |
|---|---|---|
| GET | `/api/health` | – |
| POST | `/api/auth/register` | – |
| POST | `/api/auth/login` | – (throttle 5/menit) |
| POST | `/api/auth/forgot-password` | – |
| POST | `/api/auth/reset-password` | – |
| GET | `/api/auth/me` | Bearer |
| POST | `/api/auth/logout` | Bearer |
| GET | `/api/dashboard` | Bearer |
| GET/POST | `/api/activities` | Bearer |
| GET | `/api/activities/{id}` | Bearer |
| GET | `/api/rewards` | Bearer |
| GET | `/api/rewards/{id}` | Bearer |
| POST | `/api/rewards/{id}/redeem` | Bearer |
| GET | `/api/redemptions` | Bearer |
| GET | `/api/articles` | Bearer |
| GET | `/api/articles/{id}` | Bearer |
| POST/DELETE | `/api/articles/{id}/bookmark` | Bearer |
| PATCH | `/api/profile` | Bearer |
| PATCH | `/api/profile/password` | Bearer |
| GET | `/api/notifications` | Bearer |
| PATCH | `/api/notifications/{id}/read` | Bearer |

Kode reset password dikirim lewat email. Pada development `MAIL_MAILER=log`,
jadi kode bisa dibaca di `storage/logs/laravel.log`.

## Menghubungkan aplikasi Flutter

Emulator Android:

```bash
flutter run --dart-define=USE_LIVE_API=true \
  --dart-define=API_BASE_URL=http://10.0.2.2:8000/api
```

HP fisik (satu WiFi):

```bash
flutter run --dart-define=USE_LIVE_API=true \
  --dart-define=API_BASE_URL=http://192.168.x.x:8000/api
```

`php artisan serve --host=0.0.0.0` wajib dipakai agar bisa diakses dari
emulator/HP. URL foto aktivitas mengikuti host request, jadi otomatis cocok
dengan base URL yang dipakai aplikasi.

## Test & style

```powershell
php artisan test
php vendor/bin/pint --test
```

## Struktur penting

```
app/Http/Controllers/Api/V1   controller per resource
app/Http/Resources            transformasi JSON sesuai kontrak
app/Services                  PointService (ledger poin), RedemptionService
app/Support                   ApiResponse, DateLabel
database/seeders              data demo (kategori, reward, artikel, user)
tests/Feature                 test kontrak API
```

Saldo poin disimpan di `users.points` dan setiap perubahan dicatat di
`point_transactions` (ledger). Notifikasi aplikasi memakai tabel
`app_notifications` agar tidak bentrok dengan tabel `notifications` bawaan
Laravel untuk reset password.
