# Rencana Branch & Pembagian Kerja

Repositori aplikasi: `pramonolindra-eng/GO_GREEN`
Backend: repo terpisah `go-green-api` (Laravel + Laragon)

## Konvensi

| Prefix | Dipakai untuk |
|---|---|
| `feat/` | fitur baru / melengkapi fungsi |
| `fix/` | perbaikan bug |
| `refactor/` | ubah struktur tanpa ubah perilaku |
| `chore/` | tooling, config, dependency, CI |
| `docs/` | dokumentasi |
| `ui/` | hasil pekerjaan AI UI (diintegrasikan) |

Aturan:
- 1 branch = 1 concern, target **< 400 baris** perubahan.
- Branch dibuat dari `main` terbaru, merge lewat PR (squash merge).
- `main` harus selalu hijau: `flutter analyze` tanpa error + `flutter test` lulus.
- Jangan campur perubahan UI redesign dan logika di satu branch.

## Pembagian pemilik

| Pemilik | Cakupan | Branch contoh |
|---|---|---|
| **Aku (fitur/app)** | state, model, validasi, navigasi, integrasi API, test | `feat/...`, `refactor/...`, `fix/...` |
| **AI UI** | tampilan saja (snapshot `docs/ui-handoff/`) | hasil masuk ke `ui/redesign-v1` |
| **Backend (Laravel)** | endpoint, DB, auth, storage | repo `go-green-api` |

Batas file:

- Aku: `lib/main.dart`, `lib/data/**`, `lib/core/**`, `lib/features/**`, `pubspec.yaml`
- AI UI: `lib/theme.dart`, `lib/screens/**`, `lib/widgets/**`, `assets/**`
- Titik temu: **kontrak data** (lihat `docs/ui-handoff/README.md`). Kalau kontrak berubah, aku yang mengubah dan memberi tahu.

## Daftar branch

### Fondasi (aku) — wajib sebelum fitur lain

| Branch | Isi | Tergantung |
|---|---|---|
| `chore/lints-ci` | tambah `flutter_lints` ke dev_dependencies, `withValues`, analyze bersih | – |
| `refactor/models` | class `User`, `Activity`, `Reward`, `Article` + `fromJson` | – |
| `chore/state-management` | Riverpod/Provider + store poin, riwayat, reward | `refactor/models` |
| `feat/local-persistence` | simpan token & sesi (`shared_preferences` / `flutter_secure_storage`) | `chore/state-management` |
| `feat/api-layer` | client HTTP + error mapping + base URL per platform | `refactor/models` |
| `chore/routing` | `go_router` + guard sesi | `feat/local-persistence` |
| `refactor/ui-integration` | pasang hasil AI UI ke struktur feature-first | `ui/redesign-v1` |

### Per fitur (aku)

| Fitur | Branch | Tergantung |
|---|---|---|
| Splash | `feat/splash-session-check` | `chore/routing` |
| Auth | `feat/auth-validation` | `feat/api-layer` |
| Auth | `feat/auth-register` | `feat/auth-validation` |
| Auth | `feat/auth-forgot-password` | `feat/auth-validation` |
| Auth | `feat/auth-session-persist` | `feat/local-persistence` |
| Upload | `feat/upload-image-picker` | `chore/state-management` |
| Upload | `feat/upload-form-validation` | `feat/upload-image-picker` |
| Upload | `feat/upload-submit-state` | `feat/api-layer` |
| Upload | `feat/upload-save-to-store` | `feat/upload-submit-state` |
| Riwayat | `feat/history-filter-tabs` | `chore/state-management` |
| Riwayat | `feat/history-detail` | `feat/history-filter-tabs` |
| Riwayat | `feat/history-search-empty` | `feat/history-filter-tabs` |
| Riwayat | `fix/history-rejected-count` | `feat/history-filter-tabs` |
| Reward | `feat/reward-redeem-logic` | `feat/api-layer` |
| Reward | `feat/reward-stock-out` | `feat/reward-redeem-logic` |
| Reward | `feat/reward-history` | `feat/reward-redeem-logic` |
| Reward | `feat/reward-filter-sort` | `feat/reward-redeem-logic` |
| Home | `feat/home-see-all` | `chore/routing` |
| Home | `feat/home-notifications` | `feat/api-layer` |
| Home | `feat/home-category-filter` | `chore/state-management` |
| Home | `feat/home-dynamic-stats` | `chore/state-management` |
| Artikel | `feat/article-search` | `feat/api-layer` |
| Artikel | `feat/article-bookmark-share` | `feat/article-search` |
| Profil | `feat/profile-edit` | `feat/api-layer` |
| Profil | `feat/profile-change-password` | `feat/profile-edit` |
| Profil | `feat/profile-settings` | `feat/api-layer` |
| Profil | `feat/profile-logout-confirm` | `feat/local-persistence` |
| Notifikasi | `feat/notification-list` | `feat/home-notifications` |

### Rilis

| Branch | Isi |
|---|---|
| `chore/app-icon-splash` | ikon aplikasi + splash native (bukan Flutter splash) |
| `chore/ci` | GitHub Actions: analyze + test |
| `docs/readme` | README project (bukan bawaan Flutter) |
| `chore/build-flavors` | dev/prod flavor + base URL per flavor |

### Dari AI UI

| Branch | Isi |
|---|---|
| `ui/redesign-v1` | seluruh hasil redesign (design system + 9 layar) |
| `ui/redesign-per-screen` | kalau dikerjakan bertahap, satu commit per layar |

## Milestone

| Milestone | Isi | Hasil yang bisa dilihat | Status |
|---|---|---|---|
| **M0** | `chore/lints-ci`, `refactor/models`, `chore/state-management` | data hidup di memory (poin & riwayat bisa berubah) | ✅ |
| **M1** | `feat/upload-*` | upload → riwayat & poin bertambah (lokal) | ✅ |
| **M2** | `feat/history-*`, `feat/reward-redeem-logic` | filter riwayat + tukar reward benar-benar memotong poin | ✅ |
| **M3** | `feat/auth-*` + backend auth | login nyata + sesi bertahan | ✅ |
| **M4** | `feat/api-layer` + endpoint dashboard/activities/rewards | data dari MySQL, bukan dummy | ✅ |
| **M5** | `feat/home-*`, `feat/article-*`, `feat/profile-*` | semua tombol berfungsi | ✅ |
| **M6** | `ui/redesign-v1` + `refactor/ui-integration` | tampilan final | ✅ |
| **M7** | `chore/app-icon-splash`, `chore/ci`, test | siap rilis/demo | ✅ |

Backend Laravel (`go-green-api`) sudah mengimplementasikan seluruh kontrak:
auth Sanctum, dashboard, aktivitas + upload, reward/redeem, artikel/bookmark,
profil, notifikasi, seeder demo, dan 34 feature test.

## Urutan PR yang disarankan

```
1. chore/lints-ci
2. refactor/models
3. chore/state-management
4. feat/upload-image-picker -> feat/upload-save-to-store
5. feat/history-filter-tabs -> feat/reward-redeem-logic
6. feat/auth-validation -> feat/auth-session-persist
7. feat/api-layer -> fitur lain menyusul
8. ui/redesign-v1 -> refactor/ui-integration
```

## Definition of Done (per branch)

- [ ] `flutter analyze` tidak menambah issue baru
- [ ] perilaku sesuai deskripsi branch
- [ ] ada minimal 1 test widget/unit untuk logika baru (bila memungkinkan)
- [ ] tidak mengubah kontrak data tanpa update dokumen handoff
- [ ] PR berisi screenshot/recording untuk perubahan UI
