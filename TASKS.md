# 📋 Project Roadmap: Personal Finance Tracker

Daftar tugas ini digunakan untuk melacak progress pembangunan aplikasi finance tracker premium dengan Flutter.

## Phase 1: Core Foundation & Dashboard (In Progress)
- [x] **Setup Database (SQLite):** Implementasi CRUD dasar untuk Wallet, Category, dan Transaction.
- [x] **Setup State Management (Riverpod):** Menghubungkan UI ke database dengan Notifier.
- [x] **Dashboard UI:** Tampilan utama premium dengan kartu gradien dan saldo total.
- [x] **Rupiah Localization:** Format mata uang IDR (Rp) di seluruh aplikasi.
- [x] **Add Transaction Bottom Sheet:** UI fungsional untuk input Pengeluaran/Pemasukan.
- [x] **Rupiah Input Formatter:** Format otomatis (ribuan/jutaan) saat mengetik nominal di input field.
- [x] **Line Chart Trend:** Grafik tren pengeluaran 7 hari terakhir di halaman Dashboard.

## Phase 2: Transaction & Wallet Management
- [x] **History Screen:** List transaksi lengkap dengan fitur *Filter* & *Search*.
- [x] **Wallet Manager:**
    - [x] List semua akun (Cash, Bank, E-Wallet).
    - [x] CRUD (Tambah/Edit/Hapus) dompet.
    - [x] Fitur *Transfer* saldo antar dompet.
- [x] **Category Manager:** Kustomisasi kategori dengan Icon Picker dan Color Palette.

## Phase 3: Analytics & Reporting
- [x] **Analytics Dashboard:**
    - [x] **Pie Chart:** Persentase pengeluaran per kategori.
    - [x] **Monthly Comparison:** Grafik batang perbandingan Income vs Expense.
- [x] **Data Export:** Ekspor laporan ke format CSV atau PDF.

## Phase 4: Budgeting & Savings
- [x] **Budgeting System:**
    - [x] Set limit budget bulanan per kategori.
    - [x] Progress bar indikator sisa budget.
    - [x] Warning sistem jika pengeluaran melebihi limit.
- [x] **Savings Goals:** Fitur target menabung untuk impian tertentu.

## Phase 5: Security & Polish
- [x] **Authentication:** Login dengan Biometric (Fingerprint/FaceID) atau PIN.
- [x] **Theming:** Support Full Dark Mode.
- [x] **Backup & Restore:** Backup database ke cloud atau storage lokal.
- [x] **UI/UX Refinement:** Penambahan micro-animations untuk transisi yang lebih smooth.


## Phase 6: Advanced Features
- [x] **Recurring Transactions:** Otomatis mencatat pengeluaran rutin bulanan/mingguan.
- [x] **Debt & Loan Tracker:** Manajemen hutang dan piutang dengan pengingat.
- [x] **Advanced Exports:** Export laporan ke Excel (XLSX) dan CSV.
- [x] **Search & Advanced Filtering:** Filter transaksi berdasarkan rentang nominal dan tag.
- [x] **Smart Insights (Laporan AI):** Analisis pengeluaran dan prediksi budget menggunakan AI.
- [x] **Scanner Struk (OCR):** Pindai struk fisik dengan kamera untuk input transaksi otomatis.
- [x] **Multi-Currency:** Support transaksi dan dompet dengan berbagai mata uang asing (USD, SGD, dll).

## Phase 7: Polish & Future Expansions
- [x] **Real OCR Scanner:** Integrasi Google ML Kit (On-Device) untuk mengekstrak teks dari struk secara gratis.
- [ ] **Cloud Sync & Auth:** Sinkronisasi cloud lintas perangkat menggunakan Firebase/Supabase.
- [x] **Multi-Language (I18n):** Pilihan bahasa dinamis (Indonesia, English, dll).
- [x] **Gamification:** Sistem *achievements* / *badges* untuk pengguna yang berhasil menjaga anggaran keuangan.

---
*Last Updated: April 25, 2026*
