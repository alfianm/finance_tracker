# Finance Tracker

Finance Tracker adalah aplikasi Flutter untuk mencatat dan memantau keuangan pribadi. Aplikasi ini mendukung pencatatan pemasukan, pengeluaran, transfer antar dompet, analitik bulanan, budgeting, target tabungan, backup data, export laporan, sampai scanner struk berbasis OCR.

## Fitur

- Dashboard ringkasan saldo, pemasukan, pengeluaran, transaksi terbaru, dan tren pengeluaran 7 hari.
- Manajemen transaksi pemasukan, pengeluaran, dan transfer.
- Riwayat transaksi dengan pencarian dan filter.
- Manajemen dompet untuk cash, rekening bank, e-wallet, dan saldo multi-currency.
- Manajemen kategori dengan ikon dan warna kustom.
- Analitik keuangan dengan pie chart pengeluaran per kategori dan perbandingan income vs expense bulanan.
- Smart insights untuk membaca pola pengeluaran dan status budget.
- Budget bulanan per kategori dengan indikator progress dan peringatan saat limit terlampaui.
- Savings goals untuk membuat target tabungan dan memantau progresnya.
- Recurring transactions untuk transaksi rutin harian, mingguan, bulanan, atau tahunan.
- Debt & loan tracker untuk mencatat hutang/piutang dan status pembayaran.
- Scanner struk menggunakan Google ML Kit OCR untuk mendeteksi nominal dan catatan dari foto struk.
- Export laporan ke CSV dan Excel.
- Backup dan restore data lokal.
- PIN credential hashing dan security gate.
- Dark mode dan pilihan bahasa Indonesia/English.
- Gamification melalui achievement/badge.

## Tech Stack

- Flutter
- Dart SDK `^3.11.5`
- Riverpod untuk state management
- GoRouter untuk routing
- SQLite/Sqflite untuk database lokal
- FL Chart untuk grafik
- Google ML Kit Text Recognition untuk OCR
- File Picker, Share Plus, dan Excel untuk export/backup

## Prasyarat

Pastikan perangkat sudah memiliki:

- Flutter SDK yang kompatibel dengan Dart SDK `^3.11.5`
- Android Studio atau Xcode jika ingin menjalankan aplikasi di emulator/perangkat mobile
- Chrome jika ingin menjalankan versi web
- CocoaPods untuk build iOS/macOS

Cek instalasi Flutter:

```bash
flutter doctor
```

## Instalasi

Clone repository, lalu masuk ke folder project:

```bash
git clone <repository-url>
cd finance-tracker
```

Install dependency Flutter:

```bash
flutter pub get
```

Jika dependency native iOS/macOS diperlukan:

```bash
cd ios
pod install
cd ..
```

## Menjalankan Aplikasi

Cek device yang tersedia:

```bash
flutter devices
```

Jalankan di device default:

```bash
flutter run
```

Jalankan di Chrome:

```bash
flutter run -d chrome
```

Jalankan di Android:

```bash
flutter run -d android
```

Jalankan di iOS simulator:

```bash
flutter run -d ios
```

Catatan OCR: Google ML Kit Text Recognition berjalan untuk platform mobile. Pada web, scanner struk menggunakan fallback karena ML Kit tidak mendukung Chrome secara langsung.

## Build

Build APK Android:

```bash
flutter build apk
```

Build Android App Bundle:

```bash
flutter build appbundle
```

Build web:

```bash
flutter build web
```

Build iOS:

```bash
flutter build ios
```

## Testing

Jalankan unit/widget test:

```bash
flutter test
```

Test yang tersedia saat ini mencakup:

- Mapping theme mode ke nilai penyimpanan.
- Serialisasi metadata kategori.
- Serialisasi progress savings goal.
- Hash dan verifikasi PIN tanpa menyimpan PIN asli.

## Struktur Project

```text
lib/
  core/
    database/      Database helper SQLite
    l10n/          Translasi Indonesia dan English
    router/        Konfigurasi GoRouter
    theme/         Theme light/dark
    utils/         Formatter dan helper umum
  features/
    analytics/     Analitik, chart, dan smart insights
    budget/        Budget bulanan per kategori
    dashboard/     Ringkasan utama aplikasi
    gamification/  Achievement dan badge
    reports/       Export laporan
    savings/       Target tabungan
    security/      PIN credential dan security gate
    settings/      Tema, bahasa, backup, restore, export
    transactions/  Transaksi, kategori, recurring, debt, OCR scanner
    wallets/       Dompet dan saldo
```

## Data Lokal

Aplikasi menggunakan SQLite sebagai penyimpanan lokal. Data transaksi, dompet, kategori, budget, target tabungan, recurring transaction, dan debt tracker disimpan di database lokal perangkat.

Gunakan menu Settings untuk:

- Backup data ke file JSON.
- Restore data dari backup.
- Export transaksi ke CSV.
- Export transaksi ke Excel.

## Catatan Development

Folder build Flutter dapat berukuran besar, terutama setelah build Android/iOS:

```bash
flutter clean
```

Gunakan command tersebut jika ingin membersihkan artifact build lokal. Setelah itu jalankan lagi:

```bash
flutter pub get
```

## Status

Project ini sudah memiliki fitur utama untuk finance tracker personal, termasuk dashboard, transaksi, wallet, budget, savings, analytics, OCR scanner, export, backup/restore, multi-language, dark mode, dan achievements. Cloud sync lintas perangkat belum tersedia.
