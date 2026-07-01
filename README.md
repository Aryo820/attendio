# Attendio

Aplikasi absensi PPKD berbasis Flutter dengan REST API `https://appabsensi.mobileprojp.com/api`.

## Fitur

- Login dan register peserta dengan token yang disimpan di `shared_preferences`.
- Dashboard absensi berisi greeting, tanggal, status hari ini, statistik, absen masuk, absen pulang, lokasi, dan Google Maps marker.
- Riwayat absensi dengan detail peta dan tombol hapus absen.
- Profil, edit profil, logout, dan dark mode/light mode tersimpan lokal.
- Error handling untuk koneksi, token expired, GPS tidak aktif, dan permission lokasi.

## Setup

Jalankan dependency dan aplikasi:

```bash
flutter pub get
flutter run
```

## Google Maps API Key

Android:

1. Buka `android/app/src/main/AndroidManifest.xml`.
2. Ganti `YOUR_GOOGLE_MAPS_API_KEY` pada metadata `com.google.android.geo.API_KEY`.

iOS:

1. Tambahkan konfigurasi Google Maps SDK sesuai kebutuhan project iOS.
2. Buka `ios/Runner/AppDelegate.swift`.
3. Import `GoogleMaps`, lalu panggil `GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY")` sebelum `super.application(...)`.

## Permission

Android sudah berisi:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.INTERNET"/>
```

iOS sudah berisi:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Aplikasi membutuhkan lokasi untuk absensi</string>
```

## Struktur Utama

- `lib/api/api_service.dart`: HTTP client terpusat untuk semua endpoint.
- `lib/models`: model user, absensi, training, dan batch.
- `lib/providers`: state auth, absensi, dan tema.
- `lib/pages`: login, register, dashboard, history, profile, edit profile, dan detail absen.
- `lib/widgets`: tombol, text field, dan map reusable.
- `lib/services`: storage dan location service.
