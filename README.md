# SI Toko Firmana (Mobile App)

Aplikasi mobile Flutter terintegrasi REST API PHP & MySQL (db_toko_firnama).

## Daftar Halaman
1. Splash Screen (/)
2. Login & Register (/login, /register)
3. Dashboard Utama (/dashboard)
4. Master Barang & Detail Barang (/barang, /detail-barang)
5. Input Transaksi (/transaksi)
6. Laporan & Audit Trail (/laporan)
7. Notifikasi & Profil (/notifikasi, /profil)

## Cara Menjalankan
1. Aktifkan Apache & MySQL di XAMPP dengan database db_toko_firnama.
2. Salin backend/api.php ke C:\xampp\htdocs\toko-firnama\.
3. Jalankan: flutter pub get && flutter run -d chrome
