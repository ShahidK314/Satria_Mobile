# 🛡️ SATRIA Mobile

**Sistem Administrasi TOR & LPJ Terintegrasi AI - Politeknik Negeri Jakarta (PNJ)**

![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![Google Gemini](https://img.shields.io/badge/Google%20Gemini-8E75B2?style=for-the-badge&logo=googlebard&logoColor=white)
![Laravel API](https://img.shields.io/badge/Laravel%20API-FF2D20?style=for-the-badge&logo=laravel&logoColor=white)

SATRIA Mobile adalah platform digital berstandar _Enterprise_ resmi untuk Politeknik Negeri Jakarta (PNJ). Aplikasi ini dirancang untuk memangkas birokrasi, mempercepat pencairan dana, dan menjamin akuntabilitas data dalam proses pengajuan anggaran kegiatan (TOR, KAK, RAB) hingga Laporan Pertanggungjawaban (LPJ).

Diperkuat dengan Kecerdasan Buatan (AI) mutakhir, SATRIA membawa otomatisasi administrasi kampus ke level selanjutnya.

---

## ✨ Fitur Unggulan (Key Features)

### 🤖 AI-Powered Automation

- **Smart OCR Scanner:** Terintegrasi dengan _Google ML Kit_. Memindai nota/struk belanja secara _on-device_ dengan algoritma _Smart Regex_ multi-tahap yang cerdas—mampu mengabaikan nomor telepon, NIK, atau kuantitas barang, dan secara presisi mengekstrak _Grand Total_ belanja.
- **SATRIA Bot (Asisten Virtual):** Ditenagai oleh **Google Gemini 3.1 Flash-Lite**. Chatbot interaktif ini memahami _Buku Panduan PNJ_, menolak pertanyaan di luar konteks kampus, dan menyajikan jawaban yang rapi menggunakan format _Markdown_.

### 📊 Sistem Pendukung Keputusan (SPK WASPAS)

- **Evaluasi Kinerja Jurusan:** Fitur analitik untuk merangking kinerja tiap jurusan berdasarkan 4 kriteria utama (Perencanaan, Kedisiplinan Waktu, Akurasi Anggaran, dan Ketepatan LPJ).
- **Kalkulasi Real-Time:** Dilengkapi _Dashboard_ eksekutif interaktif yang menampilkan _Leaderboard_ dengan UI/UX premium, transisi mulus, dan rincian logika matematika mesin WASPAS secara _Live_.

### 🔐 Keamanan & Akses

- **Multi-Role Authentication (RBAC):** Hak akses yang terisolasi secara dinamis untuk _Pengusul, Verifikator, PPK, Wakil Direktur 2, Bendahara, Direktur, dan Admin_.
- **Enterprise-Grade Security:** Kredensial diamankan menggunakan `flutter_secure_storage` dan brankas enkripsi `.env`. Didukung autentikasi _Biometrik_ (Sidik Jari/FaceID) menggunakan `local_auth`.

### 🚀 Manajemen Alur Kerja

- **Tracking Usulan Real-Time:** Pantau alur dokumen secara transparan (Draft ➔ Diajukan ➔ Verifikasi ➔ Revisi ➔ Disetujui ➔ Cair).
- **Premium UI/UX:** Dibangun dengan pedoman _Material 3_, memberikan pengalaman visual yang elegan dengan efek _Zebra Striping_ pada tabel data, _Glassmorphism_, dan _Haptic Feedback_ untuk sensasi navigasi yang mewah.

---

## 🛠️ Teknologi yang Digunakan (Tech Stack)

**Frontend (Mobile):**

- **Framework:** [Flutter](https://flutter.dev/) (SDK 3.x)
- **Language:** Dart
- **State Management & UI:** `StatefulWidget`, Material 3
- **AI & ML Integration:** `google_generative_ai`, `google_mlkit_text_recognition`
- **Security:** `flutter_secure_storage`, `local_auth`, `flutter_dotenv`

**Backend Target:**

- **Framework:** Laravel 11 (RESTful API)
- **Database:** MySQL / MariaDB
- **Auth:** Laravel Sanctum (JWT Bearer Token)

---

## 📂 Struktur Direktori Proyek

satria_mobile/
├── .env # Brankas Environment (API Keys)
├── lib/
│ ├── main.dart # Entry point aplikasi & Global Theme (Material 3)
│ ├── screens/ # Halaman Antarmuka (UI)
│ │ ├── splash_screen.dart # Transisi awal aplikasi
│ │ ├── login_screen.dart # Autentikasi (Form & Biometric)
│ │ ├── dashboard_screen.dart # Halaman utama (Dinamis per Role)
│ │ ├── lpj_upload_screen.dart # Form unggah LPJ dengan Smart OCR Scanner
│ │ ├── chatbot_screen.dart # Asisten virtual SATRIA Bot (Gemini AI)
│ │ ├── evaluasi_kinerja_screen.dart # Leaderboard SPK WASPAS
│ │ └── detail_usulan_spk_screen.dart # Bedah logika mesin & Tabel Usulan
│ ├── services/ # Logika Bisnis & Pemanggilan REST API
│ │ ├── auth_service.dart # Layanan login, token, biometrik
│ │ └── evaluasi_service.dart # Pengolah data SPK
│ └── utils/ # Fungsi Bantuan (Helper)
│ └── format_helper.dart # Format mata uang (Rupiah), Tanggal, dll.
└── pubspec.yaml # Manajemen dependensi aplikasi
🚀 Panduan Instalasi (Getting Started)
Persyaratan Sistem
Pastikan Anda telah menginstal lingkungan pengembangan berikut:

Flutter SDK (Versi terbaru)

Android Studio / Visual Studio Code

Emulator Android / iOS Simulator (Atau perangkat fisik)

Backend API SATRIA (Laravel) yang sudah berjalan di localhost atau server produksi.

Langkah-langkah Instalasi
Clone Repositori

Bash
git clone [https://github.com/Rach117/Satria-Mobile.git](https://github.com/Rach117/Satria-Mobile.git)
cd Satria-Mobile
Unduh Dependensi (Packages)

Bash
flutter pub get
Konfigurasi Environment (.env)
Buat file bernama .env di direktori utama (root) proyek, lalu tambahkan konfigurasi API Key dan Base URL Anda:

Cuplikan kode
GEMINI_API_KEY=masukkan_api_key_gemini_anda_disini
(Pastikan file .env sudah terdaftar di pubspec.yaml pada bagian assets).

Konfigurasi URL API (Lokal/Produksi)
Perbarui variabel URL API Backend di dalam file-file lib/services/ (Gunakan http://10.0.2.2:8000/api jika menggunakan Emulator Android lokal).

Jalankan Aplikasi

Bash
flutter run
👥 Alur Pengguna (User Roles)
Sistem ini memfasilitasi birokrasi lintas unit di lingkungan kampus:

Pengusul: Membuat KAK/RAB, memantau progress, dan memindai nota LPJ via OCR.

Verifikator: Memeriksa kelengkapan administrasi pengajuan.

PPK (Pejabat Pembuat Komitmen): Memberikan persetujuan teknis pengadaan.

Wakil Direktur 2: Memberikan pengesahan akhir ketersediaan dana kampus.

Bendahara: Melakukan pencairan dana dan memvalidasi nota transaksi LPJ.

Direktur: Memantau laporan distribusi anggaran dan Leaderboard evaluasi kinerja SPK.

Admin IT: Mengelola tiket bantuan, master data, dan log aktivitas keamanan.

👨‍💻 Tim Pengembang (Kelompok 5)
Aplikasi ini dikembangkan sebagai bentuk implementasi Project Based Learning (PBL) Kelas TI-4C, Program Studi Teknik Informatika, Politeknik Negeri Jakarta.

Frontend / Mobile Developer: M. Shahid Kustiawan

Backend Developer: Fadla Rachmandani

Anggota: Muhammad Fatih Ammario S.R & Christino Hirasdo W.

📞 Dukungan & Bantuan
Jika menemukan masalah (bug) atau memiliki pertanyaan seputar pengembangan aplikasi ini, silakan hubungi tim pengembang di repositori ini.

© 2026 Program Studi Teknik Informatika - Politeknik Negeri Jakarta. All rights reserved.
