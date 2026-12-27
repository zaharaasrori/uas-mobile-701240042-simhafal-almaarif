# SIMAHFAL Al-Ma'arif

**Sistem Informasi Pemantauan Hafalan Santri**

SIMAHFAL Al-Ma'arif merupakan aplikasi berbasis Android yang dikembangkan menggunakan Flutter untuk membantu pengelolaan data santri, pencatatan presensi, pemantauan hafalan, pengelolaan tugas rumah, serta penyampaian laporan perkembangan santri kepada orang tua melalui WhatsApp.

## SCREENSHOT TERSEDIA LENGKAP DI FOLDER SCREENSHOOT

## Fitur Aplikasi

### 1. Login Admin
Autentikasi untuk membatasi akses aplikasi kepada admin.

### 2. Dashboard
Menampilkan ringkasan jumlah santri, tugas rumah, dan menu utama aplikasi.

### 3. Manajemen Data Santri
1. Menambahkan data santri.
2. Mengubah data santri.
3. Menghapus data santri.
4. Mencari dan memfilter data berdasarkan kelas.
5. Melihat detail santri.

### 4. Presensi Santri
Mencatat kehadiran santri dengan status:
1. Hadir.
2. Izin.
3. Sakit.
4. Alfa.

### 5. Pemantauan Hafalan
Mencatat perkembangan hafalan santri, termasuk setoran baru dan murojaah.

### 6. Tugas Rumah
Memberikan tugas kepada orang tua untuk mendampingi dan mengingatkan santri dalam menjaga hafalan, terutama selama masa liburan.

### 7. Laporan WhatsApp
1. Membuat laporan individual untuk setiap santri.
2. Menyiapkan laporan secara berurutan kepada wali santri.
3. Memuat rekap presensi dan hafalan selama 15 hari.
4. Pengiriman dilakukan secara manual oleh admin melalui WhatsApp.

### 8. Pengingat
Menyediakan notifikasi lokal untuk membantu admin mengingat jadwal pengiriman laporan.

### 9. Pemulihan Akun
Menyediakan fitur pemulihan akun menggunakan kode pemulihan lokal.

## Teknologi yang Digunakan

| Teknologi | Kegunaan |
|---|---|
| Flutter | Framework pengembangan aplikasi |
| Dart | Bahasa pemrograman |
| SQLite (sqflite) | Penyimpanan database lokal |
| Provider | State management |
| url_launcher | Integrasi pembukaan WhatsApp |
| flutter_local_notifications | Notifikasi lokal |
| crypto | Hashing SHA-256 |

## Struktur Proyek

```text
simhafal_almaarif/
├── android/
├── assets/
├── ios/
├── lib/
│   ├── data/
│   ├── providers/
│   ├── screens/
│   ├── services/
│   ├── main.dart
│   ├── theme.dart
│   └── utils.dart
├── test/
├── web/
├── pubspec.yaml
└── README.md
```

## Persyaratan Sistem

1. Flutter SDK minimal 3.35.0.
2. Dart SDK 3.9.0.
3. Android Studio atau Visual Studio Code.
4. Perangkat Android.

## Cara Menjalankan Proyek

1. Clone repository:

```bash
git clone https://github.com/zaharaasrori/uas-mobile-701240042-simhafal-almaarif.git
```

2. Masuk ke folder proyek:

```bash
cd uas-mobile-701240042-simhafal-almaarif
```

3. Install dependencies:

```bash
flutter pub get
```

4. Jalankan aplikasi:

```bash
flutter run
```

5. Periksa kode:

```bash
flutter analyze
```

## Download APK

**SIMAHFAL Al-Ma'arif v1.0.0**

[Download APK Release](https://github.com/zaharaasrori/uas-mobile-701240042-simhafal-almaarif/releases/tag/v1.0.0)

## Catatan Pengembangan

1. Database pada versi ini masih menggunakan SQLite lokal.
2. Data belum tersinkronisasi otomatis antarperangkat.
3. Pengiriman WhatsApp memerlukan konfirmasi manual admin.
4. Notifikasi menggunakan sistem notifikasi lokal Android.
5. Pemulihan akun belum menggunakan verifikasi OTP melalui email atau WhatsApp.

## Pengembangan Selanjutnya

1. Integrasi database online untuk mendukung penggunaan beberapa admin.
2. Sinkronisasi data santri, presensi, hafalan, dan tugas rumah.
3. Pengembangan sistem verifikasi OTP untuk pemulihan akun.
4. Penyempurnaan laporan perkembangan hafalan.

## Informasi Proyek

**Nama Aplikasi:** SIMAHFAL Al-Ma'arif  
**Versi:** 1.0.0  
**Platform:** Android  
**Framework:** Flutter  
**Repository:** [GitHub SIMAHFAL Al-Ma'arif](https://github.com/zaharaasrori/uas-mobile-701240042-simhafal-almaarif)

---

Dikembangkan sebagai proyek Ujian Akhir Semester.
