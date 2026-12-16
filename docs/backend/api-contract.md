# API Contract â€” Go Green v1

Kontrak ini **mengikuti key yang sudah dipakai UI** supaya tampilan tidak perlu dirombak.
Base URL: `{host}/api`

## 0. Aturan umum

- Auth: `Authorization: Bearer <token>` (Laravel Sanctum).
- Body: `application/json`, kecuali upload â†’ `multipart/form-data`.
- Semua tanggal ISO-8601 (`created_at`), plus `date` terformat untuk tampilan.
- Pagination default `per_page=20`, maksimal `100`.
- Response envelope & error mengikuti [`README.md#9-konvensi-response`](./README.md#9-konvensi-response).

### Resource

```jsonc
// User
{
  "id": 1,
  "name": "Fernando Kinansyah",
  "email": "rawr@gmail.com",
  "points": 1250,
  "level": "Eco Warrior",
  "total_activities": 24,
  "total_weight_kg": 18,
  "avatar_url": null
}
```

```jsonc
// Activity
{
  "id": 1,
  "category": "Plastik",
  "category_id": 1,
  "points": 20,
  "status": "verified",              // verified | pending | rejected
  "date": "10 Sep 2026",             // untuk tampilan
  "created_at": "2026-09-10T09:12:00+07:00",
  "description": "Kumpulkan botol plastik di sekitar rumah",
  "icon": "â™»ï¸",                      // fallback emoji (UI baru pakai ikon)
  "photo_url": "http://host/storage/activities/abc.jpg",
  "weight_kg": 1.5,
  "rejection_reason": null
}
```

```jsonc
// Reward
{
  "id": 1,
  "title": "Voucher GoPay 20K",
  "points": 500,
  "stock": 50,
  "image": "ðŸŽ",
  "image_url": null,
  "description": "Voucher saldo GoPay senilai Rp20.000",
  "can_redeem": true                 // dihitung dari poin user login
}
```

```jsonc
// Article
{
  "id": 1,
  "title": "Cara Memilah Sampah Rumah Tangga",
  "slug": "cara-memilah-sampah-rumah-tangga",
  "category": "Panduan",
  "readTime": "5 menit",
  "read_time_minutes": 5,
  "image": "ðŸ—‘ï¸",
  "image_url": null,
  "content": "â€¦",
  "published_at": "2026-09-01T08:00:00+07:00",
  "is_bookmarked": false
}
```

```jsonc
// Redemption
{
  "id": 10,
  "reward": { /* Reward */ },
  "points_spent": 500,
  "status": "completed",             // completed | cancelled
  "code": "GG-8F2K1",
  "created_at": "2026-09-12T10:00:00+07:00"
}
```

---

## 1. Auth â€” `AuthController`

| Method | Endpoint | Auth | Body / Query | Response |
|---|---|---|---|---|
| POST | `/api/auth/register` | â€“ | `name, email, password, password_confirmation` | `201 { token, user }` |
| POST | `/api/auth/login` | â€“ | `email, password` | `{ token, user }` |
| GET | `/api/auth/me` | âœ… | â€“ | `{ user }` |
| POST | `/api/auth/logout` | âœ… | â€“ | `204` |
| POST | `/api/auth/forgot-password` | â€“ | `email` | `{ message }` |
| POST | `/api/auth/reset-password` | â€“ | `email, token, password, password_confirmation` | `{ message }` |

Aturan:
- Login salah â†’ `422` dengan `errors.email`.
- Rate limit login: 5/menit per IP+email.
- Register otomatis membuat `points = 0`, `level = "Pemula"`.

---

## 2. Dashboard â€” `DashboardController`

| Method | Endpoint | Auth | Response |
|---|---|---|---|
| GET | `/api/dashboard` | âœ… | `{ user, stats, recent_activities }` |

```jsonc
{
  "success": true,
  "data": {
    "user": { /* User */ },
    "stats": {
      "total_activities": 24,
      "total_weight_kg": 18,
      "verified": 20,
      "pending": 3,
      "rejected": 1
    },
    "recent_activities": [ /* Activity x3 */ ]
  }
}
```

---

## 3. Aktivitas â€” `ActivityController`

| Method | Endpoint | Auth | Body / Query |
|---|---|---|---|
| GET | `/api/activities` | âœ… | `status?`, `search?`, `page`, `per_page` |
| POST | `/api/activities` | âœ… | multipart: `photo` (wajib), `category_id`, `description`, `weight_kg?` |
| GET | `/api/activities/{id}` | âœ… | â€“ |

Aturan upload:
- `photo`: jpg/jpeg/png/webp, maks **5 MB**, minimal 640px sisi terpendek.
- Simpan ke `storage/app/public/activities/{user_id}/`.
- Response `201` dengan `Activity` berstatus `pending`, `points` = estimasi (belum masuk saldo).
- `activity_history` dari Flutter memakai `status`, `date`, `description`, `points`, `icon`.

Status flow:

```
pending --(admin verifikasi)--> verified  => PointService::credit(user, points)
pending --(admin tolak)------> rejected  => rejection_reason wajib
```

---

## 4. Reward â€” `RewardController` & `RedemptionController`

| Method | Endpoint | Auth | Body / Query |
|---|---|---|---|
| GET | `/api/rewards` | âœ… | `search?`, `filter?` = `affordable` \| `cheapest` |
| GET | `/api/rewards/{id}` | âœ… | â€“ |
| POST | `/api/rewards/{id}/redeem` | âœ… | â€“ |
| GET | `/api/redemptions` | âœ… | `page`, `per_page` |

Redeem â€” wajib dalam `DB::transaction`:

1. Lock baris reward (`lockForUpdate`).
2. Tolak `409` jika `stock < 1` â†’ `"Stok reward habis."`
3. Tolak `409` jika `user.points < reward.points` â†’ `"Poin tidak cukup."`
4. Kurangi `stock`, kurangi `user.points`, catat `redemptions` + `point_transactions` (debit).
5. Buat `code` unik (mis. `GG-XXXXX`).

Response `201`:

```jsonc
{
  "success": true,
  "message": "Reward berhasil ditukar.",
  "data": { "redemption": { /* Redemption */ }, "user_points": 750 }
}
```

---

## 5. Artikel â€” `ArticleController`

| Method | Endpoint | Auth | Body / Query |
|---|---|---|---|
| GET | `/api/articles` | âœ… | `search?`, `category?`, `page` |
| GET | `/api/articles/{id}` | âœ… | â€“ |
| POST | `/api/articles/{id}/bookmark` | âœ… | â€“ |
| DELETE | `/api/articles/{id}/bookmark` | âœ… | â€“ |

`category` yang dipakai UI: `Panduan`, `Tips`, `Edukasi`.

---

## 6. Profil & notifikasi

| Method | Endpoint | Auth | Body |
|---|---|---|---|
| PATCH | `/api/profile` | âœ… | `name`, `email` |
| PATCH | `/api/profile/password` | âœ… | `current_password, password, password_confirmation` |
| GET | `/api/notifications` | âœ… | â€“ |
| PATCH | `/api/notifications/{id}/read` | âœ… | â€“ |

Ganti password wajib memverifikasi `current_password` â†’ `422` bila salah.

---

## 7. Health check

| Method | Endpoint | Auth | Response |
|---|---|---|---|
| GET | `/api/health` | â€“ | `{ "success": true, "data": { "status": "ok", "time": "..." } }` |

Dipakai Flutter untuk menampilkan status koneksi backend.

---

## 8. Pemetaan layar â†’ endpoint

| Layar Flutter | Endpoint |
|---|---|
| Splash | `GET /auth/me` (kalau ada token) |
| Login | `POST /auth/login`, `POST /auth/register`, `POST /auth/forgot-password` |
| Home | `GET /dashboard` |
| Upload Aktivitas | `POST /activities` (+ `GET /categories` jika perlu) |
| Riwayat Aktivitas | `GET /activities?status=` |
| Reward | `GET /rewards?filter=` |
| Detail Reward | `GET /rewards/{id}`, `POST /rewards/{id}/redeem` |
| Artikel | `GET /articles?category=&search=` |
| Detail Artikel | `GET /articles/{id}`, bookmark |
| Profil | `GET /auth/me`, `PATCH /profile`, `PATCH /profile/password`, `POST /auth/logout` |

## 9. Kode error

| Code | Kapan |
|---|---|
| 401 | Token tidak ada / kedaluwarsa |
| 403 | Bukan pemilik resource |
| 404 | Resource tidak ditemukan |
| 409 | Konflik bisnis (poin kurang, stok habis, reward sudah ditukar) |
| 422 | Validasi gagal (`errors` terisi) |
| 429 | Rate limit |
| 500 | Error server (jangan bocorkan stack trace di produksi) |

## Perubahan kontrak verifikasi otomatis V1.0

Untuk pengajuan sampah gunakan [workflow terbaru](./automatic-verification.md). `POST /api/activities` mewajibkan foto kamera, kategori, deskripsi, `captured_at`, `latitude`, `longitude`, `location_accuracy_m`, dan `location_captured_at`; `weight_kg` opsional. Tidak ada endpoint verifikasi admin. Status sekarang `processing | approved | rejected | resubmit_required | failed`; poin awal `0` dan Laravel menjadi satu-satunya pihak yang memberikan poin setelah hasil `approved`. `GET /api/categories` menyediakan kategori aktif beserta `base_points`.
