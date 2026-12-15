# Skema Database — Go Green v1

MySQL 8 / MariaDB 10.6, charset `utf8mb4`.
Saldo poin disimpan di `users.points` (cache) **dan** dicatat di `point_transactions` (ledger/audit).

## Ringkasan relasi

```
users 1─n activities n─1 categories
users 1─n redemptions n─1 rewards
users 1─n point_transactions
users 1─n bookmarks n─1 articles
users 1─n app_notifications
```

## Tabel

### `users`
| Kolom | Tipe | Catatan |
|---|---|---|
| id | bigIncrements | PK |
| name | string(100) | |
| email | string | unique |
| password | string | hashed |
| points | integer | default 0, cache saldo |
| level | string(30) | default `Pemula`; `Eco Warrior` jika poin ≥ 1000 |
| total_weight_kg | decimal(8,2) | default 0, dari aktivitas verified |
| avatar_path | string nullable | |
| email_verified_at | timestamp nullable | |
| timestamps | | |

### `categories`
| Kolom | Tipe | Catatan |
|---|---|---|
| id | bigIncrements | |
| name | string(50) | Plastik, Organik, Kertas, Elektronik, Logam |
| slug | string(50) | unique |
| icon | string(20) | emoji fallback |
| points_per_kg | decimal(8,2) | default 10 |
| is_active | boolean | default true |

### `activities`
| Kolom | Tipe | Catatan |
|---|---|---|
| id | bigIncrements | |
| user_id | foreignId | → users, `cascadeOnDelete` |
| category_id | foreignId | → categories, `restrictOnDelete` |
| description | text | |
| weight_kg | decimal(8,2) nullable | |
| photo_path | string | `activities/{user_id}/xxx.jpg` |
| points | integer | default 0, estimasi lalu final saat verified |
| status | enum(`pending`,`verified`,`rejected`) | default `pending` |
| rejection_reason | text nullable | wajib bila rejected |
| verified_at | timestamp nullable | |
| timestamps | | |

Index: `(user_id, status, created_at)`.

### `rewards`
| Kolom | Tipe | Catatan |
|---|---|---|
| id | bigIncrements | |
| title | string(120) | |
| description | text | |
| points_cost | integer | |
| stock | integer | default 0 |
| image_path | string nullable | |
| is_active | boolean | default true |

### `redemptions`
| Kolom | Tipe | Catatan |
|---|---|---|
| id | bigIncrements | |
| user_id | foreignId | → users, cascade |
| reward_id | foreignId | → rewards, restrict |
| points_spent | integer | snapshot harga saat tukar |
| status | enum(`completed`,`cancelled`) | default `completed` |
| code | string(20) | unique, mis. `GG-8F2K1` |
| timestamps | | |

Index: `(user_id, created_at)`.

### `articles`
| Kolom | Tipe | Catatan |
|---|---|---|
| id | bigIncrements | |
| title | string(160) | |
| slug | string(180) | unique |
| category | string(50) | Panduan / Tips / Edukasi |
| read_time_minutes | unsignedTinyInteger | |
| image_path | string nullable | |
| content | longText | |
| published_at | timestamp nullable | null = draft |
| timestamps | | |

Index: `(category, published_at)`, fulltext `title` + `content` (opsional).

### `bookmarks`
| Kolom | Tipe | Catatan |
|---|---|---|
| id | bigIncrements | |
| user_id | foreignId | cascade |
| article_id | foreignId | cascade |
| timestamps | | unique(`user_id`,`article_id`) |

### `app_notifications`

Tabel internal ini dipakai endpoint `/api/notifications`. Namanya sengaja
berbeda dari tabel `notifications` bawaan Laravel agar tidak bentrok dengan
sistem reset password/email.

| Kolom | Tipe | Catatan |
|---|---|---|
| id | bigIncrements | |
| user_id | foreignId | cascade |
| title | string(120) | |
| body | text | |
| read_at | timestamp nullable | |
| timestamps | | |

### `point_transactions`
| Kolom | Tipe | Catatan |
|---|---|---|
| id | bigIncrements | |
| user_id | foreignId | cascade |
| amount | integer | **bertanda**: +20 kredit, -500 debit |
| type | enum(`activity_credit`,`redeem_debit`,`adjustment`) | |
| reference_type / reference_id | nullableMorphs | Activity / Redemption |
| description | string(160) nullable | |
| timestamps | | |

Index: `(user_id, created_at)`.

## Contoh migration (activities)

```php
Schema::create('activities', function (Blueprint $table) {
    $table->id();
    $table->foreignId('user_id')->constrained()->cascadeOnDelete();
    $table->foreignId('category_id')->constrained()->restrictOnDelete();
    $table->text('description');
    $table->decimal('weight_kg', 8, 2)->nullable();
    $table->string('photo_path');
    $table->integer('points')->default(0);
    $table->enum('status', ['pending', 'verified', 'rejected'])->default('pending');
    $table->text('rejection_reason')->nullable();
    $table->timestamp('verified_at')->nullable();
    $table->timestamps();

    $table->index(['user_id', 'status', 'created_at']);
});
```

## Aturan konsistensi poin

1. Saldo resmi = `users.points`.
2. Setiap perubahan **wajib** lewat `PointService` dan menulis baris `point_transactions`.
3. `PointService::recalculate($user)` bisa dipakai untuk audit:
   `SUM(point_transactions.amount) == users.points`.
4. Saat aktivitas diverifikasi: `points` aktivitas ditetapkan final → `credit` → `users.points += points` → `total_weight_kg += weight_kg`.
5. Saat redeem: cek saldo **di dalam transaksi**, lalu `debit`.

## Seeder = data DummyData

| Tabel | Jumlah | Sumber |
|---|---|---|
| categories | 5 | chip kategori di Home |
| rewards | 6 | `DummyData.rewards` |
| articles | 4 | `DummyData.articles` |
| activities | 5 | `DummyData.activities` (1 user demo) |
| users | 1 | `Fernando Kinansyah / rawr@gmail.com`, password `password` |
