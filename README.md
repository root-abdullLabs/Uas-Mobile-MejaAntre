# MejaAntre — Simulator Denah Meja Kafe & Manajemen Antrean Interaktif

> Proyek **Ujian Akhir Semester (UAS)** Mata Kuliah **Pemrograman Mobile (`W182500033`)** · Semester Gasal 2026/2027  
> Program Studi Sistem Informasi, Fakultas Ilmu Komputer, **Universitas Mercu Buana**

![Flutter](https://img.shields.io/badge/Flutter-3.47.4-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13.3-0175C2?logo=dart&logoColor=white)
![State Management](https://img.shields.io/badge/State-ChangeNotifier_%2B_InheritedNotifier-8C3E18)
![Dependencies](https://img.shields.io/badge/External_Packages-None_(DartPad_Ready)-17664B)
![Tests](https://img.shields.io/badge/Tests-6%2F6_Passing-17664B)

**MejaAntre** adalah aplikasi simulasi operasional kafe dalam **satu file `.dart` mandiri** tanpa package eksternal dan tanpa aset lokal, sehingga siap dijalankan langsung di [`dartpad.dev`](https://dartpad.dev) maupun proyek Flutter lokal.

---

## Pratinjau Aplikasi

### Desktop 3-Pane Console (`1440 × 900`)

| Denah Ruang (Tema Terang) | Filter `Kosong (3)` (Blueprint Ghosting) |
| :---: | :---: |
| ![Desktop Denah Light](screenshots_meja_antre/01_desktop_denah_light.png) | ![Desktop Filter Kosong](screenshots_meja_antre/02_desktop_filter_kosong.png) |

| Inspektor Meja A2 | Statistik & Riwayat |
| :---: | :---: |
| ![Desktop Inspector A2](screenshots_meja_antre/03_desktop_inspector_a2.png) | ![Desktop Statistik Light](screenshots_meja_antre/04_desktop_statistik_light.png) |

| Tema Gelap (Nocturne Espresso) |
| :---: |
| ![Desktop Dark Inspector](screenshots_meja_antre/05_desktop_dark_inspector.png) |

### Mobile (`430 × 900`)

| Denah (Terang) | Antrean | Statistik | Denah (Gelap) |
| :---: | :---: | :---: | :---: |
| ![Mobile Denah Light](screenshots_meja_antre/06_mobile_denah_light.png) | ![Mobile Antrean Light](screenshots_meja_antre/07_mobile_antrean_light.png) | ![Mobile Statistik Light](screenshots_meja_antre/08_mobile_statistik_light.png) | ![Mobile Denah Dark](screenshots_meja_antre/09_mobile_denah_dark.png) |

---

## Fitur Utama

- **Denah Ruang Visual (`12` meja · `39` kursi · `3` zona):**  
  `Indoor AC` (`A1`–`A5`), `Teras` (`T1`–`T4`), dan `Bar Kopi` (`B1`–`B3`) digambar dengan `CustomPainter` top-down bergaya Skandinavia — lengkap dengan sandaran kursi melengkung, cangkir espresso saat *Terisi*, bar progres durasi makan, kartu tenda saat *Dipesan*, serta arsiran diagonal saat *Bersih-bersih*.
- **Filter Tanpa Ruang Kosong:**  
  Filter zona, status, dan kapasitas kursi (`2+`, `4+`, `6+`). Meja yang tidak cocok dipudarkan lembut sehingga tata ruang tetap utuh.
- **Aksi Meja Kontekstual:**  
  - *Kosong:* dudukkan dari antrean, input *Walk-In*, atau buat reservasi.  
  - *Terisi:* simulasi tambah pesanan (`+Rp25.000`, `+Rp50.000`, `+Rp75.000`) & *Selesaikan & Bayar*.  
  - *Dipesan:* *Check-In* atau batalkan reservasi.  
  - *Bersih-bersih:* tandai siap pakai satu per satu atau lewat tombol *Bersihkan* massal.
- **Manajemen Antrean & Smart Matching:**  
  Pencarian, filter zona preferensi, pengurutan (`Prioritas & Urutan`, `Estimasi Tercepat`, `Rombongan Terbesar`), estimasi waktu tunggu dinamis, **Duduk Otomatis**, mode **Pilih Meja** lintas tab, geser urutan naik/turun, serta form tambah tamu dengan validasi langsung.
- **Statistik, Grafik Kustom & Simulator Waktu:**  
  Donut chart multi-segmen (pembulatan *largest-remainder* selalu tepat `100%`), grafik batang arus kunjungan per jam, progres okupansi per zona, tombol `+10 Menit` / `+30 Menit` / `Auto Jalan` / `Reset Data Demo`, dan riwayat kunjungan selesai.
- **Undo / Redo & Tema Terang/Gelap:**  
  Stack snapshot immutable hingga **20 langkah** (`_CafeSnapshot`) serta transisi tema *Warm Limestone & Espresso* ↔ *Nocturne Espresso*.
- **Tata Letak Responsif:**  
  - Desktop (`>= 1060px`): 3-pane console (Sidebar kiri · Denah tengah · Panel Antrean/Inspektor kanan)  
  - Tablet (`720–1059px`): `NavigationRail`  
  - Mobile (`< 720px`): bottom `NavigationBar` + chip filter geser 2 baris + modal bottom sheet

---

## Arsitektur *State Management*

```text
Aksi Pengguna (tap meja, tambah antrean, filter, +10m, Undo/Redo, tema)
        │
        ▼
CafeController (ChangeNotifier) ◄──► Undo / Redo Stack (_CafeSnapshot, maks. 20)
        │  • state utama: _tables, _queue, _history
        │  • computed state: metrics, ETA, bestTableFor(), persentase 100%
        │  • notifyListeners()
        ▼
CafeScope (InheritedNotifier<CafeController>)
        │  • CafeScope.of(context)   → ikut rebuild saat state berubah
        │  • CafeScope.read(context) → hanya memanggil aksi tanpa rebuild ekstra
        ▼
UI Subscriber (ListenableBuilder, Denah, Inspektor, Antrean, Statistik)

* State sementara form, validasi input, hover, dan press tetap memakai StatefulWidget / setState.
```

---

## Struktur Repositori

```text
Uas-Mobile-MejaAntre/
├── meja_antre_uas.dart              # File tunggal siap tempel ke dartpad.dev
├── screenshots_meja_antre/          # 9 screenshot Desktop & Mobile
├── flutter_project/                 # Proyek Flutter web lengkap (tanpa build/.dart_tool)
│   ├── lib/main.dart
│   ├── test/widget_test.dart
│   ├── web/
│   ├── pubspec.yaml
│   ├── pubspec.lock
│   └── analysis_options.yaml
├── .gitignore
└── README.md
```

---

## Cara Menjalankan

### 1. Melalui `dartpad.dev` (Tanpa Instalasi)
1. Buka https://dartpad.dev dan pilih mode **Flutter**.
2. Hapus kode contoh bawaan.
3. Salin seluruh isi [`meja_antre_uas.dart`](meja_antre_uas.dart), tempel ke editor, lalu klik **Run**.

> Catatan: aplikasi diuji secara lokal dengan Flutter `3.47.4` (tanpa package eksternal/aset lokal). Lakukan satu kali uji tempel di `dartpad.dev` sebelum pengumpulan akhir.

### 2. Melalui Proyek Flutter Lokal
```bash
cd flutter_project
flutter pub get
flutter run -d chrome
```

---

## Hasil Verifikasi

| Pemeriksaan | Hasil |
| :--- | :--- |
| `flutter analyze` | Lulus — 0 error, 0 warning |
| `flutter test` | Lulus — 6/6 (4 unit test state management + 2 widget test `375×812` & `1440×900`) |
| `flutter build web --release` | Berhasil (Wasm dry run juga lulus) |
| Inspeksi visual browser | Bersih di `1440×900` & `430×900`, 0 console error |

