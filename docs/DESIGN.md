# Arah desain Dekap

Alasan di balik tampilan Dekap. Nilai pastinya (warna, ukuran, jarak) hanya ada di `apps/mobile/lib/design_system`.

**Untuk siapa:** ibu dan orang tua di Indonesia, dari program hamil sampai merawat bayi, termasuk bayi prematur. Sering dipakai sambil lelah, cemas, atau dengan satu tangan.

**Rasa:** ramah, ringan, terus terang.

**Gaya:** soft pastel card UI. Latar krem polos, kartu pastel penuh, ilustrasi datar, dan satu warna aksi.

**Dial:** ENERGY 2, RHYTHM 2, MOTION 1.

| Keputusan | Alasan |
|---|---|
| Lima warna pastel: koral, ungu, biru, kuning, hijau | Setiap jenis catatan punya satu warna tetap, sama di Beranda, Catat, dan halamannya. Selalu disertai gambar dan teks. |
| Koral terang untuk tombol, dengan teks gelap | Teks putih di atas koral terang sulit dibaca. |
| Koral tua untuk teks, tautan, dan tab aktif | Koral terang terlalu pudar sebagai teks. |
| Merah tua hanya untuk bahaya dan hapus | Supaya peringatan medis tidak tertukar dengan tombol biasa. |
| Latar krem polos | Menyatu dengan koral dan pastel yang hangat, dan tidak ikut ramai karena warna kartu yang menjadi penanda. |
| Bayangan kartu tipis dan lebar | Kartu putih tetap terlihat terpisah dari latar krem tanpa garis tepi. |
| Kartu putih untuk angka dan formulir, kartu pastel untuk pilihan dan pembuka halaman | Bagian yang dibaca teliti tetap tenang. |
| Ilustrasi vektor buatan sendiri (`dekap_art.dart`) | Selalu menggambarkan isi kartunya, dan tidak bergantung pada lisensi pihak lain. |
| Kuning untuk masa subur, koral untuk haid | Sama di kalender, strip tanggal, dan banner. |
| Kalender hamil: hijau, biru, ungu untuk trimester 1, 2, 3 | Pergantian trimester langsung terlihat. Keterangannya selalu ada di bawah kalender. |
| Koral untuk perkiraan lahir dan hari lahir | Tanggal terpenting di kalender memakai warna aksi. |
| Font bawaan HP | Akrab, mudah dibaca, dan mengikuti ukuran huruf pilihan pengguna. |
| Lambang induk mendekap anak | Arti nama Dekap. Dipakai di ikon aplikasi, layar pembuka, dan sapaan. |
| Angka utama di banner 64 | Minggu, hari, atau usia adalah info yang paling dicari di Beranda. |
| Satu lingkaran pucat di belakang gambar banner | Gambar menonjol tanpa menambah warna baru, dan teks tidak menimpa dua warna. |
| Strip tanggal di bawah banner, dalam satu kartu dengan nama bulan | Tanggal yang dipilih mengubah isi banner, jadi keduanya harus terlihat bersamaan. |
| Hanya tanggal terpilih yang berlingkaran | Lingkaran di semua tanggal membuat pilihan sulit dikenali. |
| Sudut kartu 20, tombol 28 | Kartu lebih tegas, sehingga tombol langsung dikenali sebagai tombol. |
| Info di Beranda dalam satu kartu putih, yang pertama berjudul lebih besar | Warna penuh hanya untuk banner, catat cepat, dan pertanyaan yang perlu dijawab. |
| Cincin fokus gelap (terang di mode gelap) | Terlihat di atas halaman, kartu, dan di sekeliling tombol. |

## Pemulihan dan Kenangan

- Kartu polos tanpa ilustrasi di Beranda. Tidak ada wajah tersenyum, bayi, atau perayaan.
- Tidak mengajak hamil lagi. Pengguna sendiri yang memilih ganti fase.
- Kenangan hanya tampil sebagai menu di Privasi, tidak di Riwayat.

## Aturan isi

- Pakai "kamu", kalimat pendek, dan huruf biasa. Tidak ada label yang semuanya huruf besar.
- Anjuran kesehatan mencantumkan sumber. Tanpa sumber, jangan ditampilkan.
- Jangan menampilkan tab, tombol, atau sakelar yang belum berfungsi.
- Peringatan medis menyebut tindakan yang harus dilakukan.
