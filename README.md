# BagiPorsi (`zerohunger`)

**BagiPorsi** adalah aplikasi mobile berbasis **Flutter (Material 3)** yang mendukung **SDG 2 – Zero Hunger**. Aplikasi ini mempertemukan toko, bakery, dan warung lokal yang memiliki makanan berlebih layak konsumsi dengan masyarakat di sekitarnya—baik secara **gratis** maupun dengan **harga hemat**—sehingga mengurangi sampah makanan (*food waste*) sekaligus memperluas akses pangan.

---

## Versi 2.6.0 (27)

- Logo aplikasi baru (tangan dan hati) untuk Android dan web, menggantikan logo bawaan Flutter.
- Pintasan Scan, Dampak, dan Panduan di Beranda sama lebar.
- Detail Makanan menampilkan **hasil scan foto dari toko** sebagai catatan contoh yang hanya bisa dibaca. Pengguna tetap bisa memindai fotonya sendiri lewat menu Scan di Beranda atau Profil.
- Sisa porsi di Chat mengikuti klaim terbaru.
- Beranda menyorot satu makanan dengan batas konsumsi terdekat dalam empat jam. Gunakan Scan, Dampak, dan Panduan untuk membuka fitur terkait. Setelah ada pengambilan, tombol Dampak menampilkan kilogram yang diselamatkan.
- Peta ilustrasi menyediakan pilihan daftar, penanda toko, dan legenda. Pilihan menu, alasan surplus, stok, dan waktu produksi adalah data contoh. Tanyakan kandungan bahan dan alergen kepada penjual.
- Klaim dan riwayat tersimpan lokal. Chat adalah simulasi dalam sesi aplikasi. QR hanya digunakan untuk demo. Poin, lencana, berat makanan dan emisi ditampilkan setelah konfirmasi pengambilan.
- Katalog dan gambar kategori dibundel di APK sehingga dapat dilihat tanpa koneksi. Untuk membuat APK gunakan `flutter build apk --release` setelah menyiapkan SDK dan dependensi Android. Konfigurasi proyek memakai kunci debug untuk distribusi uji internal.
- Pengujian anonim membutuhkan berkas APK saja. ZIP sumber memuat identitas tim di README.

### Kredit foto
- [Nasi Uduk Betawi](https://commons.wikimedia.org/wiki/File:Nasi_Uduk_Betawi.jpg) oleh Gunawan Kartapranata, [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/). Ukuran foto diperkecil.
- Foto katalog lama dari Unsplash untuk [roti](https://images.unsplash.com/photo-1509440159596-0249088772ff), [sayur](https://images.unsplash.com/photo-1540420773420-3366772f4999) dan [buah](https://images.unsplash.com/photo-1619566636858-adf3ef46400b).

## Tim Pengembang (Kelompok T08 – Claude Code)

| Nama Anggota | NIM | Fokus Pengembangan |
| :--- | :--- | :--- |
| **Evan Adhyaksa Baskara** | 241110962 | Beranda, Kartu Makanan, Penerapan Material Design 3, Multi-child Layout Beranda |
| **Michael Christoffer Chu** | 241110679 | Peta & Pencarian Lokasi, Komponen Dasar Mobile UI, Layout Peta/Chat/Profil |
| **Zakky Pratama** | 241110371 | Alur Komunikasi & Chat Penjual, Single-child Layout Beranda, Responsive UI |
| **Filbert Matthew** | 241110460 | Struktur Navigasi Utama, Profil & Halaman Pendukung, Single-child Layout Pendukung, Adaptive UI & Aksesibilitas |

---

## Keunikan: Fokus pada Food Waste

Berbeda dari aplikasi pesan-antar makanan biasa, BagiPorsi menempatkan **keamanan pangan dan pengurangan food waste** sebagai inti pengalaman:

- **Informasi keamanan pangan** pada setiap makanan: waktu dimasak, **level** (`Segar`, `Baik`, `Cukup`, `Tidak layak`), **persentase kelayakan** (bar penunjuk statis), **batas konsumsi**, dan cara penyimpanan. Semua waktu dihitung dinamis dari tanggal dan jam saat aplikasi diakses, format `dd/MM/yyyy, HH.mm`.
- **Waktu produksi** dari toko (tanggal dan jam makanan dibuat) di Detail Makanan. Persentase dan level kelayakan dinilai untuk perkiraan waktu ambil (30 menit dari sekarang), dan makanan yang melewati batas aman tidak bisa diambil.
- **Jadwal pengambilan di Checkout**: tanggal dipilih lewat DatePicker (dibatasi sampai batas aman) dan jam lewat TimePicker format 24 jam. Jadwal yang sudah lewat, melewati batas aman, atau di luar **jam buka toko** ditolak.
- **Bahan, alergen, dan status halal** di Detail Makanan. Isinya data contoh dan ditandai demikian di aplikasi.
- **Laporkan masalah** pada klaim yang sudah diambil (basi, tidak sesuai deskripsi, jumlah tidak sesuai, kemasan rusak, lainnya). Laporan hanya tersimpan di perangkat.
- **Panduan cek kelayakan makanan** (lihat, cium, raba, cek waktu) dengan tips khusus per makanan.
- **Scan visual** menggunakan foto kamera atau galeri untuk memperkirakan pencahayaan, kontras dan sebaran warna. Detail sangat rendah dapat memicu saran ambil ulang. Tanpa unggahan, hasil menggunakan simulasi waktu dari katalog. Fitur ini tidak mengenali objek, bakteri atau alergen dan tidak menentukan keamanan pangan.
- **Food waste yang telah dikurangi** (kg) dan estimasi emisi CO₂e yang dihindari, tampil di Beranda, Profil, dan Dampak Baikmu. Asumsi: 0,4 kg per porsi dan 2,5 kg CO₂e per kg makanan.

## Fitur Utama

### 1. Beranda (`ListingMakanan`)
- **Hero Ramah Lingkungan**: Menampilkan pesan *"Selamatkan porsi, jaga bumi kita."* dengan app bar adaptif yang berubah warna saat halaman digulir.
- **Pencarian & Filter Multi-Kriteria**: Pencarian nama makanan atau toko secara *real-time*, filter kategori horizontal (`Semua`, `Ayam`, `Nasi`, `Sarapan`, `Bakery`, dll.), filter preferensi (`Porsi gratis` / `Harga hemat`), serta pengurutan (`Rekomendasi`, `Terdekat`, `Stok terbanyak`, `Paling segar`, `Segera dikonsumsi`).
- **Ringkasan Food Waste & Level Keamanan**: kartu food waste yang telah dikurangi, serta label level keamanan dan batas konsumsi pada setiap kartu makanan.
- **Akses Cepat Aktivitas & Favorit**: Tombol di bilah atas untuk membuka **Restoran Favorit**, **Riwayat Pengambilan**, dan **Notifikasi Aktivitas** yang terhubung langsung dengan status klaim.

### 2. Peta Lokasi (`Peta`)
- **Eksplorasi Sekitar**: Visualisasi peta interaktif dengan penanda lokasi toko (*pin*) yang menampilkan harga atau label `GRATIS`.
- **Filter & Lembar Geser (*Draggable Sheet*)**: Pencarian lokasi/toko dan chip filter (`Terdekat`, `Gratis`, `Di bawah Rp15rb`, `Stok terbatas`, `Paling segar`) yang langsung memperbarui pin peta dan kartu toko terpilih.

### 3. Alur Klaim & Sistem Poin Kebaikan (`DetailMakanan`, `KlaimSaya`, `ClaimStore`)
- **Klaim Porsi dengan Kuantitas**: Pengguna memilih jumlah porsi pada halaman detail makanan, lalu mendapatkan kode pengambilan unik beserta **QR Code** simulasi.
- **Penyelesaian Pesanan dari Awal hingga Akhir**:
  - Klaim aktif menampilkan batas waktu pengambilan, tombol **Kode & QR**, **Selesaikan pengambilan**, **Hubungi penjual**, **Petunjuk ambil**, dan **Batalkan klaim**.
  - Saat pengguna menekan **Selesaikan pengambilan** (baik dari kartu klaim maupun dari lembar QR), status pesanan berpindah ke **Riwayat (`Diambil`)**.
  - Setiap **1 porsi** makanan yang selesai diambil otomatis memberikan **+10 Poin Kebaikan**, menambah jumlah **Porsi Diselamatkan**, serta menghitung **Total Penghematan**.

### 4. Chat Penjual (`PilihRestoran` & `ChatPenjual`)
- **Katalog & Percakapan Terpisah per Toko**: Pengguna dapat memilih restoran dari katalog untuk memulai percakapan, mengirim pesan, atau menggunakan *chip* balasan cepat (*quick reply*).
- **Penyimpanan Draf & Tutup Percakapan**: Draf pesan tersimpan otomatis per toko. Percakapan dapat **ditutup** atau **dibuka kembali** (hanya mengatur percakapan, tidak mengubah status klaim; pengambilan diselesaikan di tab Klaim). Chat menampilkan info klaim aktif dan pertanyaan cepat *Kapan makanan ini dimasak?*.

### 5. Profil & Halaman Pendukung (`Profil`, `ProfilDetailPage`, `ProfilEditPage`, `TempatTersimpanPage`, `profil_pages.dart`)
- **Detail & Ubah Profil**:
  - Kartu identitas di Profil menampilkan nama, level kebaikan, serta statistik poin, porsi, dan food waste. Tombol edit membuka halaman detail profil (`ProfilDetailPage`) dengan statistik nyata (poin, porsi, food waste).
  - Tombol **Ubah profil** membuka form edit profil (`ProfilEditPage`) untuk mengubah **Nama lengkap**, **Nomor ponsel (`+62`)**, **Email**, dan **Jenis kelamin** melalui *bottom sheet* interaktif (*"Apa jenis kelaminmu?"*).
- **Tempat Tersimpan Multi-Lokasi (`TempatTersimpanPage`)**:
  - Mendukung penyimpanan banyak lokasi sekaligus: **Rumah**, **Tempat Kerja**, serta lokasi favorit tambahan melalui **Tambah baru** (misalnya `Kampus`, `Kos`, `Gym`).
  - Pengguna dapat memilih lokasi aktif maupun menghapus lokasi tersimpan.
- **Halaman Fitur Terdedikasi**:
  - **Poin Kamu (`PoinKamuPage`)**: Menampilkan total poin, **Tingkatan Level Kebaikan** (`Pemula Pangan`, `Penyelamat Porsi`, `Pahlawan Zero Hunger`), dan riwayat perolehan poin per klaim.
  - **Dampak Baikmu (`DampakBaikPage`)**: Menampilkan metrik porsi diselamatkan, estimasi penghematan rupiah, komitmen SDG 2 Zero Hunger, dan daftar makanan yang telah diselamatkan.
  - **Restoran Favorit (`RestoranFavoritPage`)**: Daftar toko yang ditandai favorit dari Beranda maupun Peta.
  - **Pusat Bantuan (`PusatBantuanPage`)** & **Tentang BagiPorsi (`TentangBagiPorsiPage`)**: Halaman FAQ interaktif dan informasi misi keberlanjutan aplikasi.

---

## Struktur Proyek

```text
lib/
├── main.dart                      # Entrypoint aplikasi & konfigurasi tema Material 3
├── data/
│   ├── chat_store.dart            # State management percakapan, draf, dan status chat per toko
│   ├── claim_store.dart           # State management klaim aktif, riwayat, poin, level, & penghematan
│   ├── food_catalog.dart          # Data katalog makanan dan toko
│   ├── food_freshness.dart        # Data & level keamanan pangan (dimasak, batas aman)
│   └── user_profile_store.dart    # State management profil pengguna, daftar lokasi tersimpan, & favorit
├── design/
│   └── bagi_porsi_theme.dart      # Palet warna BagiPorsi & tema Material 3
├── screens/
│   ├── (navigasi 5 tab ada di main.dart: Beranda, Peta, Klaim, Chat, Profil)
│   ├── listing_makanan.dart       # Halaman Beranda, pencarian, kategori, dan kartu makanan
│   ├── detail_makanan.dart        # Halaman detail makanan & sheet konfirmasi klaim
│   ├── peta.dart                  # Halaman Peta interaktif & filter lokasi
│   ├── klaim_saya.dart            # Halaman Klaim Aktif, Riwayat, penyelesaian klaim, & QR Code
│   ├── pilih_restoran.dart        # Daftar percakapan & pemilihan toko untuk chat
│   ├── chat_penjual.dart          # Ruang percakapan dengan penjual & balasan cepat
│   ├── profil.dart                # Halaman utama Profil
│   ├── profil_edit.dart           # Halaman Detail Profil & Ubah Profil (nama, ponsel, email, gender)
│   ├── profil_pages.dart          # Halaman Poin Kamu, Dampak Baikmu, Pusat Bantuan, & Tentang BagiPorsi
│   ├── cek_kelayakan.dart         # Panduan cek kelayakan makanan & simulasi scan
│   ├── lokasi.dart                # Halaman Tempat Tersimpan (multi-lokasi: Rumah, Kerja, Tambah baru)
│   └── restoran_favorit.dart      # Halaman daftar Restoran Favorit
└── widgets/
    ├── app_search_bar.dart        # Komponen bilah pencarian konsisten
    ├── claim_scope.dart           # InheritedNotifier pengelola akses store lintas halaman
    ├── freshness_widgets.dart     # Badge level, kartu keamanan pangan, ringkasan food waste
    ├── feature_widgets.dart       # Komponen kartu dan foto makanan bersama
    └── home_quick_actions.dart    # Widget komponen aksi ringkas
```

---

## Cara Menjalankan Aplikasi

1. Pastikan **Flutter SDK** dengan Dart `^3.11.1` telah terpasang:
   ```bash
   flutter --version
   ```
2. Unduh seluruh dependensi paket:
   ```bash
   flutter pub get
   ```
3. Jalankan aplikasi di emulator, perangkat fisik, atau web:
   ```bash
   flutter run
   ```
4. Jalankan analisis kode statis dan seluruh pengujian widget/unit:
   ```bash
   flutter analyze
   flutter test
   ```

## Logo Aplikasi

Ikon aplikasi memakai tangan dan hati putih di latar hijau, sama dengan logo di header aplikasi (`Icons.volunteer_activism_outlined`, Material Icons, Apache 2.0). Ikon sudah terpasang untuk Android (ikon biasa dan *adaptive icon*) serta web. Untuk membuat ulang, jalankan `python tool/generate_icons.py <path font Material Icons>` (butuh Pillow; lokasi font tertulis di dalam skrip).

Build APK: `flutter build apk --release` (hasil di `build/app/outputs/flutter-apk/app-release.apk`).
