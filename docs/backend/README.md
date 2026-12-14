# Backend — Laravel + Laragon (Go Green API)

Dokumen ini jadi acuan backend. Client Flutter **tidak** memanggil API dulu sampai branch `feat/api-layer` dikerjakan, tapi kontraknya sudah dikunci di [api-contract.md](./api-contract.md).

## 1. Prasyarat

| Kebutuhan | Versi minimum |
|---|---|
| Laragon (Full) | PHP **8.2+**, MySQL 8 / MariaDB 10.6 |
| Composer | 2.x |
| Git | 2.x |

Cek di terminal Laragon:

```powershell
php -v
composer -V
mysql --version
```

## 2. Buat project

```powershell
cd C:\laragon\www
composer create-project laravel/laravel go-green-api
cd go-green-api
```

> Pakai Laravel versi stabil terbaru yang di-install Composer (12/13). Semua perintah di bawah kompatibel.

## 3. Database

1. Buka Laragon → **Database** (HeidiSQL/phpMyAdmin).
2. Buat database: `go_green` (utf8mb4_general_ci).

Edit `.env`:

```env
APP_NAME="Go Green API"
APP_URL=http://go-green-api.test

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=go_green
DB_USERNAME=root
DB_PASSWORD=
```

Lalu:

```powershell
php artisan key:generate
php artisan migrate
php artisan storage:link
```

## 4. API + Auth (Sanctum)

```powershell
php artisan install:api
```

Perintah ini memasang Sanctum + `routes/api.php` dan menambahkan `HasApiTokens` siap dipakai di model `User`.

Token-based auth (mobile Flutter):

```php
// login
$token = $user->createToken('mobile')->plainTextToken;
```

Semua route privat pakai middleware `auth:sanctum`.

## 5. Struktur folder yang disarankan

```
app/
  Http/
    Controllers/Api/V1/
      AuthController.php
      DashboardController.php
      ActivityController.php
      RewardController.php
      RedemptionController.php
      ArticleController.php
      ProfileController.php
      NotificationController.php
    Requests/
      LoginRequest.php
      StoreActivityRequest.php
      RedeemRewardRequest.php
      UpdateProfileRequest.php
    Resources/
      UserResource.php
      ActivityResource.php
      RewardResource.php
      ArticleResource.php
      RedemptionResource.php
  Models/
    User.php Activity.php Category.php Reward.php Redemption.php
    Article.php Bookmark.php Notification.php PointTransaction.php
  Services/
    PointService.php        # tambah/kurangi poin + ledger
    RedemptionService.php   # transaksi redeem, guard stok & poin
routes/
  api.php
```

## 6. Model + migration

```powershell
php artisan make:model Category -m
php artisan make:model Activity -m
php artisan make:model Reward -m
php artisan make:model Redemption -m
php artisan make:model Article -m
php artisan make:model Bookmark -m
php artisan make:model Notification -m
php artisan make:model PointTransaction -m
```

Detail kolom ada di [schema.md](./schema.md).

## 7. Seeder (biar data = DummyData sekarang)

Buat seeder agar aplikasi Flutter langsung punya data yang sama:

```powershell
php artisan make:seeder CategorySeeder
php artisan make:seeder RewardSeeder
php artisan make:seeder ArticleSeeder
php artisan make:seeder ActivitySeeder
php artisan db:seed
```

Isi seeder mengikuti `lib/data/dummy_data.dart` (5 aktivitas, 6 reward, 4 artikel).

## 8. Menjalankan

**Opsi A — virtual host Laragon (paling mudah):**

```
http://go-green-api.test/api/health
```

**Opsi B — artisan serve (untuk device fisik):**

```powershell
php artisan serve --host=0.0.0.0 --port=8000
```

Base URL dari sisi Flutter:

| Target | Base URL |
|---|---|
| Web / Windows | `http://go-green-api.test/api` atau `http://127.0.0.1:8000/api` |
| Android emulator | `http://10.0.2.2:8000/api` |
| HP fisik (1 WiFi) | `http://<IP-LAN-PC>:8000/api` (cek `ipconfig`) |
| iOS simulator | `http://127.0.0.1:8000/api` |

Catatan:
- Jangan pakai `localhost` di Android emulator.
- Untuk `php artisan serve` di HP fisik, izinkan port 8000 di Windows Firewall.
- CORS hanya perlu kalau target build **web**.

## 9. Konvensi response (dipakai Flutter)

Sukses:

```json
{ "success": true, "message": "OK", "data": { } }
```

Gagal validasi (422):

```json
{
  "success": false,
  "message": "Data tidak valid.",
  "errors": { "photo": ["Foto wajib diisi."] }
}
```

Gagal bisnis (409 / 403):

```json
{ "success": false, "message": "Poin tidak cukup." }
```

Paginated:

```json
{
  "success": true,
  "data": [ ],
  "meta": { "current_page": 1, "per_page": 20, "total": 42, "last_page": 3 }
}
```

## 10. Checklist backend selesai

- [ ] `GET /api/health` mengembalikan 200
- [ ] Login/register mengembalikan token
- [ ] Endpoint dashboard mengembalikan poin, level, statistik, 3 aktivitas terbaru
- [ ] Upload aktivitas multipart menyimpan foto ke `storage/app/public/activities` dan mengembalikan `photo_url`
- [ ] Redeem memotong poin + stok dalam satu DB transaction dan menolak double redeem
- [ ] Semua list punya pagination
- [ ] Seeder mengisi data yang sama dengan `DummyData`
- [ ] `php artisan test` untuk minimal: login, upload, redeem
