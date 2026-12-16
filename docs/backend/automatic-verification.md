# Go Green V1.0 — Verifikasi Otomatis

## Workflow pengajuan

1. Flutter membuka preview kamera perangkat; alur pengajuan tidak memakai galeri.
2. Saat foto diambil, aplikasi meminta koordinat GPS dan waktu perangkat. Preview menampilkan timestamp serta koordinat sebagai watermark.
3. Flutter mengirim foto, kategori, deskripsi, berat opsional, waktu capture, koordinat, akurasi, dan waktu pengukuran lokasi ke `POST /api/activities`.
4. Laravel memvalidasi foto (JPG/PNG/WebP, maks. 5 MB, minimal 640×640), metadata waktu, rentang koordinat, akurasi GPS maksimal 200 m, dan selisih waktu capture/lokasi maksimal 180 detik. Metadata disimpan di kolom tersendiri.
5. SHA-256 yang sama langsung ditolak. Pengajuan lain masuk `processing` dan job `VerifyActivity` dikirim ke queue.
6. Job mengirim foto ke FastAPI `/predict`. Analisis gagal menjadi `failed`; Laravel menetapkan keputusan final setelah memvalidasi hasil service.
7. Foto buram/resolusi terlalu rendah atau confidence di bawah ambang menjadi `resubmit_required`. Perceptual hash duplikat atau kategori prediksi yang berbeda menjadi `rejected`. Selain itu hasilnya `approved`.
8. Hanya `approved` yang menambah poin dan berat kontribusi. Update activity, saldo, transaksi ledger, dan notifikasi berada dalam database transaction. Job ulang diabaikan setelah status final; unique ledger reference memberi guard tambahan.

Poin final adalah `categories.base_points` per pengajuan yang disetujui. Perkiraan poin Flutter hanya informasi tampilan dan tidak mengubah saldo.

## Arsitektur

```text
Flutter (camera + geolocator)
  -> Laravel API (auth, validation, storage, SHA-256, queue)
  -> Laravel VerifyActivity job
  -> FastAPI + Transformers image classifier
  -> keputusan Laravel + PointService + point_transactions
```

Queue connection menggunakan konfigurasi Laravel (development default `database`). Jalankan worker terus-menerus selama verifikasi:

```powershell
cd backend
php artisan queue:work --tries=1 --timeout=60
```

Jalankan classifier pada Python 3.10+:

```powershell
cd ml_service
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements.txt
# Untuk menjalankan test service:
# pip install -r requirements-dev.txt
uvicorn app.main:app --host 0.0.0.0 --port 9000
```

Backend perlu `ML_SERVICE_URL=http://127.0.0.1:9000`, `ML_SERVICE_TIMEOUT=45`, dan `ML_MINIMUM_CONFIDENCE=0.75`. Untuk container, ganti URL agar menunjuk hostname service ML. Pertama kali start mengunduh bobot model; jika gagal, health `/health` menunjukkan `unavailable` dan pengajuan menjadi `failed` tanpa poin.

## Database

Migration `2026_12_16_031638_add_automatic_verification_metadata_to_activities_table.php` menambah:

- `captured_at`, `latitude`, `longitude`, `location_accuracy_m`, `location_captured_at`.
- `image_sha256` unique, `perceptual_hash`, dan `duplicate_of_activity_id`.
- `prediction_label`, `predicted_category`, `prediction_confidence`, `image_blur_score`, `ml_model_version`.
- Status string: `processing`, `approved`, `rejected`, `resubmit_required`, `failed`.
- Unique ledger key `(user_id, type, reference_type, reference_id)` untuk menahan kredit referensi yang sama.

Data lama `verified` menjadi `approved`. Data `pending` lama dipindah ke `resubmit_required`, poin sementara dihapus, dan alasan meminta capture ulang karena data tersebut tidak memiliki metadata capture/GPS.

## API pengajuan

`GET /api/categories` memberikan kategori aktif dan `base_points`.

`POST /api/activities` menggunakan multipart dengan field wajib `photo`, `category_id`, `description`, `captured_at`, `latitude`, `longitude`, `location_accuracy_m`, `location_captured_at`; `weight_kg` opsional. Response awal berstatus `processing` (atau `rejected` jika SHA-256 duplikat) dan poin `0`.

`GET /api/activities`, `GET /api/activities/{id}`, dashboard, dan detail aktivitas mengembalikan status serta metadata/prediksi yang tersedia. Daftar status valid untuk filter: `processing`, `approved`, `rejected`, `resubmit_required`, `failed`.

## Model dan kualitas

Service memakai [`dima806/garbage_types_image_detection`](https://huggingface.co/dima806/garbage_types_image_detection), model image classification Transformers berlisensi Apache-2.0. Model card menyebut 12 label: battery, biological, brown-glass, cardboard, clothes, green-glass, metal, paper, plastic, shoes, trash, white-glass. Mapping kategori aplikasi:

- plastic → plastik; paper/cardboard → kertas; glass labels → kaca; metal → logam.
- biological → organik; battery → elektronik; clothes/shoes/trash → lainnya.

Model card melaporkan akurasi 92.82% pada evaluasi pemilik model. Angka itu bukan hasil pengujian Go Green dan tidak menjamin performa atas foto pengguna Indonesia. Threshold confidence `0.75`, ambang blur Laplacian `80`, dan jarak pHash maksimum 4 bit adalah heuristik awal, belum dikalibrasi pada dataset Go Green. Detailnya harus dievaluasi dengan data berlabel sebelum penggunaan produksi.

Confidence tinggi hanya menunjukkan keluaran model yakin pada kelas gambar. Ia tidak membuktikan bahwa pengguna benar-benar mengumpulkan, memilah, atau menyerahkan sampah.

## Batas kepercayaan dan privasi

UI hanya menyediakan kamera aplikasi, tetapi timestamp, GPS, dan file upload tetap berasal dari perangkat pengguna. Tanpa attestation perangkat / bukti kriptografis dari hardware kamera dan lokasi, klien yang dimodifikasi dapat memalsukan metadata atau mengirim file lain ke API. SHA-256 mendeteksi byte identik dan pHash mendeteksi sebagian foto yang hampir sama; keduanya bukan bukti aktivitas fisik dan pHash dapat menghasilkan false positive/negative. GPS dipakai sebagai validasi keberadaan metadata dan kualitas akurasi, bukan bukti anti-spoofing.

Foto dan koordinat adalah data sensitif. Batasi akses melalui kepemilikan API, lindungi URL storage, tentukan retensi data, dan gunakan HTTPS di luar development.

## Testing

Backend automated tests:

```powershell
cd backend
php artisan test
vendor/bin/pint --test
```

Flutter:

```powershell
flutter analyze
flutter test
```

Classifier tests (setelah dependency ML terpasang):

```powershell
cd ml_service
python -m pytest
```

Automated tests memeriksa field metadata wajib, queue, exact duplicate, approve/kredit satu kali, kategori prediksi salah, blur/resubmit, dan respons ML gagal. Kamera fisik, prompt izin kamera/GPS, hasil GPS, dan pengambilan foto di perangkat sungguhan memerlukan pengujian manual pada Android/iOS; hasilnya tidak dapat disimpulkan dari test widget.
