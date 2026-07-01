Tugas: Pengembangan Aplikasi Absensi PPKD (Flutter + REST API)
Halo GPT-5.5, tolong kerjakan tugas Flutter saya secara lengkap, terstruktur, dan siap di-run. Berikut spesifikasi lengkapnya.

📌 Informasi Umum
Nama Aplikasi: Attendio
Platform: Flutter (Android & iOS)
Base URL API: https://appabsensi.mobileprojp.com
Dokumentasi API: Tersedia dalam bentuk JSON (saya lampirkan / akan saya paste isinya di chat). Silakan rujuk JSON tersebut untuk detail request body, response, dan header setiap endpoint.
State Management: Boleh pakai Provider, Riverpod, atau setState (pilih yang paling clean, rekomendasi: Provider atau Riverpod).
Penyimpanan Lokal: shared_preferences untuk token & preferensi dark mode.
🧩 Tech Stack & Dependencies (tambahkan di pubspec.yaml)
dependencies:  flutter:    sdk: flutter  http: ^1.2.0  shared_preferences: ^2.2.2  geolocator: ^11.0.0  geocoding: ^3.0.0  google_maps_flutter: ^2.6.0  intl: ^0.19.0  provider: ^6.1.2  # atau flutter_riverpod  image_picker: ^1.0.7  cupertino_icons: ^1.0.6dev_dependencies:  flutter_test:    sdk: flutter  flutter_lints: ^3.0.0
📁 Struktur Folder yang Diharapkan
lib/├── main.dart├── api/│   └── api_service.dart├── models/│   ├── user.dart│   ├── absen.dart│   └── training.dart├── providers/│   ├── auth_provider.dart│   ├── absen_provider.dart│   └── theme_provider.dart├── pages/│   ├── login_page.dart│   ├── register_page.dart│   ├── dashboard_page.dart│   ├── history_page.dart│   ├── profile_page.dart│   ├── edit_profile_page.dart│   └── detail_absen_page.dart├── widgets/│   ├── custom_button.dart│   ├── custom_text_field.dart│   └── map_view.dart├── utils/│   ├── constants.dart│   ├── theme.dart│   └── location_helper.dart└── services/    ├── storage_service.dart    └── location_service.dart
✅ Fitur yang Harus Dikerjakan
1. Autentikasi Pengguna
1.1 Halaman Register
Input: nama, email, batch, training (dropdown dari GET /training → ambil id & nama training), password.
Endpoint: POST /register
Setelah berhasil → simpan token ke SharedPreferences → arahkan ke Login atau langsung Dashboard.
Validasi: email format, password min 6 karakter, semua field wajib diisi.
1.2 Halaman Login
Input: email, password.
Endpoint: POST /login
Jika berhasil → simpan token → arahkan ke DashboardPage.
Tampilkan pesan error yang jelas jika gagal.
2. Dashboard Absensi
2.1 Header
Greeting: "Selamat datang, {nama}".
Tampilkan tanggal hari ini (gunakan intl → format EEEE, dd MMMM yyyy).
2.2 Tombol Absen
Absen Masuk → POST /absen-check-in
Absen Pulang → POST /absen-check-out
Kirimkan latitude & longitude hasil dari Geolocator.
2.3 Lokasi (Geolocator)
Request permission lokasi (gunakan Geolocator.requestPermission()).
Ambil posisi saat ini: Position position = await Geolocator.getCurrentPosition(...).
Kirim latitude dan longitude ke endpoint absen.
2.4 Google Maps
Tampilkan GoogleMap widget di halaman dashboard atau halaman detail.
Tandai marker pada posisi pengguna saat ini.
Pastikan konfigurasi API Key Google Maps sudah dijelaskan di komentar AndroidManifest.xml dan AppDelegate.swift.
2.5 Statistik & Absen Hari Ini
Tampilkan card statistik: jumlah hadir, telat, izin, alpha (sesuaikan dengan response API).
Tampilkan status absen hari ini: "Belum Absen", "Sudah Absen Masuk (jam: ...)", "Sudah Absen Pulang (jam: ...)".
3. Riwayat Absensi
Endpoint: GET /history-absen
Tampilkan dalam bentuk ListView atau DataTable.
Setiap item menampilkan:
Tanggal
Jam masuk
Jam keluar
Lokasi (latitude, longitude) — boleh tampilkan alamat via geocoding (reverse geocoding).
Bisa di-tap untuk membuka DetailAbsenPage yang menampilkan Google Maps marker.
4. Profil Pengguna
4.1 Tampilan Profil
Endpoint: GET /profile
Tampilkan: nama, email, batch, training, foto profil (jika ada).
4.2 Edit Profil
Endpoint: PUT /edit-profile
Form edit: nama, email (boleh tambah field lain sesuai JSON API).
Setelah sukses → tampilkan snackbar + refresh data profil.
5. Fitur Tambahan (Bonus — Kerjakan Semua)
5.1 Logout
Hapus token dari SharedPreferences.
Arahkan ke LoginPage dan hapus stack navigasi (pushReplacement).
5.2 Hapus Absen
Endpoint: DELETE /delete-absen?id={id}
Tambahkan tombol hapus di halaman HistoryPage atau DetailAbsenPage.
Konfirmasi dialog sebelum hapus.
5.3 Dark Mode / Light Mode
Pakai ThemeProvider dengan ChangeNotifier.
Simpan preferensi di SharedPreferences (key: isDarkMode).
Tambahkan toggle di ProfilePage atau AppBar.
Gunakan ThemeData terang & gelap yang konsisten.
🔐 Catatan Implementasi API
Buat class ApiService terpusat di lib/api/api_service.dart.
Setiap request wajib menyertakan header:
headers: {  'Content-Type': 'application/json',  'Authorization': 'Bearer $token', // kecuali login & register}
Handle response dengan aman:
Cek statusCode == 200 / 201.
Parse JSON dengan try-catch.
Tampilkan SnackBar error yang informatif.
Gunakan SharedPreferences untuk menyimpan:
token
userName (opsional, untuk greeting cepat)
isDarkMode
🎨 UI/UX Guidelines
Gunakan MaterialApp dengan theme & darkTheme.
Warna utama: pilih palette modern (misalnya biru #1E88E5 atau hijau #2E7D32).
Gunakan Card, ElevatedButton, TextField dengan styling konsisten.
Loading state: gunakan CircularProgressIndicator.
Empty state: tampilkan ilustrasi/teks jika data kosong.
Responsive layout (support landscape minimal di dashboard).
🧪 Testing & Penanganan Error
Pastikan tidak ada print() di production → gunakan debugPrint().
Tangani:
Tidak ada koneksi internet
Token expired (401) → auto logout
GPS tidak aktif → arahkan ke setting
Permission lokasi ditolak
📦 Yang Harus Dikirimkan ke Saya
Kode lengkap semua file di struktur folder di atas.
Catatan setup:
Cara tambahkan Google Maps API Key (Android & iOS).
Permission yang perlu ditambahkan di AndroidManifest.xml:
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/><uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/><uses-permission android:name="android.permission.INTERNET"/>
Permission di Info.plist iOS:
<key>NSLocationWhenInUseUsageDescription</key><string>Aplikasi membutuhkan lokasi untuk absensi</string>
Langkah menjalankan:
flutter pub getflutter run
Penjelasan singkat tiap fitur (1-2 kalimat).
📝 Referensi Dokumentasi API
Saya akan melampirkan JSON dokumentasi API (hasil convert dari JSON/Postman). Di dalamnya berisi:

Daftar endpoint lengkap (method, URL, request body, response).
Contoh response sukses & error.
Field yang diperlukan untuk register, login, absen, history, profile, dll.
Silakan baca JSON tersebut sebagai sumber kebenaran API. Jika ada endpoint yang tidak disebutkan di prompt ini tapi ada di JSON, ikuti JSON.

🚀 Mulai Kerjakan
Tolong kerjakan secara berurutan:

Setup project & dependencies.
Models + ApiService + StorageService.
Login & Register.
Dashboard (absen + maps + statistik).
History.
Profile + Edit Profile.
Bonus (Logout, Delete Absen, Dark Mode).
Polishing UI & testing.
Jika ada endpoint di JSON yang berbeda dengan prompt ini, prioritaskan JSON. Selamat mengerjakan! 🚀

