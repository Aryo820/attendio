# Perencanaan Aplikasi Absensi — Attendio

Dokumen perencanaan pembangunan aplikasi absensi Flutter berdasarkan koleksi
Postman **ABSENSI PPKD B6** (`ABSENSI PPKD B6.postman_collection.json`).

- **Nama proyek:** attendio
- **Flutter SDK:** Dart `^3.11.5`, channel stable
- **Base URL API:** `https://appabsensi.mobileprojp.com/`
- **Autentikasi:** Bearer Token (Laravel Sanctum) via header `Authorization: Bearer <token>`
- **Format:** REST JSON, semua request mengirim header `Accept: application/json`

---

## 1. Ringkasan Fitur

Berdasarkan endpoint yang tersedia, aplikasi akan memiliki fitur berikut:

| No | Fitur | Deskripsi |
|----|-------|-----------|
| 1 | Autentikasi | Register, Login, Logout, Lupa Password (OTP email), Reset Password |
| 2 | Absensi | Check-in (dengan lokasi GPS), Check-out, Izin |
| 3 | Riwayat Absen | Lihat absen hari ini, riwayat, statistik, hapus absen |
| 4 | Profil | Lihat profil, edit nama, ubah foto profil |
| 5 | Data Master | Daftar pelatihan (training), daftar batch, daftar pengguna |
| 6 | Notifikasi | Simpan device/player ID untuk push notification |

---

## 2. Pemetaan Endpoint API

### 2.1 Autentikasi (Publik)

| Method | Endpoint | Body | Keterangan |
|--------|----------|------|------------|
| POST | `/api/register` | `name, email, password, jenis_kelamin (L/P), profile_photo, batch_id, training_id` | Registrasi user baru, mengembalikan token |
| POST | `/api/login` | `email, password` | Login, mengembalikan token |
| POST | `/api/forgot-password` | `email` | Kirim OTP ke email |
| POST | `/api/reset-password` | `email, otp, password` | Reset password dengan OTP |

### 2.2 Data Master (Publik)

| Method | Endpoint | Keterangan |
|--------|----------|------------|
| GET | `/api/trainings` | List pelatihan `[{id, title}]` |
| GET | `/api/trainings/{id}` | Detail pelatihan (units, activities) |
| GET | `/api/batches` | List batch |

### 2.3 Absensi (Perlu Token)

| Method | Endpoint | Body / Query | Keterangan |
|--------|----------|--------------|------------|
| POST | `/api/absen/check-in` | `attendance_date, check_in, check_in_lat, check_in_lng, check_in_address, status` | Absen masuk (`status: masuk`/`izin`) |
| POST | `/api/absen/check-out` | `attendance_date, check_out, check_out_lat, check_out_lng, check_out_location, check_out_address` | Absen keluar |
| POST | `/api/izin` | `date, alasan_izin` | Ajukan izin |
| GET | `/api/absen/today?attendance_date=YYYY-MM-DD` | query | Absen hari ini |
| GET | `/api/absen/stats?start=YYYY-MM-DD&end=YYYY-MM-DD` | query | Statistik (total_absen, total_masuk, total_izin, sudah_absen_hari_ini) |
| GET | `/api/absen/history` | — | Riwayat absen |
| DELETE | `/api/absen/{id}` | — | Hapus data absen |

### 2.4 Profil & User (Perlu Token)

| Method | Endpoint | Body | Keterangan |
|--------|----------|------|------------|
| GET | `/api/profile` | — | Ambil profil |
| PUT | `/api/profile` | `name` | Edit profil |
| PUT | `/api/profile/photo` | `profile_photo` (base64) | Ubah foto profil |
| GET | `/api/users` | — | Semua data pengguna |
| POST | `/api/device-token` | `player_id` | Simpan token device (push notif) |

### 2.5 Format Response Umum

Semua response mengikuti pola:
```json
{ "message": "string", "data": { ... } | [ ... ] | null }
```
Kode status yang perlu ditangani: `200` sukses, `401` unauthorized, `409` konflik
(mis. "sudah absen hari ini"), `422` validasi.

---

## 3. Tech Stack & Dependency

Tambahkan ke `pubspec.yaml`:

```yaml
dependencies:
  # HTTP / API
  dio: ^5.7.0                    # HTTP client + interceptor untuk token
  # State management
  flutter_bloc: ^9.0.0           # atau provider/riverpod (pilih salah satu)
  equatable: ^2.0.7
  # Penyimpanan lokal
  flutter_secure_storage: ^9.2.4 # simpan token dengan aman
  shared_preferences: ^2.3.5     # simpan preferensi/flag
  # Lokasi (untuk check-in)
  geolocator: ^13.0.2
  geocoding: ^3.0.0              # konversi koordinat -> alamat
  # Utilitas
  intl: ^0.20.1                  # format tanggal/jam
  image_picker: ^1.1.2           # ambil foto profil
  get_it: ^8.0.3                 # dependency injection
  # Notifikasi (opsional, sesuai device-token)
  # onesignal_flutter: ^5.x atau firebase_messaging

dev_dependencies:
  build_runner: ^2.4.14
  bloc_test: ^10.0.0
  mockito: ^5.4.5
```

> **Catatan:** State management default direncanakan **BLoC/Cubit**. Bisa
> diganti Provider atau Riverpod sesuai preferensi tim.

---

## 4. Arsitektur & Struktur Folder

Menggunakan pendekatan **feature-first + layered (Clean-ish)**. Seluruh kode
fitur dikerjakan di dalam folder **`lib/absensi/`** (di luar itu hanya
`main.dart` sebagai entry point):

```
lib/
├── main.dart                       # entry point -> memanggil absensi/app.dart
│
└── absensi/                        # SEMUA pengerjaan ada di sini
    ├── app.dart                    # MaterialApp, tema, router
    │
    ├── core/
    │   ├── config/
    │   │   ├── app_constants.dart      # base_url, timeout
    │   │   └── api_endpoints.dart      # path endpoint terpusat
    │   ├── network/
    │   │   ├── dio_client.dart         # instance Dio + interceptor token
    │   │   └── api_exception.dart      # penanganan error terpusat
    │   ├── storage/
    │   │   └── token_storage.dart      # baca/tulis token (secure storage)
    │   ├── theme/
    │   │   └── app_theme.dart
    │   ├── router/
    │   │   └── app_router.dart         # named routes / go_router
    │   └── utils/
    │       ├── date_formatter.dart
    │       └── location_helper.dart    # ambil GPS + alamat
    │
    ├── data/
    │   ├── models/
    │   │   ├── user_model.dart
    │   │   ├── auth_response.dart
    │   │   ├── absen_model.dart
    │   │   ├── absen_stats_model.dart
    │   │   ├── training_model.dart
    │   │   └── batch_model.dart
    │   └── repositories/
    │       ├── auth_repository.dart
    │       ├── absen_repository.dart
    │       ├── profile_repository.dart
    │       └── master_repository.dart
    │
    ├── features/
    │   ├── auth/
    │   │   ├── bloc/ (login, register, forgot_password)
    │   │   └── screens/ (login, register, forgot_password, reset_password)
    │   ├── home/
    │   │   ├── bloc/
    │   │   └── screens/ (dashboard, bottom_nav)
    │   ├── absen/
    │   │   ├── bloc/
    │   │   └── screens/ (check_in, check_out, izin, history, detail)
    │   ├── profile/
    │   │   ├── bloc/
    │   │   └── screens/ (profile, edit_profile, edit_photo)
    │   └── master/
    │       └── screens/ (training_list, training_detail)
    │
    └── shared/
        └── widgets/                # tombol, textfield, loading, dialog reusable
```

> **Catatan import:** karena semua kode berada di `lib/absensi/`, path import
> antar file menggunakan `package:attendio/absensi/...` (mis.
> `import 'package:attendio/absensi/core/network/dio_client.dart';`).

---

## 5. Model Data Utama

Berdasarkan sample response koleksi:

- **User** — `id, name, email, email_verified_at, created_at, updated_at`
- **AuthResponse** — `token, user`
- **Absen** — `id, attendance_date, check_in_time, check_out_time, check_in_lat/lng, check_in_location, check_in_address, check_out_lat/lng, check_out_location, check_out_address, status, alasan_izin`
- **AbsenStats** — `total_absen, total_masuk, total_izin, sudah_absen_hari_ini`
- **Training** — `id, title, description, participant_count, standard, duration, units[], activities[]`
- **Batch** — `id, batch_ke, ...`

Setiap model memiliki `fromJson()` dan `toJson()`, disarankan dengan
`equatable` untuk perbandingan state.

---

## 6. Alur Autentikasi (Auth Flow)

1. **Splash** → cek token di `flutter_secure_storage`.
   - Token ada & valid → **Home/Dashboard**.
   - Tidak ada → **Login**.
2. **Login/Register** sukses → simpan token → arahkan ke Home.
3. `DioClient` interceptor menyisipkan `Authorization: Bearer <token>` otomatis.
4. Response `401` → hapus token → arahkan kembali ke Login.
5. **Logout** → hapus token & preferensi → kembali ke Login.

---

## 7. Alur Absensi (Inti)

**Check-in:**
1. Minta izin lokasi (`geolocator`).
2. Ambil koordinat (lat/lng) → konversi ke alamat (`geocoding`).
3. Isi `attendance_date` (hari ini), `check_in` (jam sekarang), `status: masuk`.
4. Kirim ke `/api/absen/check-in`.
5. Tangani `409` ("sudah absen hari ini") dengan pesan yang ramah.

**Check-out:** ambil lokasi lagi → kirim ke `/api/absen/check-out`.

**Izin:** form alasan → kirim ke `/api/izin` (atau check-in `status: izin`).

Dashboard menampilkan status hari ini (`/api/absen/today`) dan statistik
(`/api/absen/stats`).

---

## 8. Roadmap / Fase Pengembangan

### Fase 0 — Fondasi
- [ ] Tambah dependency di `pubspec.yaml`, jalankan `flutter pub get`
- [ ] Buat folder `lib/absensi/` beserta subfolder `core/`, `data/`, `features/`, `shared/`
- [ ] Ubah `lib/main.dart` agar memanggil `absensi/app.dart`
- [ ] Konfigurasi `DioClient` + interceptor token + `ApiException`
- [ ] Setup `TokenStorage`, `AppTheme`, dan router

### Fase 1 — Autentikasi
- [ ] Model `User`, `AuthResponse`
- [ ] `AuthRepository` (register, login, forgot/reset password)
- [ ] UI: Login, Register (dropdown training & batch dari API), Lupa Password, Reset Password
- [ ] Splash + auto-login berdasarkan token

### Fase 2 — Absensi Inti
- [ ] `LocationHelper` (GPS + alamat) + izin lokasi (Android/iOS manifest)
- [ ] Model `Absen`, `AbsenStats` + `AbsenRepository`
- [ ] UI Check-in, Check-out, Izin
- [ ] Dashboard: status hari ini + statistik

### Fase 3 — Riwayat & Profil
- [ ] Riwayat absen (`/history`) + hapus absen (`DELETE`)
- [ ] Profil: lihat, edit nama, ubah foto (base64 via `image_picker`)

### Fase 4 — Data Master & Notifikasi
- [ ] List & detail training, list batch
- [ ] Daftar seluruh user
- [ ] Integrasi device-token (push notification, opsional)

### Fase 5 — Penyempurnaan
- [ ] Loading/empty/error state konsisten
- [ ] Validasi form & penanganan error API (401/409/422)
- [ ] Unit test repository + bloc_test
- [ ] Rapikan UI/UX & tema

---

## 9. Konfigurasi Platform

- **Android** (`android/app/src/main/AndroidManifest.xml`): izin
  `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `INTERNET`.
- **iOS** (`ios/Runner/Info.plist`): `NSLocationWhenInUseUsageDescription`,
  `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`.
- **Keamanan token:** simpan di `flutter_secure_storage`, jangan hardcode token
  contoh dari koleksi Postman.

---

## 10. Catatan Penting

- Base URL & token contoh ada di variabel koleksi; token nyata diperoleh saat
  login/register.
- Field `status` pada check-in menerima `masuk` atau `izin` (+`alasan_izin`).
- Format tanggal `YYYY-MM-DD`, jam `HH:mm` — gunakan `intl` untuk konsistensi.
- Foto profil dikirim sebagai **string base64** (`data:image/png;base64,...`).
- Beberapa endpoint mengembalikan `data: null` atau array kosong — UI harus
  menangani kondisi kosong.
