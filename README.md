# Toko Emas (Flutter)

Aplikasi/website penjualan emas dengan **navbar responsif** dan **carousel otomatis**.

## Cara menjalankan
1. Pastikan Flutter SDK sudah terpasang (`flutter --version`).
2. Ekstrak zip, masuk ke folder proyek, lalu generate folder platform (android/ios/web):
   ```
   flutter create . --platforms=web,android,ios
   flutter pub get
   ```
3. Jalankan:
   ```
   flutter run -d chrome     # website
   flutter run               # android/ios
   ```
4. Build website: `flutter build web`

## Struktur
- `lib/main.dart` : seluruh kode (navbar, carousel, daftar produk, kontak)
- `test/widget_test.dart` : pengujian tampilan dan alur keranjang/checkout

## Kustomisasi cepat
- Nama toko: konstanta `namaToko` di `main.dart`
- Slide carousel: list `_slides` di `HeroCarousel`
- Produk & harga: list `produkList` (harga hanya contoh, ganti dengan data asli/API)
- Nomor WhatsApp: teks di halaman Kontak

## Keranjang dan pemesanan
- Ikon keranjang di kanan atas membuka daftar barang yang dipilih.
- Jumlah barang dapat ditambah, dikurangi, atau dihapus; total harga diperbarui otomatis.
- Checkout meminta nama dan nomor telepon, lalu menyediakan pengiriman kurir berasuransi atau pengambilan di toko.
- Pembayaran yang tersedia: transfer bank, QRIS, atau pembayaran langsung di toko untuk pesanan yang diambil di toko.
- Checkout saat ini hanya contoh antarmuka: pesanan belum dikirim atau disimpan ke server dan pembayaran belum diproses. Sambungkan ke backend/gateway pembayaran sebelum transaksi sungguhan.
