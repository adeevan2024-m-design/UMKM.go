# UMKM.go

Aplikasi Flutter mobile-first untuk membantu usaha kecil mengelola transaksi kasir, persediaan per batch, pembelian, pelanggan, dan laporan keuangan dalam satu aplikasi. Antarmuka mengikuti desain UMKM.go — Nusantara Ledger dengan palet hijau hutan, aksen emas, permukaan terang, dan navigasi bawah yang mudah dijangkau.

## Fitur prototipe

- Onboarding, layar masuk, dan formulir pendaftaran usaha.
- Dashboard omzet, laba kotor, saldo kas, peringatan stok, dan aktivitas.
- POS dengan pencarian/kategori barang, keranjang, diskon, PPN, dan simulasi pembayaran tunai, QRIS, atau campuran.
- Persediaan batch FEFO, penyesuaian stok, stok opname, transfer, dan penerimaan pembelian.
- Pelanggan, pencatatan piutang, retur penjualan, serta pratinjau nota.
- Jurnal otomatis contoh, laba rugi, neraca, laporan usaha, dan konfirmasi tutup periode.
- Pengaturan profil usaha, hak akses tim, pencatatan biaya, dan log audit.
- Tampilan dibatasi menurut peran Pemilik, Kasir, Staff Gudang, Staff Pembelian, atau Admin Platform.
- Logo UMKM.go digunakan pada layar utama dan ikon aplikasi Android, iOS, serta web.

## Pemetaan use case BAB III

| Use case | Layar / alur prototipe |
|---|---|
| UC-01–03, UC-27 | Onboarding, daftar usaha, login, reset sandi, dan inisialisasi usaha demo |
| UC-04–08 | Pengaturan tim dan hak akses, profil/pajak/cabang, administrasi tenant, template akun, dan audit |
| UC-09–12 | Barang/jasa, satuan, stok per cabang, batch FEFO, opname, dan transfer |
| UC-13–17 | Supplier, pesanan (opsional), penerimaan, retur pembelian, dan pembayaran hutang |
| UC-18–22 | Pelanggan, penjualan dengan metode campuran/piutang, nota, retur penjualan, dan penerimaan piutang |
| UC-23–26 | Biaya, laporan, penutupan periode, dan jurnal otomatis berpasangan |

Prototipe menampilkan alur serta validasi antarmuka. Penyimpanan multi-tenant, isolasi `id_usaha`, hak akses server, transaksi basis data atomik, hashing sandi, verifikasi email, penguncian akun, dan jurnal produksi tetap memerlukan backend.

## Menjalankan aplikasi

```powershell
flutter pub get
flutter devices
flutter run
```

Windows tidak dapat membangun atau menandatangani aplikasi iOS secara lokal karena membutuhkan macOS dan Xcode. Workflow GitHub Actions di `.github/workflows/build-ios-ipa.yml` membangun IPA tanpa signing setiap kali perubahan masuk ke branch `main`, atau saat dijalankan manual dari tab **Actions**.

## Memasang di iPhone dari Windows

1. Commit dan push perubahan proyek ini ke branch `main` di GitHub. Tunggu workflow **Build iOS IPA for Sideloadly** selesai dengan status berhasil.
2. Buka hasil workflow di GitHub, unduh artifact **UMKM.go-iOS-IPA**, lalu ekstrak file `UMKM.go.ipa`.
3. Pasang Sideloadly untuk Windows dan iTunes/driver perangkat Apple. Sambungkan iPhone dengan kabel, buka kunci layar, lalu pilih **Trust/ Percayai** jika diminta.
4. Buka Sideloadly, tarik `UMKM.go.ipa` ke jendela aplikasi, pilih iPhone, lalu mulai sideload. Apple ID dimasukkan langsung ke Sideloadly—jangan masukkan kredensial ke GitHub atau commit ke repository.
5. Untuk iOS 16 ke atas, aktifkan **Settings > Privacy & Security > Developer Mode** jika diminta. Jika iPhone meminta kepercayaan pada profil pengembang, ikuti petunjuk di **Settings > General > VPN & Device Management**.

Petunjuk dan unduhan resmi: [Sideloadly](https://sideloadly.io/) dan [FAQ Sideloadly](https://sideloadly.io/faq). Signing dengan Apple ID gratis berlaku terbatas (umumnya 7 hari); Sideloadly menyediakan opsi refresh otomatis, atau aplikasi perlu di-sideload ulang setelah kedaluwarsa. IPA ini untuk pemasangan pribadi/prototipe, bukan distribusi App Store.

## Validasi

```powershell
flutter analyze
flutter test
```

## Batasan prototipe

Seluruh akun, pelanggan, transaksi, stok, angka laporan, dan jurnal di aplikasi ini adalah data demo lokal. Login/pendaftaran, pembayaran, cetak nota, integrasi perangkat kasir, dan sinkronisasi antarcabang belum terhubung ke backend. Jangan gunakan data demo ini untuk pembukuan atau transaksi nyata sebelum layanan backend, penyimpanan aman, autentikasi, dan integrasi pembayaran disiapkan.

## Informasi pengembang

| Keterangan | Identitas |
|---|---|
| Nama | Ahmad Alif Haiqal |
| NIM | 24011130331 |
| Kelas | D3MI05AM |
| Program Studi | D3 Manajemen Informatika |
