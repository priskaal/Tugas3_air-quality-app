# Air Quality App

Aplikasi mobile pengecek kualitas udara berbasis **Flutter**. Pengguna memasukkan nama kota, lalu aplikasi menampilkan indeks kualitas udara (AQI) kota tersebut.

## Tentang Tugas

Proyek ini dibuat untuk tugas evaluasi pembelajaran mata kuliah Pemrograman Mobile, dengan tema **Manajemen Data dan Backend pada Flutter**. Tugas ini menggabungkan semua konsep yang dipelajari: mengambil data dari server luar, menjaga UI tetap responsif saat menunggu respons, dan menyimpan preferensi pengguna secara lokal.

## Apa yang Dilakukan Aplikasi

1. Pengguna mengetik nama kota (contoh: `jakarta`) lalu menekan tombol cari.
2. Aplikasi mengirim permintaan ke API publik untuk mengambil data AQI kota tersebut.
3. Hasilnya ditampilkan di layar: nama kota, angka AQI, dan kategori kualitas udara.
4. Kota yang terakhir dicari disimpan di perangkat, sehingga saat aplikasi dibuka lagi, kota itu langsung dimuat otomatis.

## Kriteria Tugas dan Implementasinya

| Kriteria | Implementasi |
|---|---|
| **REST API** | Mengambil data indeks kualitas udara dari API publik **WAQI** (World Air Quality Index) lewat package `http`. Respons JSON diubah menjadi objek model. |
| **Asynchronous UI** | Menggunakan `FutureBuilder` untuk menangani tiga kondisi: **Loading** (indikator berputar), **Success** (data AQI ditampilkan), dan **Error** (pesan kesalahan, misalnya kota tidak ditemukan atau tidak ada koneksi). |
| **Local Storage** | Menyimpan "kota terakhir yang dicari" menggunakan **SharedPreferences**. |

## API yang Digunakan

**WAQI (World Air Quality Index) API**, yaitu layanan data kualitas udara yang mengumpulkan data dari stasiun pemantau di berbagai negara.

- Situs: https://aqicn.org
- Dokumentasi: https://aqicn.org/json-api/doc/
- Membutuhkan **token** gratis (cara mendapatkannya ada di bagian "Cara Menjalankan").

> Catatan: WAQI mencocokkan nama kota dengan nama stasiun pemantau. Kota yang tidak memiliki stasiun akan menampilkan pesan "tidak ditemukan".

## Teknologi

- Flutter dan Dart
- `http` untuk memanggil REST API
- `shared_preferences` untuk penyimpanan lokal

## Struktur Proyek

```
lib/
├── main.dart                     # Tampilan utama dan FutureBuilder
├── config.dart                   # Token API (tidak ikut di-upload)
├── config.example.dart           # Contoh file konfigurasi
├── models/
│   └── air_quality.dart          # Model data kualitas udara
└── services/
    ├── air_service.dart          # Pemanggil REST API
    └── storage_service.dart      # Penyimpanan lokal (SharedPreferences)
```

## Cara Menjalankan

### Prasyarat

- [Flutter SDK](https://docs.flutter.dev/get-started/install) sudah terpasang (cek dengan `flutter doctor`)
- Editor seperti VS Code atau Android Studio
- Tempat menjalankan aplikasi: Chrome, emulator Android, atau HP Android

### Langkah-langkah

1. **Clone repository**
   ```
   git clone https://github.com/priskaal/Tugas3_air-quality-app.git
   cd Tugas3_air-quality-app
   ```

2. **Ambil token API gratis**
   Daftar di https://aqicn.org/data-platform/token, lalu token dikirim ke emailmu.

3. **Buat file konfigurasi**
   File `config.dart` sengaja tidak ikut di-upload agar token tidak bocor. Salin dari file contoh:
   ```
   copy lib\config.example.dart lib\config.dart
   ```
   (di macOS/Linux: `cp lib/config.example.dart lib/config.dart`)

   Lalu buka `lib/config.dart` dan ganti `ISI_API_KEY_KAMU_DI_SINI` dengan token milikmu:
   ```dart
   const String waqiToken = 'TOKEN_KAMU';
   ```

4. **Pasang dependensi**
   ```
   flutter pub get
   ```

5. **Jalankan aplikasi**
   ```
   flutter run
   ```
   Pilih device saat diminta (misalnya Chrome), atau gunakan `flutter run -d chrome`.

### Cara Mencoba

- Cari `jakarta` untuk melihat tampilan **Success**.
- Cari kata acak seperti `asdfgh` untuk melihat tampilan **Error**.
- Cari satu kota, tutup aplikasi, lalu buka lagi untuk melihat kota terakhir dimuat otomatis (**Local Storage**).
