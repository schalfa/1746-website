# Website 1746 — starter kit

Website pemesanan jahit dengan tampilan **monochrome + retro pop**: dasar hitam/putih tulang, aksen merah bata, tipografi editorial. Nama utama ditampilkan sebagai **1746**, dengan **Valechia** sebagai identitas pendamping.

## Fitur yang disiapkan
- Pelanggan tidak membuat akun dengan email/password.
- Pelanggan memverifikasi nomor WhatsApp/telepon dengan OTP SMS.
- Jika nomor pernah digunakan, ukuran dari pesanan terakhir ditampilkan; pelanggan memilih masih sama atau mengisi ukuran baru.
- Setiap pesanan menyimpan salinan ukuran yang dipakai saat itu, sehingga riwayat ukuran lama tidak tertimpa.
- Nomor antrean dibuat otomatis oleh database saat pesanan disimpan.
- Dashboard admin: daftar pesanan diurutkan berdasarkan tenggat terdekat, lalu waktu pesanan dibuat; admin dapat memperbarui status.
- Foto referensi disimpan di private storage.

## Penting sebelum online
File ini adalah starter website, **belum menjadi website publik** dan belum tersambung ke database. Untuk mengaktifkannya, perlu konfigurasi Supabase dan hosting.

### 1. Buat project Supabase
1. Buat project di https://supabase.com.
2. Buka **SQL Editor**, tempel seluruh isi `supabase-schema.sql`, lalu jalankan.
3. Buka **Storage**, buat bucket bernama `order-references` dan atur sebagai **Private**.
4. Buka **Project Settings → API**. Salin Project URL dan `anon`/publishable key.
5. Di `index.html`, ganti:
   - `GANTI_DENGAN_SUPABASE_URL`
   - `GANTI_DENGAN_SUPABASE_ANON_KEY`
   Jangan gunakan `service_role` key pada frontend.

### 2. Aktifkan OTP nomor telepon
1. Di Supabase, buka **Authentication → Providers → Phone** dan aktifkan Phone.
2. Atur penyedia SMS yang didukung Supabase (misalnya Twilio) dan kredensialnya.
3. Pastikan format nomor telepon internasional, misalnya `+62812...`.
4. Uji pengiriman dan verifikasi OTP. Pengiriman SMS dapat dikenakan biaya penyedia.

Catatan: alur tanpa password ini tetap melakukan verifikasi OTP. Itu diperlukan agar orang lain tidak dapat mengambil ukuran dan riwayat pelanggan hanya dengan mengetahui nomor teleponnya. Ini bukan pembuatan akun/password manual, tetapi Supabase tetap membuat identitas autentikasi internal.

### 3. Buat akun admin
1. Buat akun admin melalui Supabase Authentication (email/password).
2. Salin UUID pengguna admin dari Authentication → Users.
3. Jalankan query di SQL Editor, ganti UUID:
   `update public.profiles set role = 'admin' where id = 'UUID_ADMIN_DI_SINI';`
4. Login dari tombol ADMIN di website.

### 4. Hosting
Upload `index.html` ke layanan hosting statis seperti Netlify atau Vercel. Setelah terbit, gunakan domain/link yang disediakan hosting. Untuk keamanan, jangan mengunggah file berisi secret key.

## Catatan pengembangan lanjutan
- Form ukuran saat ini memuat enam ukuran dasar (lingkar dada, pinggang, pinggul, panjang baju, panjang lengan, lebar bahu). Sesuaikan dengan standar pengukuran dan jenis pakaian yang benar-benar digunakan 1746.
- Status antrean dan kapasitas pengerjaan perlu disepakati dengan admin.
- Belum ada notifikasi WhatsApp otomatis, pembayaran, kalkulasi harga, maupun cetak nota.
- Foto referensi sudah diunggah ke bucket privat, tetapi tampilan admin untuk membuka foto dan tautan unduhan perlu ditambahkan sebelum operasional penuh.
- Admin perlu menguji semua alur dengan pesanan percobaan sebelum link dibagikan ke pelanggan.
- Supabase OTP SMS membutuhkan konfigurasi provider. Jangan mengandalkan nomor telepon saja untuk mengakses data pelanggan.
