<div align="center">

# 💰 DOMPETLOG

**Aplikasi Pelacak Keuangan Pribadi Offline-First Berbasis Flutter & SQLite**

*Catat pemasukan dan pengeluaran harian, jadwalkan transaksi berulang otomatis, pantau batas pengeluaran dengan peringatan cerdas 80% & 100%+, serta kelola penyimpananmu secara real-time.*

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-07405E?style=for-the-badge&logo=sqlite&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=black)

</div>

---

## ✨ Fitur Utama

* **Kartu Penyimpanan & Saldo Real-Time (`BalanceCard`)**
  * Menggabungkan saldo penyimpanan awal (`AppPreferences.initialBalance`) dengan mutasi transaksi SQLite (`totalIncome - totalOutcome`) melalui `TransactionRepository.getSummary()`.
  * Fitur **sembunyikan/tampilkan saldo** (`hideBalance`) serta pengaturan nominal penyimpanan awal langsung dari kartu utama.
* **Manajemen Transaksi Penuh (CRUD + SQLite)**
  * Pencatatan pemasukan (`income`) dan pengeluaran (`outcome`) lengkap dengan judul, nominal, kategori, ikon, warna kategori, dan tanggal.
  * Dukungan **geser pada item transaksi** (`TransactionItemCard`): geser ke kanan untuk menghapus (dengan dialog konfirmasi) dan geser ke kiri untuk mengedit.
* **Visualisasi Grafik Interaktif**
  * Filter periode waktu mulus (`TimePeriodSelector` dengan indikator meluncur `AnimatedPositioned`): **Semua**, **Hari Ini**, **Minggu Ini**, **Bulan Ini**, dan **Tahun Ini**.
  * Grafik garis ganda (`TransactionDualLineChart`) pada mode **Semua Transaksi**, serta pilihan **Grafik Waktu** (`TransactionSummaryChart`) dan **Grafik Kategori / Donut Pie Chart** (`TransactionCategoryPieChart`) khusus pada halaman **Income** dan **Outcome**.
* **Otomatisasi Jadwal Pemasukan & Pengeluaran**
  * Kelola jadwal rutin harian (`daily`), mingguan (`weekly`), dan bulanan (`monthly`) lewat `AutoScheduleBaseView` (`IncomeOutomaticScreen` & `OutcomeOutomaticScreen`) yang tersimpan ke tabel `auto_transactions` di SQLite.
  * Eksekusi otomatis jadwal jatuh tempo saat aplikasi dibuka melalui `TransactionRepository.executeDueAutoTransactions()`, lengkap dengan pencegahan duplikasi di hari yang sama (`last_executed_date`).
* **Batasi Pengeluaran & Peringatan Cerdas (`LimitSpendingScreen` & `SpendingLimitService`)**
  * Bersifat peringatan (tidak memblokir pencatatan transaksi) untuk periode **Per Hari**, **Per Bulan**, atau **Per Tahun**.
  * Memantau progres penggunaan anggaran secara otomatis dan memicu peringatan saat menyentuh ambang **80% (Hampir Batas)** maupun **100%+ (Melewati Batas)**.
* **Notifikasi Dalam Aplikasi & Status Bar HP (`NotificationScreen` & `NotificationService`)**
  * Terintegrasi dengan `flutter_local_notifications` untuk memunculkan notifikasi sistem pada *status bar* perangkat Android serta menyimpan riwayat notifikasi dalam aplikasi.
  * Saklar aktif/nonaktif terpisah untuk peringatan **80%** dan **100%+**, fitur tandai dibaca, hapus riwayat, dan tombol uji notifikasi sistem.
* **Reset Data Bersih Seperti Baru**
  * Tombol **Reset Data Aplikasi** di `AppDrawer` dengan konfirmasi yang menghapus database SQLite (`dompetlog.db`), membersihkan `SharedPreferences`, menginisialisasi ulang database kosong, dan mengarahkan kembali ke rute `/`.

---

## 🗂️ Struktur Arsitektur Proyek

```text
lib/
├── main.dart                                      # Inisialisasi AppPreferences, SQLite, jadwal otomatis & notifikasi
├── core/
│   ├── app_color.dart                             # Palet warna utama aplikasi
│   ├── app_image.dart                             # Konstanta aset gambar & logo
│   └── app_route.dart                             # Konfigurasi rute navigasi (go_router)
├── data/
│   ├── app_preferences.dart                       # Penyimpanan preferensi & pengaturan lokal (SharedPreferences)
│   ├── database/
│   │   └── database_helper.dart                   # Manajemen koneksi, skema & reset database SQLite
│   ├── model/
│   │   ├── auto_transaction_model.dart            # Model data jadwal transaksi berulang
│   │   └── drawer_menu_item.dart                  # Model item menu navigasi drawer
│   ├── repository/
│   │   └── transaction_repository.dart            # Operasi CRUD transaksi, ringkasan saldo & eksekusi jadwal
│   └── service/
│       ├── spending_limit_service.dart            # Evaluasi ambang batas pengeluaran (80% & 100%+)
│       └── notification_service.dart              # Manajemen channel & tampilan notifikasi lokal Android
└── presentation/
    ├── home_screen/
    │   ├── home_screen.dart                       # Beranda utama, ringkasan saldo & transaksi terbaru
    │   └── widget/
    │       ├── app_drawer.dart                    # Drawer navigasi & aksi reset data aplikasi
    │       └── balance_card.dart                  # Kartu penyimpanan saldo & toggle visibilitas
    ├── transaction_screen/
    │   ├── transaction_screen.dart                # Halaman daftar & grafik transaksi
    │   └── widget/
    │       ├── time_period_selector.dart          # Selector periode waktu beranimasi
    │       ├── transaction_dual_line_chart.dart   # Grafik garis pemasukan vs pengeluaran
    │       ├── transaction_summary_chart.dart     # Grafik batang per periode
    │       └── transaction_category_pie_chart.dart# Grafik donat proporsi per kategori
    ├── control_transaction_screen/
    │   ├── limit_spending_screen.dart             # Pengaturan batas pengeluaran per periode
    │   ├── income_outomatic_screen.dart           # Halaman pemasukan otomatis
    │   ├── outcome_outomatic_screen.dart          # Halaman pengeluaran otomatis
    │   └── widget/
    │       ├── auto_schedule_base_view.dart       # View utama jadwal otomatis terhubung SQLite
    │       ├── spending_progress_card.dart        # Kartu progres & status batas pengeluaran
    │       ├── spending_period_selector.dart      # Pemilih periode batas (Harian/Bulanan/Tahunan)
    │       └── spending_alert_info_box.dart       # Informasi aturan ambang peringatan
    ├── notification_screen/
    │   └── notification_screen.dart               # Saklar peringatan & riwayat notifikasi dalam aplikasi
    └── widgets/
        └── transaction_item_card.dart             # Kartu item transaksi dengan gesture geser edit/hapus