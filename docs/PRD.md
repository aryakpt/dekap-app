# PRD MVP Dekap

Dec 18, 2026 · @Arya Krisna Putra

## 0. Informasi dokumen & nama produk

Nama kerja produk adalah **Dekap**, dengan tagline “Mendampingi setiap langkah, sesuai waktunya.” Nama ini merujuk pada dekapan kulit-ke-kulit (Kangaroo Mother Care) yang identik dengan perawatan bayi prematur, sekaligus terasa hangat untuk semua fase dari promil hingga tumbuh kembang.

| Atribut | Isi |
| --- | --- |
| Dokumen | Product Requirements Document (PRD) versi MVP |
| Versi | 0.1 (Draft) |
| Platform | Android & iOS |
| Target rilis MVP | 2–3 bulan sejak kickoff |
| Pembaca utama | Product, Engineering, Design, QA, Medical Advisor, Legal |
| Status | Draft untuk review |

**Alternatif nama** (perlu cek ketersediaan merek di PDKI dan nama di App Store/Play Store):

| Nama | Makna | Kelebihan | Catatan |
| --- | --- | --- | --- |
| **Dekap** (rekomendasi) | Pelukan, kedekatan ibu-bayi | Pendek, bahasa Indonesia, kuat untuk diferensiasi prematur (KMC) | Cek merek dagang |
| Lekat | Ikatan erat ibu-anak | Netral untuk semua fase | Kurang spesifik |
| Sesuai Waktunya | Setiap anak tumbuh di waktunya sendiri | Pesan emosional kuat untuk orang tua bayi prematur | Terlalu panjang untuk ikon |
| Tumbuhku | Pertumbuhan anak | Mudah diingat | Kurang mencakup fase promil |

**Changelog**

| Versi | Tanggal | Perubahan |
| --- | --- | --- |
| 0.1 | 18 Des 2026 | Draft awal PRD MVP |

## 1. Ringkasan eksekutif & latar belakang

**Dekap adalah aplikasi pendamping ibu dan anak di Android & iOS yang mencatat satu perjalanan utuh: program hamil, kehamilan, menyusui, hingga tumbuh kembang anak, dengan mode khusus untuk bayi prematur dan BBLR.** MVP dirilis dalam 2–3 bulan dengan target 1.000 pengguna aktif dan retensi pencatatan harian minimal 30% di bulan pertama.

### Problem statement

Orang tua bayi prematur mengalami kecemasan saat memantau tumbuh kembang anak di aplikasi parenting umum, karena aplikasi tersebut memakai usia kronologis dan standar bayi cukup bulan. Akibatnya, berat badan dan milestone anak tampak “tertinggal”, padahal sesuai jika dihitung dengan usia koreksi.

Masalah kedua: perjalanan ibu terpecah di banyak aplikasi (kalender haid, aplikasi kehamilan, aplikasi menyusui, aplikasi tumbuh kembang). Data riwayat tidak tersambung, sehingga sulit dibawa ke dokter dalam satu laporan.

### Data pendukung

- Kemenkes RI mengutip estimasi WHO dan UNICEF bahwa prevalensi kelahiran prematur di Indonesia sekitar 10% ([Kemenkes, 15 Des 2023](https://www.kemkes.go.id/id/upaya-pencegahan-bayi-lahir-prematur)).
- Prevalensi BBLR di Indonesia 6,0% menurut SSGI 2022, dan BBLR serta prematuritas disebut sebagai salah satu faktor stunting pada bayi 0–11 bulan (sumber yang sama).
- Rekomendasi Kemenkes untuk bayi prematur/BBLR menekankan menjaga kehangatan, kecukupan gizi, dan pemantauan pertumbuhan-perkembangan rutin, tiga hal yang langsung dilayani oleh log KMC, target volume susu, dan grafik usia koreksi.
- &#91;PERLU DATA\] Riset pengguna kualitatif (minimal 8–10 wawancara orang tua alumni NICU/perina) untuk memvalidasi tingkat kecemasan dan aplikasi yang dipakai saat ini.

### Why now

- Belum ada aplikasi berbahasa Indonesia yang menggabungkan seluruh fase dan menyediakan kurva Fenton + usia koreksi secara bawaan \[ASUMSI — perlu analisis kompetitor formal\].
- Program pencegahan stunting nasional meningkatkan kesadaran orang tua terhadap pemantauan pertumbuhan.

### Value proposition

1. **Satu akun, satu riwayat:** data berpindah otomatis dari promil → hamil → menyusui & tumbuh kembang.
2. **Adil untuk bayi prematur:** grafik dan milestone dihitung dengan usia koreksi, sehingga orang tua melihat kemajuan yang sebenarnya.
3. **Siap dibawa ke dokter:** ekspor PDF berisi grafik dan catatan harian.

## 2. Tujuan & indikator keberhasilan

**MVP dinilai berhasil bila dalam 90 hari setelah rilis publik tercapai 1.000 pengguna aktif dan retensi pencatatan harian D30 minimal 30%.** Semua metrik diukur lewat event analytics yang dianonimkan (lihat bagian 7).

### Tujuan

| Jenis | Tujuan |
| --- | --- |
| Bisnis | Rilis MVP di Play Store & App Store dalam 2–3 bulan; membangun basis pengguna awal untuk validasi product-market fit |
| Pengguna | Ibu dapat mencatat kebutuhan harian dalam <30 detik per entri dan membawa laporan ringkas ke dokter |
| Diferensiasi | Orang tua bayi prematur merasa grafik dan milestone anaknya “masuk akal” (dihitung dengan usia koreksi) |

### North Star Metric

**Jumlah pengguna yang mencatat minimal 1 log pada ≥4 hari dalam seminggu (Weekly Habit Users).** Metrik ini mencerminkan nilai inti: aplikasi dipakai sebagai alat pencatatan rutin, bukan sekadar dibaca.

### Tabel metrik

| Metrik | Definisi | Baseline | Target | Jangka waktu | Cara ukur |
| --- | --- | --- | --- | --- | --- |
| Pengguna aktif | Akun terverifikasi yang membuat ≥1 log dalam 30 hari terakhir (MAU pencatat) | 0 (produk baru) | 1.000 | 90 hari setelah rilis publik \[ASUMSI\] | Event `log_created` unik per user |
| Retensi pencatatan D30 | % pengguna kohort minggu-1 yang masih membuat ≥1 log pada hari ke-28–30 | 0 | ≥30% | Bulan pertama setiap kohort | Analisis kohort |
| Retensi D7 | % pengguna yang mencatat di hari ke-7 | 0 | ≥45% \[ASUMSI\] | Minggu pertama | Analisis kohort |
| Aktivasi | % pendaftar yang membuat log pertama dalam 24 jam | 0 | ≥60% \[ASUMSI\] | Per kohort | Funnel onboarding |
| Adopsi mode prematur | % akun anak dengan status prematur yang mengaktifkan usia koreksi | 0 | ≥80% | 90 hari | Event `preterm_mode_enabled` |
| Penggunaan ekspor PDF | % pengguna aktif yang mengekspor ≥1 PDF | 0 | ≥15% \[ASUMSI\] | 90 hari | Event `pdf_exported` |
| Transisi fase mulus | % transisi fase tanpa kehilangan data atau tiket keluhan | — | 100% data utuh; <1% tiket | Berkelanjutan | Audit data + tiket support |
| Kualitas | Crash-free sessions | — | ≥99,5% | Berkelanjutan | Firebase Crashlytics |
| Kepuasan | Rating toko aplikasi | — | ≥4,5 | 90 hari | Play Console & App Store Connect |

### Non-goals (MVP)

- Monetisasi (langganan, iklan, marketplace) belum menjadi target.
- Tidak mengejar jumlah unduhan besar; fokus pada kualitas kebiasaan mencatat.
- Tidak memberikan diagnosis atau rekomendasi medis personal.

## 3. Target pengguna & user stories

**Pengguna utama adalah perempuan menikah usia 22–38 tahun di Indonesia yang sedang promil, hamil, menyusui, atau mengasuh anak 0–3 tahun; segmen prioritas diferensiasi adalah orang tua bayi prematur/BBLR.** Pasangan (ayah) dapat menjadi pengguna sekunder lewat akses bersama (Should-have).

### Persona

| Persona | Profil | Tujuan | Pain point |
| --- | --- | --- | --- |
| **Rina, 28 — Promil** | Karyawan swasta, menikah 1 tahun, Android kelas menengah | Tahu masa subur, disiplin minum asam folat | Siklus tidak teratur, lupa minum vitamin, catatan tercecer di notes HP |
| **Dewi, 31 — Ibu hamil** | Hamil anak pertama, kontrol rutin ke SpOG | Memantau janin mingguan, tidak lupa jadwal kontrol | Bingung menghitung gerakan janin dan durasi kontraksi saat panik |
| **Sari, 26 — Ibu menyusui** | Ibu bekerja, memompa ASI di kantor | Mengelola stok ASIP dan jadwal menyusui | ASIP terbuang karena kedaluwarsa, lupa sisi payudara terakhir |
| **Maya, 33 — Ibu bayi prematur** | Bayi lahir 30 minggu, 1.350 g, pulang dari NICU | Melihat kemajuan bayi secara akurat, menjalankan KMC & target susu dari dokter | Aplikasi lain menandai bayinya “di bawah kurva”, memicu cemas dan rasa bersalah |

### Jobs-to-be-Done

- Saat saya merencanakan kehamilan, saya ingin tahu kapan masa subur agar peluang hamil lebih besar.
- Saat saya hamil, saya ingin tahu kondisi janin dan jadwal saya agar merasa tenang dan siap.
- Saat saya menyusui, saya ingin mencatat dengan satu tangan agar tidak kehilangan jejak kebutuhan bayi.
- Saat bayi saya lahir prematur, saya ingin menilai pertumbuhannya dengan ukuran yang tepat agar tidak cemas tanpa alasan dan tahu kapan harus ke dokter.

### User stories — Fase 1: Program Hamil

| ID | User story | Prioritas |
| --- | --- | --- |
| US-P1 | Sebagai ibu promil, saya ingin mencatat tanggal mulai dan selesai haid, agar aplikasi dapat memprediksi siklus berikutnya. | Must |
| US-P2 | Sebagai ibu promil, saya ingin melihat prediksi masa subur dan ovulasi di kalender, agar dapat merencanakan hubungan suami-istri. | Must |
| US-P3 | Sebagai ibu promil, saya ingin pengingat harian minum asam folat, agar tidak terlewat. | Must |
| US-P4 | Sebagai ibu promil, saya ingin mencatat gejala, suhu basal, hasil test pack, dan checklist persiapan (cek lab, vaksin), agar persiapan terdokumentasi. | Must |
| US-P5 | Sebagai ibu promil, saya ingin menandai “test pack positif” dan langsung masuk ke mode hamil dengan HPL terhitung dari HPHT, agar tidak mengisi ulang data. | Must |

### User stories — Fase 2: Ibu Hamil

| ID | User story | Prioritas |
| --- | --- | --- |
| US-H1 | Sebagai ibu hamil, saya ingin menghitung HPL dari HPHT atau dari hasil USG, agar tahu usia kehamilan yang akurat. | Must |
| US-H2 | Sebagai ibu hamil, saya ingin membaca info perkembangan janin per minggu, agar memahami fase kehamilan. | Must |
| US-H3 | Sebagai ibu hamil trimester 3, saya ingin menghitung gerakan janin dengan satu ketukan, agar tahu kapan harus menghubungi tenaga kesehatan. | Must |
| US-H4 | Sebagai ibu hamil, saya ingin mengukur durasi dan jarak kontraksi, agar tahu kapan harus ke rumah sakit. | Must |
| US-H5 | Sebagai ibu hamil, saya ingin pengingat jadwal kontrol dan vitamin, agar tidak terlewat. | Must |
| US-H6 | Sebagai ibu hamil, saya ingin mencatat kelahiran (tanggal, usia kehamilan saat lahir, berat, panjang, lingkar kepala), agar profil bayi otomatis terbentuk. | Must |

### User stories — Fase 3: Ibu Menyusui

| ID | User story | Prioritas |
| --- | --- | --- |
| US-M1 | Sebagai ibu menyusui, saya ingin timer menyusui kiri/kanan yang mengingat sisi terakhir, agar menyusui seimbang. | Must |
| US-M2 | Sebagai ibu pumping, saya ingin mencatat volume per sesi dan menyimpannya sebagai stok ASIP berlabel tanggal & lokasi simpan, agar stok terkelola. | Must |
| US-M3 | Sebagai ibu pumping, saya ingin notifikasi sebelum ASIP kedaluwarsa dan sistem FIFO, agar tidak ada ASIP terbuang. | Must |
| US-M4 | Sebagai orang tua, saya ingin mencatat popok basah/kotor, agar dapat memantau kecukupan asupan bayi. | Must |

### User stories — Fase 4: Tumbuh Kembang (cukup bulan & prematur)

| ID | User story | Prioritas |
| --- | --- | --- |
| US-T1 | Sebagai orang tua, saya ingin mencatat berat, panjang, dan lingkar kepala, lalu melihatnya pada kurva WHO, agar tahu pertumbuhan anak. | Must |
| US-T2 | Sebagai orang tua, saya ingin checklist milestone sesuai usia, agar dapat memantau perkembangan. | Must |
| US-T3 | Sebagai orang tua, saya ingin jadwal imunisasi sesuai rekomendasi IDAI dengan pengingat, agar tidak terlambat. | Must |
| US-T4 | Sebagai orang tua bayi prematur, saya ingin aplikasi menghitung usia koreksi otomatis dari usia kehamilan saat lahir, agar milestone sesuai. | Must |
| US-T5 | Sebagai orang tua bayi prematur, saya ingin grafik Fenton sampai usia koreksi 50 minggu PMA, lalu berlanjut ke WHO dengan usia koreksi, agar grafik tidak “terputus”. | Must |
| US-T6 | Sebagai orang tua bayi prematur, saya ingin mencatat durasi KMC harian, agar dapat melapor ke dokter dan mencapai target jam KMC. | Must |
| US-T7 | Sebagai orang tua bayi prematur, saya ingin memasukkan target volume susu harian (ml) dari dokter dan melihat progres per hari, agar tahu apakah target tercapai. | Must |
| US-T8 | Sebagai orang tua bayi prematur, saya ingin melihat usia kronologis dan usia koreksi berdampingan, agar tidak bingung saat ditanya dokter. | Must |
| US-T9 | Sebagai orang tua bayi prematur, saya ingin jadwal imunisasi tetap mengikuti usia kronologis, sesuai praktik umum, dengan catatan untuk konsultasi dokter. | Must |

## 4. Persyaratan fungsional & prioritas MoSCoW

**MVP memuat 27 kebutuhan Must-have yang mencakup 4 fase, mode prematur, transisi fase, dan ekspor PDF; semua parameter klinis (ambang kick counter, masa simpan ASIP, batas transisi Fenton) dibuat konfigurabel di server dan wajib divalidasi Medical Advisor sebelum rilis \[VALIDASI MEDIS\].**

### 4.1 Ringkasan MoSCoW

| Kategori | Fitur |
| --- | --- |
| **Must-have** | Akun & sinkronisasi; profil ibu & multi-anak; kalender haid & prediksi masa subur; pengingat asam folat; log promil; kalkulator HPL; info janin mingguan; kick counter; timer kontraksi; pengingat kontrol/vitamin; timer menyusui L/R; log pumping & inventaris ASIP + pengingat kedaluwarsa; log popok; kurva WHO; milestone; jadwal imunisasi IDAI; kalkulator usia koreksi; grafik Fenton → WHO; milestone usia koreksi; log KMC; target volume susu; transisi fase otomatis; ekspor PDF; disclaimer medis; consent & hapus akun; mode offline + sync |
| **Should-have** | Akses bersama pasangan (read/write); log MPASI dasar & susu formula; log tidur bayi; widget/quick-log di layar utama; pengingat jadwal pumping; mode gelap untuk sesi malam; dukungan kembar penuh di timer menyusui |
| **Could-have** | Artikel edukasi kurasi per fase; foto bulanan bayi (“bump/baby diary”); integrasi Apple Health/Health Connect; jurnal mood ibu & skrining EPDS sederhana; bahasa Inggris |
| **Won’t-have (MVP)** | Telekonsultasi dokter real-time; forum komunitas publik; marketplace produk ibu & anak; AI chatbot medis; integrasi rekam medis RS; wearable/smart pump |

### 4.2 Detail kebutuhan Must-have

| ID | Fitur | Deskripsi & aturan bisnis |
| --- | --- | --- |
| F-01 | Akun & sinkronisasi | Daftar via email/nomor HP (OTP), Google, Apple Sign-In. Data tersinkron antar perangkat; mode offline dengan antrean sync. |
| F-02 | Profil & fase | Satu akun ibu memiliki satu fase aktif + riwayat fase; dapat memiliki >1 profil anak (termasuk kembar). |
| F-03 | Kalender haid | Input tanggal haid; prediksi siklus berikutnya dari rata-rata 3–6 siklus terakhir (default 28 hari bila data <2 siklus). |
| F-04 | Prediksi masa subur | Ovulasi = hari ke-(panjang siklus − 14); jendela subur = ovulasi −5 hari s.d. hari ovulasi (6 hari). Label “perkiraan” dan disclaimer bukan alat kontrasepsi. |
| F-05 | Pengingat asam folat | Pengingat harian jam pilihan; tombol “Sudah minum” mencatat kepatuhan; streak mingguan. |
| F-06 | Log promil | Gejala, suhu basal, hasil test pack/ovulasi, checklist persiapan (konsultasi, cek lab, vaksin), catatan bebas. |
| F-07 | Kalkulator HPL | HPHT + 280 hari (Naegele) atau dari USG (tanggal USG + usia kehamilan). Usia kehamilan ditampilkan minggu+hari. HPL dapat dikoreksi manual. |
| F-08 | Info janin mingguan | Konten minggu 4–42: ukuran (perbandingan buah), perkembangan, tips ibu. Konten statis dari CMS, ditinjau Medical Advisor. |
| F-09 | Kick counter | Aktif mulai minggu 28. Satu ketukan = 1 gerakan; sesi berhenti di target (default 10 gerakan) atau batas waktu (default 2 jam). Jika target tidak tercapai: banner “segera hubungi tenaga kesehatan” \[VALIDASI MEDIS\]. |
| F-10 | Timer kontraksi | Start/stop per kontraksi; hitung durasi, interval, rata-rata 1 jam. Saat pola memenuhi ambang (default 5-1-1) tampilkan saran ke faskes. |
| F-11 | Pengingat kontrol & vitamin | Jadwal kontrol (default mengikuti minimal 6 kali ANC sesuai Kemenkes) + pengingat vitamin/TTD. |
| F-12 | Timer menyusui | Timer kiri/kanan, jeda, ganti sisi; simpan durasi per sisi; tampilkan sisi terakhir dan waktu sejak menyusui terakhir. Bisa input manual. |
| F-13 | Log pumping & ASIP | Catat waktu, durasi, volume kiri/kanan (ml). Setiap sesi dapat disimpan sebagai kantong ASIP: volume, tanggal perah, lokasi (suhu ruang, kulkas, freezer). |
| F-14 | Inventaris & kedaluwarsa ASIP | Total stok per lokasi; urutan FIFO; kedaluwarsa dihitung dari lokasi (default: suhu ruang 4 jam, kulkas 4 hari, freezer 6 bulan) \[VALIDASI MEDIS\]; notifikasi H-1 / 1 jam sebelum kedaluwarsa; aksi “pakai”, “pindah lokasi”, “buang”. |
| F-15 | Log popok | Basah / kotor / campur, warna & konsistensi opsional; ringkasan per 24 jam. |
| F-16 | Kurva pertumbuhan WHO | BB/U, PB/U, LK/U, BB/PB untuk 0–60 bulan; tampilkan z-score dan garis −3 s.d. +3 SD; warna netral dengan penjelasan, bukan label “gagal”. |
| F-17 | Milestone | Checklist per rentang usia dari sumber KPSP/KIA atau CDC yang dipilih Medical Advisor; status “sudah / belum / tidak yakin”. |
| F-18 | Imunisasi IDAI | Jadwal default sesuai rekomendasi IDAI terbaru; pengingat H-3 dan H; tandai “sudah” + tanggal + faskes. Bayi prematur: jadwal mengikuti usia kronologis. |
| F-19 | Kalkulator usia koreksi | Usia koreksi = usia kronologis − (40 minggu − usia kehamilan saat lahir). Aktif otomatis bila usia kehamilan lahir <37 minggu; dipakai sampai usia kronologis 24 bulan (dapat diatur). |
| F-20 | Grafik Fenton → WHO | Lihat bagian 5.3 untuk logika transisi. |
| F-21 | Milestone usia koreksi | Untuk bayi prematur, milestone dievaluasi dengan usia koreksi; label kedua usia di layar. |
| F-22 | Log KMC | Timer start/stop atau input manual durasi; total jam per hari vs target harian (diisi orang tua sesuai instruksi dokter). |
| F-23 | Target volume susu | Input target ml/hari (atau ml/kg/hari × BB terakhir); setiap log menyusu botol/ASIP/formula mengurangi sisa target; progress bar harian. |
| F-24 | Transisi fase | Lihat bagian 5.2; data lama tetap tersedia sebagai “Riwayat”. |
| F-25 | Ekspor PDF | Pilih profil, rentang tanggal, dan modul (grafik, log harian, KMC, imunisasi). PDF berisi identitas, usia kronologis & koreksi, grafik, tabel ringkasan, disclaimer. Bagikan via share sheet. |
| F-26 | Disclaimer & consent | Disclaimer saat onboarding (wajib dicentang), di setiap layar hasil klinis, dan di PDF. Consent terpisah untuk data kesehatan & analytics. |
| F-27 | Hapus akun & data | Hapus akun dari dalam aplikasi; data dihapus permanen dari server ≤30 hari; ekspor data sebelum hapus. |

### 4.3 Acceptance criteria (Given/When/Then) fitur kunci

**F-04 Prediksi masa subur**

- Given pengguna memiliki ≥2 siklus tercatat dengan rata-rata 30 hari, When membuka kalender, Then ovulasi ditandai di hari ke-16 siklus berjalan dan jendela subur di hari ke-11 s.d. 16.
- Given hanya 1 siklus tercatat, When membuka kalender, Then prediksi memakai siklus 28 hari dan menampilkan label “akurasi meningkat setelah 3 siklus”.

**F-07 Kalkulator HPL**

- Given HPHT 1 Maret 2026, When pengguna menyimpan, Then HPL tampil 6 Desember 2026 dan usia kehamilan dihitung dari HPHT.
- Given pengguna memasukkan data USG, When disimpan, Then HPL berbasis USG menggantikan HPL HPHT dan riwayat perubahan tersimpan.

**F-09 Kick counter**

- Given usia kehamilan ≥28 minggu, When pengguna mengetuk tombol 10 kali dalam 45 menit, Then sesi selesai otomatis dengan ringkasan “10 gerakan dalam 45 menit”.
- Given sesi berjalan 2 jam dan baru 6 gerakan, When batas waktu tercapai, Then aplikasi menampilkan anjuran menghubungi tenaga kesehatan beserta tombol panggil kontak darurat yang tersimpan.

**F-14 Kedaluwarsa ASIP**

- Given kantong ASIP 100 ml disimpan di kulkas pada 1 Juni 08.00, When waktu mencapai 4 Juni 08.00, Then notifikasi “ASIP 100 ml kedaluwarsa besok” terkirim.
- Given ada 3 kantong di kulkas, When pengguna memilih “pakai ASIP”, Then kantong tertua (FIFO) disarankan pertama.

**F-19 Usia koreksi**

- Given bayi lahir pada usia kehamilan 30 minggu dan usia kronologis 16 minggu, When profil dibuka, Then usia koreksi tampil 6 minggu dan kedua usia tampil berdampingan.
- Given bayi lahir 38 minggu, When profil dibuat, Then mode prematur tidak aktif dan usia koreksi tidak ditampilkan.
- Given usia kronologis mencapai 24 bulan, When profil dibuka, Then aplikasi memberi tahu bahwa pemantauan beralih ke usia kronologis dan meminta konfirmasi.

**F-20 Grafik Fenton → WHO**

- Given bayi lahir 28 minggu, When data BB dicatat pada PMA 34 minggu, Then titik muncul di grafik Fenton pada sumbu PMA 34.
- Given bayi mencapai PMA 50 minggu, When membuka grafik, Then grafik berlanjut ke WHO dengan sumbu usia koreksi, dan riwayat Fenton tetap dapat dilihat lewat tab “Fenton”.

**F-22 Log KMC & F-23 Target susu**

- Given target KMC 8 jam/hari, When pengguna mencatat 3 sesi total 5 jam 30 menit, Then progress tampil 69% dengan sisa 2 jam 30 menit.
- Given target susu 240 ml/hari dan sudah tercatat 180 ml, When jam 21.00 tercapai, Then pengingat “sisa 60 ml dari target hari ini” terkirim (jika diaktifkan).

**F-24 Transisi fase**

- Given pengguna di fase promil dengan 6 siklus tercatat, When menandai “hamil” dan mengisi HPHT, Then fase berubah ke hamil, data siklus tersimpan di Riwayat, dan pengingat asam folat tetap berjalan.

**F-25 Ekspor PDF**

- Given profil bayi prematur dengan 30 hari data, When pengguna mengekspor modul grafik + KMC, Then PDF ≤ 5 MB terbentuk dalam ≤10 detik, memuat usia kronologis & koreksi, grafik Fenton/WHO, dan disclaimer di setiap halaman.

**F-27 Hapus akun**

- Given pengguna memilih hapus akun dan mengonfirmasi, When proses selesai, Then pengguna keluar dari semua perangkat dan data dihapus dari server dalam ≤30 hari, disertai email konfirmasi.

## 5. Alur pengguna (user flow)

**Seluruh perjalanan berjalan di satu akun: setiap transisi fase dipicu oleh satu peristiwa (test pack positif, kelahiran, kehilangan kehamilan) dan selalu menyimpan data fase sebelumnya sebagai Riwayat yang tetap dapat dibuka dan diekspor.**

### 5.1 Onboarding

1. Splash → pilih bahasa (ID default) → daftar/masuk (OTP, Google, Apple).
2. Layar disclaimer medis + consent data kesehatan (wajib) dan consent analytics (opsional, terpisah).
3. Pertanyaan “Saat ini Ibu sedang…”: Program hamil / Hamil / Sudah melahirkan.
4. Isi data minimum per fase: promil → tanggal haid terakhir & rata-rata siklus; hamil → HPHT atau data USG; sudah melahirkan → data bayi (tanggal lahir, usia kehamilan saat lahir, BB, PB, LK, jumlah bayi).
5. Jika usia kehamilan saat lahir <37 minggu → layar penjelasan mode prematur (usia koreksi, Fenton) dengan nada menenangkan → mode prematur aktif.
6. Atur pengingat awal (asam folat / vitamin / imunisasi) → Beranda fase.

### 5.2 Alur perpindahan fase

**Satu akun berjalan dari promil sampai tumbuh kembang tanpa kehilangan riwayat**

```mermaid
flowchart LR
    P[Program hamil] -->|test pack +| H[Hamil]
    H -->|melahirkan| L[Bayi lahir]
    H -->|kehamilan berakhir| R[Pemulihan]
    R -->|promil lagi| P
    L --> M[Menyusui]
    L --> T[Tumbuh kembang]
    T -->|lahir ≥ 37 mgg| C["Cukup bulan: kurva WHO, usia kronologis"]
    T -->|< 37 mgg| PR["Prematur: Fenton s.d. PMA 50 mgg, lalu WHO (usia koreksi)"]
```

*Setiap perpindahan butuh konfirmasi pengguna; data fase lama tersimpan di Riwayat dan bisa diekspor ke PDF.*

Menyusui dan Tumbuh Kembang berjalan paralel setelah kelahiran; mode prematur aktif otomatis bila usia kehamilan saat lahir di bawah 37 minggu.

| Dari | Pemicu | Ke | Data yang dipindahkan | Data yang diarsipkan |
| --- | --- | --- | --- | --- |
| Promil | Tombol “Saya hamil” atau log test pack positif → konfirmasi | Hamil | HPHT terakhir menjadi dasar HPL; pengingat asam folat tetap aktif | Kalender siklus, log promil |
| Hamil | Tombol “Bayi sudah lahir” (kapan saja, termasuk sebelum HPL) | Menyusui & Tumbuh Kembang (berjalan paralel) | Tanggal lahir, usia kehamilan saat lahir (dihitung dari HPL, dapat dikoreksi), BB/PB/LK lahir, jumlah bayi | Log kehamilan, kick counter, kontraksi |
| Hamil | Tombol “Kehamilan berakhir” | Pemulihan (lihat bagian 6) | — | Seluruh data kehamilan, disembunyikan dari beranda |
| Menyusui | Tombol “Selesai menyusui” | Tumbuh Kembang saja | — | Log menyusui, stok ASIP |
| Fase mana pun | “Mulai promil lagi” | Promil | Riwayat siklus sebelumnya | Fase aktif sebelumnya |

**Aturan transisi:**

1. Transisi selalu memerlukan konfirmasi eksplisit pengguna; aplikasi hanya menyarankan (mis. “HPL sudah lewat 7 hari, apakah bayi sudah lahir?”).
2. Data tidak pernah dihapus saat transisi; semua fase lama dapat dibuka di menu Riwayat dan diekspor ke PDF.
3. Transisi dapat dibatalkan dalam 7 hari (undo) jika pengguna salah tekan.
4. Fase Menyusui dan Tumbuh Kembang berjalan paralel; beranda menampilkan kartu kedua modul.
5. Pengingat dari fase lama yang tidak relevan dimatikan otomatis dan pengguna diberi ringkasan pengingat yang berubah.

### 5.3 Logika grafik Fenton → WHO (bayi prematur)

**Grafik Fenton dipakai sejak lahir sampai PMA 50 minggu; setelah itu grafik WHO dipakai dengan sumbu usia koreksi, dan titik transisi ditandai di grafik.** Batas 50 minggu adalah akhir rentang Fenton 2013; nilainya dibuat konfigurabel \[VALIDASI MEDIS\].

```latex
\text{PMA (minggu)} = \text{usia kehamilan saat lahir} + \text{usia kronologis (minggu)}
```

```latex
\text{usia koreksi} = \text{usia kronologis} - (40 - \text{usia kehamilan saat lahir})
```

| Kondisi | Grafik | Sumbu X | Milestone & usia yang ditampilkan |
| --- | --- | --- | --- |
| Usia kehamilan lahir ≥37 minggu | WHO | Usia kronologis | Usia kronologis |
| Prematur, PMA <40 minggu | Fenton | PMA (minggu) | Usia kronologis + “PMA X minggu”; milestone belum ditampilkan |
| Prematur, PMA 40–50 minggu | Fenton (aktif) + pratinjau WHO | PMA | Usia koreksi + kronologis; milestone usia koreksi mulai |
| Prematur, PMA >50 minggu s.d. usia kronologis 24 bulan | WHO | Usia koreksi | Usia koreksi + kronologis |
| Usia kronologis >24 bulan | WHO | Usia kronologis | Usia kronologis (setelah konfirmasi pengguna) |

**Aturan tambahan:**

1. Sistem menyimpan setiap pengukuran dengan tanggal; posisi titik di grafik dihitung ulang saat render, bukan disimpan, sehingga koreksi usia kehamilan lahir otomatis memperbarui semua grafik.
2. Grafik Fenton dipisah per jenis kelamin dan per indikator (BB, PB, LK); WHO memakai BB/U, PB/U, LK/U.
3. Di titik transisi tampil garis vertikal berlabel “Beralih ke WHO (usia koreksi 10 minggu)” agar tidak tampak sebagai lompatan data.
4. Data Fenton tetap dapat dilihat lewat tab “Fenton” setelah transisi dan disertakan di ekspor PDF.
5. Jika usia kehamilan saat lahir <22 minggu atau tidak diketahui, grafik Fenton tidak ditampilkan dan pengguna diarahkan mencatat sesuai arahan dokter.

### 5.4 Alur harian inti

- **Promil:** buka aplikasi → kartu “Hari ke-X siklus, Y hari menuju masa subur” → tandai asam folat → log gejala (opsional).
- **Hamil:** kartu “Minggu X hari Y” + info janin → pengingat vitamin → kick counter (trimester 3).
- **Menyusui:** tombol cepat “Menyusui / Pumping / Popok” di beranda → satu ketukan memulai timer → simpan.
- **Prematur:** kartu “Usia koreksi X minggu” → progress KMC & target susu hari ini → log cepat.

## 6. Penanganan kondisi gagal (edge cases)

**Prinsip utamanya: pada kejadian sensitif, aplikasi berhenti “merayakan” dan berhenti mengingatkan dalam hitungan detik, menghormati privasi duka, dan tidak pernah menghapus data tanpa permintaan eksplisit.**

### 6.1 Keguguran / kehilangan kehamilan / bayi meninggal

| Aspek | Perilaku sistem |
| --- | --- |
| Pintu masuk | Menu “Kehamilan berakhir” di Pengaturan fase dan di profil bayi (“Kami kehilangan bayi kami”); bahasa lembut, tanpa ikon ceria. |
| Konfirmasi | Satu layar konfirmasi berempati; tidak meminta detail medis. Field opsional: tanggal, catatan pribadi. |
| Efek langsung | Dalam ≤60 detik di semua perangkat: semua notifikasi kehamilan/bayi dihentikan (info janin, kick counter, imunisasi, milestone); konten janin & bayi disembunyikan dari beranda; email/push pemasaran terkait kehamilan dihentikan. |
| Data | Data diarsipkan ke folder “Kenangan” yang tersembunyi; pengguna dapat memilih: simpan, ekspor PDF, atau hapus permanen (konfirmasi dua langkah). |
| Fase berikutnya | Mode “Pemulihan”: pengingat istirahat/kontrol pasca-keguguran (opsional), info kapan menghubungi dokter, kontak dukungan psikologis \[VALIDASI MEDIS\]. Tidak ada saran “coba hamil lagi” otomatis; pengguna sendiri yang memilih “Mulai promil lagi”. |
| Kembar dengan satu bayi meninggal | Hanya profil bayi tersebut yang diarsipkan; profil saudara kembar tetap aktif dan konten “kembar” disesuaikan. |

### 6.2 Kelahiran prematur mendadak sebelum HPL

1. Tombol “Bayi sudah lahir” tersedia di beranda hamil sejak minggu ke-20, bukan hanya mendekati HPL.
2. Form kelahiran cepat dengan field minimum (tanggal lahir, jumlah bayi); usia kehamilan saat lahir dihitung otomatis dari HPL dan dapat dikoreksi; BB/PB/LK boleh diisi nanti.
3. Jika usia kehamilan <37 minggu, mode prematur aktif otomatis dengan layar penjelasan singkat; jika <32 minggu atau BB <1.500 g, tampil kartu “Bayi di NICU” yang menyederhanakan beranda: KMC, pumping, dan catatan harian menjadi fokus.
4. Selama bayi di NICU: pengingat imunisasi dan milestone ditunda; fitur pumping & stok ASIP menjadi kartu utama karena ibu biasanya memerah untuk dikirim ke NICU.
5. Kick counter, timer kontraksi, dan pengingat kontrol kehamilan dimatikan otomatis.
6. Tombol “Bayi sudah pulang” mengaktifkan kembali pengingat dan tampilan normal.

### 6.3 Anak kembar / multipel

- Saat hamil: pengguna menandai jumlah janin (1–4); info janin menampilkan catatan khusus kehamilan kembar.
- Saat lahir: dibuat satu profil per bayi dengan BB/PB/LK masing-masing; usia kehamilan saat lahir sama secara default tetapi dapat dibedakan.
- Setiap log (menyusui, popok, KMC, target susu, pengukuran) wajib memilih bayi; tersedia pemilih cepat (chip nama/warna) dan opsi “keduanya” untuk log popok/menyusui tandem.
- Grafik dapat dibandingkan dalam satu tampilan (Should-have) dan diekspor per bayi.

### 6.4 Edge case lain

| Kasus | Penanganan |
| --- | --- |
| Siklus haid tidak teratur (variasi >7 hari) | Prediksi ditampilkan sebagai rentang, plus anjuran konsultasi bila berlangsung ≥3 bulan. |
| Pengguna tidak tahu HPHT | Dapat mengisi HPL dari dokter atau tanggal USG; HPHT dihitung mundur. |
| HPL lewat >14 hari tanpa input lahir | Pengingat lembut sekali; tidak terus-menerus. |
| Kehamilan baru saat masih menyusui | Diizinkan: fase Hamil aktif bersamaan dengan Menyusui & Tumbuh Kembang anak sebelumnya. |
| Input pengukuran tidak masuk akal (mis. BB turun 50%) | Validasi rentang dan konfirmasi “Apakah data ini benar?”; tidak menolak, tetap boleh disimpan. |
| Z-score <−3 atau >+3 | Pesan netral dan anjuran konsultasi tenaga kesehatan, tanpa diagnosis. |
| Konflik sync dua perangkat (mis. ibu & ayah) | Log adalah entri terpisah (tidak menimpa); untuk edit pada entri yang sama: last-write-wins dengan riwayat versi. |
| Offline lama | Semua log tersimpan lokal terenkripsi dan tersinkron saat online; indikator “belum tersinkron”. |
| Ganti HP / reinstall | Data dipulihkan setelah login; notifikasi terjadwal dibuat ulang di perangkat baru. |
| Zona waktu / perjalanan | Timestamp disimpan UTC; tampilan mengikuti zona perangkat; pengingat mengikuti jam lokal. |
| Bayi adopsi / ibu pengganti | Onboarding “Sudah punya anak” tanpa wajib melalui fase hamil; usia kehamilan lahir opsional. |

## 7. Persyaratan non-fungsional

**Data kesehatan ibu dan anak diperlakukan sebagai data pribadi spesifik: terenkripsi saat transit dan saat disimpan, disimpan di region Indonesia, hanya diproses atas consent eksplisit, dan tidak pernah dijual atau dipakai untuk iklan.** Semua poin kepatuhan di bawah perlu ditinjau konsultan hukum sebelum submit ke toko aplikasi \[ASUMSI\].

### 7.1 Keamanan & privasi data kesehatan

| ID | Kebutuhan | Kriteria terukur |
| --- | --- | --- |
| NFR-S1 | Enkripsi transit | TLS 1.2+ untuk semua API; certificate pinning di aplikasi. |
| NFR-S2 | Enkripsi at rest | Database server AES-256; database lokal terenkripsi (SQLCipher / Keychain / Android Keystore). |
| NFR-S3 | Autentikasi | OTP, Google, Apple Sign-In; token akses berumur ≤1 jam + refresh token; opsi kunci aplikasi PIN/biometrik. |
| NFR-S4 | Lokasi data | Server dan backup di region Jakarta \[ASUMSI — konfirmasi penyedia cloud\]. |
| NFR-S5 | Minimasi data | Hanya data yang dibutuhkan fitur; tidak mengumpulkan lokasi presisi, kontak, atau ID iklan. |
| NFR-S6 | Consent | Consent data kesehatan terpisah dari ToS; consent analytics opsional; dapat dicabut di Pengaturan. Log consent tersimpan dengan versi kebijakan. |
| NFR-S7 | Hak subjek data | Unduh data (JSON + PDF), koreksi, hapus akun dari dalam aplikasi; penghapusan server ≤30 hari, backup ≤90 hari. |
| NFR-S8 | Analytics | Event analytics tanpa isi data kesehatan (hanya jenis event & ID pseudonim); tidak ada SDK iklan. |
| NFR-S9 | Akses internal | Role-based access, prinsip least privilege, audit log akses data produksi, tidak ada akses tim ke data pengguna tanpa tiket support + persetujuan. |
| NFR-S10 | Insiden | Rencana respons insiden; notifikasi pelanggaran data ke pengguna dan otoritas sesuai UU PDP (UU No. 27/2022). |
| NFR-S11 | Uji keamanan | Penetration test pihak ketiga sebelum rilis publik; dependency scanning di CI. |

### 7.2 Kepatuhan toko aplikasi

- **Google Play:** isi formulir Data Safety secara akurat, deklarasi aplikasi kesehatan (Health apps declaration), kebijakan privasi publik di dalam aplikasi dan di listing, target API level terbaru.
- **Apple App Store:** Privacy Nutrition Labels dan privacy manifest; patuhi pedoman aplikasi medis (akurasi data dan disclaimer) serta pedoman data kesehatan (tidak dipakai untuk iklan, tidak disimpan di iCloud tanpa izin); Sign in with Apple bila ada login sosial lain.
- **Rating usia:** konten untuk dewasa (bukan anak), tanpa konten seksual eksplisit pada fitur promil.
- **Fitur haid & masa subur:** label tegas bukan alat kontrasepsi.

### 7.3 Disclaimer medis

| Lokasi | Isi minimum |
| --- | --- |
| Onboarding (wajib dicentang) | Aplikasi adalah alat pencatatan & edukasi, bukan pengganti diagnosis, saran, atau perawatan tenaga kesehatan. Dalam keadaan darurat, hubungi 119 atau faskes terdekat. |
| Layar hasil klinis (masa subur, HPL, z-score, usia koreksi, kick counter, kontraksi) | Banner singkat “Perkiraan, bukan diagnosis” + tautan disclaimer penuh. |
| Kick counter & kontraksi | Tombol “Hubungi faskes / 119” selalu terlihat. |
| Konten janin & milestone | Sumber konten dan nama Medical Advisor yang meninjau, plus tanggal tinjauan. |
| PDF ekspor | Footer disclaimer di setiap halaman + keterangan “Dicatat oleh orang tua”. |

### 7.4 Performa & keandalan

| Kebutuhan | Target |
| --- | --- |
| Cold start | ≤2,5 detik di Android kelas menengah (RAM 4 GB) |
| Simpan log (lokal) | ≤300 ms; tetap berfungsi offline |
| Render grafik (≤500 titik) | ≤1 detik |
| Ekspor PDF 30 hari | ≤10 detik, ukuran ≤5 MB |
| Sinkronisasi | Data muncul di perangkat lain ≤30 detik saat online |
| Akurasi notifikasi | Pengingat terkirim ±1 menit dari jadwal (local notification), termasuk saat offline |
| Ketersediaan API | ≥99,5% per bulan |
| Crash-free sessions | ≥99,5% |
| Ukuran aplikasi | ≤60 MB unduhan awal |

### 7.5 Kompatibilitas, aksesibilitas & lokalisasi

- Android 8.0 (API 26)+ dan iOS 15+ \[ASUMSI\]; ponsel saja (tablet tidak dioptimalkan di MVP).
- Bahasa Indonesia sebagai bahasa utama; satuan metrik (g, cm, ml); format tanggal DD/MM/YYYY.
- Aksesibilitas: target sentuh ≥48 dp, kontras WCAG AA, dukungan ukuran font sistem dan screen reader untuk alur inti.
- Desain untuk satu tangan dan cahaya redup (sesi malam): tombol log utama di sepertiga bawah layar.

### 7.6 Observability

- Crash & error reporting (mis. Crashlytics/Sentry) tanpa data kesehatan di payload.
- Dashboard metrik produk (bagian 2) dan alert untuk kegagalan sync dan pengiriman notifikasi.

## 8. Ruang lingkup

**MVP mencakup pencatatan pribadi untuk 4 fase plus mode prematur, transisi fase, dan ekspor PDF; semua fitur sosial, transaksi, dan layanan medis langsung berada di luar scope.**

| Area | In-scope (MVP) | Rilis berikutnya (V1.1–V2) | Out-of-scope |
| --- | --- | --- | --- |
| Akun | Login OTP/Google/Apple, sync multi-perangkat, hapus akun | Akses bersama pasangan & pengasuh | Akun klinik/RS |
| Promil | Kalender haid, masa subur, asam folat, log promil | Integrasi alat tes ovulasi digital | Layanan program bayi tabung |
| Hamil | HPL, info janin mingguan, kick counter, kontraksi, pengingat kontrol/vitamin | Log BB ibu & tekanan darah, bump diary | Interpretasi hasil USG/lab |
| Menyusui | Timer L/R, pumping, stok ASIP + kedaluwarsa, popok | Log tidur, MPASI, susu formula, widget | Integrasi pompa ASI pintar |
| Tumbuh kembang | Kurva WHO, milestone, imunisasi IDAI | Perbandingan grafik kembar, foto bulanan | Skrining perkembangan berbasis AI |
| Prematur | Usia koreksi, Fenton → WHO, milestone usia koreksi, KMC, target susu | Mode NICU lanjutan (log alat, obat) | Rekomendasi volume/dosis otomatis |
| Laporan | Ekspor PDF, unduh data | Berbagi tautan aman ke dokter | Integrasi rekam medis elektronik |
| Konten | Konten statis tervalidasi Medical Advisor | Artikel edukasi kurasi | Konten buatan pengguna |
| Interaksi medis | Disclaimer + tombol 119/faskes | — | **Telekonsultasi dokter real-time** |
| Komunitas | — | Grup privat terbatas (evaluasi) | **Forum komunitas publik** |
| Komersial | — | Model freemium (evaluasi) | **Marketplace produk ibu & anak**, iklan pihak ketiga |
| Platform | Android & iOS (ponsel) | Tablet, bahasa Inggris | Web app, smartwatch |

## 9. Model bisnis & strategi monetisasi bertahap

**Semua fitur yang menyangkut keselamatan dan ketenangan orang tua tetap gratis selamanya, termasuk kurva prematur, usia koreksi, kick counter, dan pengingat imunisasi; yang berbayar adalah fitur kenyamanan dan kolaborasi.** Premium baru dinyalakan di Fase 2, setelah aplikasi terbukti dipakai rutin.

### 9.1 Prinsip pembagian fitur

1. **Jangan memungut bayaran untuk rasa aman.** Orang tua bayi prematur yang sedang cemas tidak boleh merasa harus membayar untuk tahu apakah anaknya tumbuh baik.
2. **Premium = menghemat waktu & melibatkan orang lain.** Laporan siap cetak, akses pasangan/pengasuh, beberapa anak, dan cadangan riwayat lengkap.
3. **Tidak ada iklan display**, karena aplikasi memuat data kesehatan dan dipakai saat momen emosional.
4. **Pengguna lama dihargai:** pengguna yang bergabung di Fase 1 mendapat Premium gratis 3 bulan saat Fase 2 dimulai (“Pendukung Awal”).

### 9.2 Free tier vs Premium

| Fitur | Gratis | Premium |
| --- | --- | --- |
| Kalender haid, masa subur, pengingat asam folat, log promil | ✓ | ✓ |
| Kalkulator HPL, info janin mingguan, kick counter, timer kontraksi, pengingat kontrol | ✓ | ✓ |
| Timer menyusui, log pumping, stok ASIP + pengingat kedaluwarsa, log popok | ✓ | ✓ |
| Kurva WHO, milestone, jadwal imunisasi IDAI | ✓ | ✓ |
| **Mode prematur: usia koreksi, Fenton → WHO, KMC, target susu** | ✓ | ✓ |
| Transisi fase tanpa kehilangan data | ✓ | ✓ |
| Jumlah profil anak | 1 anak (kembar dihitung 1 kelahiran) | Tak terbatas |
| Ringkasan 7 hari di layar (bisa di-screenshot) | ✓ | ✓ |
| **Ekspor PDF laporan dokter** (grafik + log, rentang bebas) | 1 kali percobaan | Tak terbatas |
| **Akses bersama pasangan / pengasuh** (sinkron real-time) | — | Hingga 4 anggota |
| Cadangan cloud & pindah HP | 90 hari terakhir | Riwayat penuh |
| Insight mingguan (tren BB, rata-rata menyusu, jam KMC) | Dasar | Lengkap + perbandingan minggu |
| Tema & ikon aplikasi | Standar | Pilihan tambahan |

Catatan: kembar dihitung satu kelahiran agar keluarga dengan bayi kembar (yang sering juga prematur) tidak dirugikan.

### 9.3 Usulan harga Premium \[ASUMSI — uji di Fase 2\]

| Paket | Harga | Catatan |
| --- | --- | --- |
| Bulanan | Rp19.000 | Pintu masuk murah |
| Tahunan | Rp149.000 (±Rp12.400/bulan) | Paket utama, hemat ±35% |
| Sekali bayar “Seumur fase bayi” (opsional) | Rp249.000 | Diuji hanya jika banyak keberatan terhadap langganan |

- Google Play mengenakan biaya layanan 15% untuk langganan sejak hari pertama, sehingga dari Rp149.000 kira-kira Rp126.650 diterima sebelum pajak.
- Uji coba gratis 7 hari untuk paket tahunan.

### 9.4 Afiliasi produk terkurasi (minim operasional)

**Afiliasi adalah sumber pendapatan Fase 1 karena tidak memerlukan stok, CS, atau pengiriman; tim cukup mengkurasi daftar dan memperbarui tautan sebulan sekali.** Program afiliasi Shopee Indonesia dapat diikuti tanpa syarat jumlah pengikut, dengan komisi sekitar 1–10% per transaksi plus komisi tambahan dari penjual tertentu.

| Fase | Contoh kategori daftar kurasi |
| --- | --- |
| Promil | Test pack & alat tes ovulasi, termometer basal, buku persiapan kehamilan |
| Hamil | Bantal hamil, stretch mark cream yang aman, tas persalinan (checklist) |
| Menyusui | Pompa ASI, kantong ASIP, cooler bag, apron menyusui, bantal menyusui |
| Bayi prematur | Kain gendong/baju KMC, popok ukuran preemie/NB kecil, termometer digital, botol & dot aliran lambat |

**Aturan etika afiliasi:**

- Ditampilkan sebagai menu “Rekomendasi Bunda” yang dibuka sendiri oleh pengguna, bukan pop-up dan bukan di layar hasil klinis.
- Label jelas “Tautan afiliasi — kami mendapat komisi kecil tanpa biaya tambahan untukmu”.
- Tidak mempromosikan susu formula bayi, botol, atau dot sebagai pengganti ASI dengan cara yang bertentangan dengan aturan pemasaran pengganti ASI; kategori sensitif ini ditinjau dulu bersama penasihat medis \[VALIDASI MEDIS\].
- Tidak ada obat, suplemen klaim medis, atau produk “pemacu” kehamilan.
- Disembunyikan otomatis saat pengguna masuk mode Pemulihan (bagian 6.1).
- Daftar disimpan sebagai konten jarak jauh (Remote Config/JSON) agar bisa diubah tanpa rilis aplikasi.

### 9.5 Tahapan monetisasi

| Aspek | Fase 1 — Validasi (bulan 1–6 + 3 bulan setelah rilis) | Fase 2 — Aktivasi subscription (mulai ±bulan 10) |
| --- | --- | --- |
| Fokus | Pengguna aktif, retensi, ulasan bintang 5 | Pendapatan berulang yang menutup biaya |
| Fitur berbayar | Tidak ada; semua fitur terbuka | Paywall untuk fitur Premium di 9.2 |
| Pendapatan | Afiliasi + tombol “Traktir kopi” sukarela (Saweria/Trakteer) di website | Langganan + afiliasi |
| Teknis | Struktur kode sudah memisahkan fitur Premium (feature flag) | Google Play Billing via RevenueCat (gratis sampai pendapatan tertentu) |
| Syarat masuk Fase 2 | — | ≥500 pengguna aktif bulanan, retensi D30 ≥25%, ≥10 permintaan spontan fitur PDF/akses pasangan |
| Target | Biaya tahunan tertutup afiliasi + donasi \[ASUMSI\] | 2–4% pengguna aktif menjadi Premium \[ASUMSI\] |

**Gambaran realistis:** dengan 1.000 pengguna aktif dan konversi 3%, ada 30 pelanggan tahunan × ±Rp126.650 bersih ≈ Rp3,8 juta/tahun. Angka ini cukup menutup biaya operasional tahun pertama (bagian 13), tetapi belum menjadi penghasilan; skalanya baru terasa di atas 10.000 pengguna aktif.

## 10. Arsitektur teknis hemat biaya & pembagian peran

**Rekomendasinya: Flutter + Firebase (paket gratis Spark) dengan pendekatan offline-first, di mana semua perhitungan klinis, grafik, PDF, dan pengingat berjalan di HP pengguna, sehingga server hanya menyimpan cadangan dan sinkronisasi.** Dengan pola ini biaya server tetap Rp0 sampai ribuan pengguna aktif.

### 10.1 Prinsip arsitektur

1. **HP adalah sumber kebenaran utama.** Aplikasi tetap 100% berfungsi tanpa internet dan tanpa login.
2. **Server “bodoh” dan murah.** Tidak ada backend kustom dan tidak ada Cloud Functions di Fase 1; cloud hanya menyimpan dokumen milik pengguna.
3. **Hitung di perangkat.** Usia koreksi, z-score WHO/Fenton, prediksi masa subur, kedaluwarsa ASIP, dan PDF dibuat lokal, sehingga tidak ada biaya komputasi.
4. **Satu codebase.** Satu engineer cukup memelihara Android dan iOS sekaligus.

### 10.2 Tech stack

| Lapisan | Pilihan | Alasan & catatan biaya |
| --- | --- | --- |
| Framework | Flutter (Dart) | Satu kode untuk Android & iOS; komunitas besar di Indonesia. Gratis. |
| Database lokal | Drift (SQLite) atau Isar | Query cepat untuk grafik dan log; enkripsi lewat SQLCipher. Gratis. |
| Sinkronisasi cloud | Cloud Firestore, region asia-southeast2 (Jakarta) | Paket Spark gratis memberi 20.000 penulisan dan 50.000 pembacaan dokumen per hari. |
| Autentikasi | Firebase Auth: Google Sign-In, Apple Sign-In, email + tautan | Gratis. OTP SMS **ditunda** karena berbayar per SMS. |
| Pengingat | Notifikasi lokal (flutter\_local\_notifications) | Tidak butuh server push; tetap jalan offline. |
| Konten janin & afiliasi | File JSON di dalam aplikasi + Firebase Remote Config | Gratis; konten bisa diperbarui tanpa rilis. |
| Grafik | fl\_chart + tabel LMS WHO & Fenton disimpan lokal | Tidak ada panggilan API. |
| PDF | Paket `pdf` + `printing` (dibuat di HP) | Tidak ada biaya server; dibagikan via share sheet. |
| Crash & analytics | Firebase Crashlytics + Google Analytics for Firebase (event tanpa data kesehatan) | Gratis. |
| Langganan (Fase 2) | RevenueCat + Google Play Billing | Gratis di tahap awal; memudahkan iOS nanti. |
| Website & kebijakan privasi | Firebase Hosting atau GitHub Pages + domain sendiri | Hosting gratis; hanya bayar domain. |
| CI/CD | GitHub Actions + Fastlane (opsional) | Kuota gratis cukup untuk rilis bulanan. |

**Cara menghemat kuota Firestore:**

- Satu dokumen = ringkasan per hari per anak (mis. `children/{id}/days/2026-12-18`), bukan satu dokumen per log, sehingga 30 log harian hanya menjadi ±1–3 penulisan.
- Sinkron berkelompok (batch) setiap beberapa menit atau saat aplikasi ditutup, bukan setiap ketukan.
- Security Rules: setiap pengguna hanya bisa membaca dan menulis dokumen miliknya sendiri; akses pasangan lewat daftar anggota keluarga (Fase 2).
- Pasang alert anggaran jika suatu saat pindah ke paket Blaze.

**Perkiraan kapasitas gratis \[ASUMSI\]:** jika satu pengguna aktif rata-rata membuat 10 penulisan dan 20 pembacaan per hari, kuota harian cukup untuk ±2.000 pengguna aktif harian. Itu jauh di atas target 1.000 pengguna aktif bulanan.

### 10.3 Penyesuaian dari bagian 7 untuk tim berdua

| Kebutuhan awal | Versi bootstrapping | Kapan ditingkatkan |
| --- | --- | --- |
| Login OTP nomor HP | Google/Apple/email dulu | Saat ada pendapatan Premium |
| Penetration test pihak ketiga | Checklist mandiri OWASP MASVS-L1 + Security Rules diuji dengan emulator | Sebelum 10.000 pengguna atau saat ada dana |
| Rilis Android & iOS bersamaan | Android dulu; kode tetap kompatibel iOS | Bulan 9–12 setelah Fase 2 berjalan |
| Medical Advisor berbayar | Reviewer relawan: dokter anak/bidan/konselor laktasi dari jaringan pribadi, dengan kredit di aplikasi | Saat Premium berjalan (honor per tinjauan) |

### 10.4 Pembagian peran

| Area | Istri — Product, Konten & Komunitas | Suami — Teknis & Rilis |
| --- | --- | --- |
| Produk | Menjaga PRD & prioritas, menulis user story, memutuskan scope tiap bulan | Estimasi teknis, memberi tahu jika scope terlalu besar |
| Desain | Sketsa alur di Figma (template gratis), menulis semua teks aplikasi (microcopy) yang empatik | Mengubah desain menjadi UI, menjaga konsistensi komponen |
| Konten & medis | Riset konten janin mingguan, milestone, jadwal imunisasi IDAI; mencari dan berkomunikasi dengan reviewer medis; menulis disclaimer | Memasukkan konten ke JSON, memastikan rumus klinis sesuai referensi |
| Kode & data | — | Arsitektur, database lokal, sync Firestore, grafik, PDF, notifikasi |
| Keamanan & privasi | Menyusun kebijakan privasi & formulir Data Safety (bahasa awam) | Enkripsi, Security Rules, hapus akun, audit dependensi |
| QA | Menyusun skenario uji dari acceptance criteria, uji di HP sendiri dan HP keluarga, mencatat bug | Memperbaiki bug, unit test untuk rumus klinis |
| Komunitas & promosi | Konten media sosial, grup komunitas, merekrut 12+ penguji tertutup | Membantu konten “di balik layar” teknis (build in public) |
| Rilis | Listing Play Store (judul, deskripsi, screenshot) | Akun Play Console, build, closed testing, rilis bertahap |
| Keputusan bersama | Rapat mingguan 30 menit: pilih 1–3 target minggu depan | Rapat mingguan 30 menit |

**Aturan main agar tetap harmonis:** satu papan tugas bersama (Trello/Notion gratis), keputusan produk di tangan istri dan keputusan teknis di tangan suami, serta tidak membahas pekerjaan aplikasi di luar jadwal yang disepakati.

## 11. Rencana jadwal kerja mingguan & roadmap santai (6 bulan)

**Dengan ±7 jam per orang per minggu, MVP Android dapat dirilis di akhir bulan ke-6. Ritmenya: 3 minggu membangun, lalu 1 minggu ringan untuk perbaikan dan istirahat setiap bulan.** Target awal 2–3 bulan di bagian 1 berlaku untuk tim penuh; untuk tim berdua paruh waktu, 6 bulan adalah target yang realistis.

### 11.1 Pola kerja mingguan

| Slot | Istri | Suami | Durasi |
| --- | --- | --- | --- |
| Senin malam (setelah anak tidur) | Riset/tulis konten | Coding fitur | 1,5 jam |
| Rabu malam | Konten media sosial (batch 2–3 video) | Coding fitur | 1,5 jam |
| Kamis malam | Bebas / istirahat | Coding atau perbaikan bug | 0–1,5 jam (opsional) |
| Sabtu pagi (bergantian menjaga anak) | Deep work 2 jam: desain alur, uji aplikasi, balas komunitas | Deep work 3 jam: fitur besar | 2–3 jam |
| Minggu malam | Rapat mingguan bersama | Rapat mingguan bersama | 30 menit |
| **Total per minggu** | **±5,5–7 jam** | **±6,5–8 jam** |  |

**Format rapat mingguan (30 menit):**

1. Apa yang selesai minggu ini? (5 menit, rayakan sekecil apa pun)
2. Apa yang menghambat? (10 menit)
3. Pilih maksimal 3 target minggu depan (10 menit)
4. Cek energi: “Minggu depan kita sanggup berapa jam?” (5 menit)

**Aturan anti-burnout:**

- Minggu ke-4 setiap bulan adalah **minggu ringan**: tidak ada fitur baru, hanya perbaikan bug, dokumentasi, atau istirahat.
- Saat anak sakit, ada urusan keluarga, atau pekerjaan utama sedang padat, minggu itu boleh 0 jam tanpa rasa bersalah; roadmap bergeser, bukan dipaksakan.
- Tidak coding lewat pukul 23.00.
- Sebelum menunda rilis, potong scope dulu (lihat 11.3).

### 11.2 Roadmap per bulan

**MVP Android live di akhir bulan ke-6, setelah closed test 14 hari** (setiap bulan: 3 minggu membangun + 1 minggu ringan)

```mermaid
flowchart LR
    B1["Bulan 1: Riset & desain alur, prototipe"] --> B2["Bulan 2: Fondasi, promil, hamil"]
    B2 --> B3["Bulan 3: Menyusui + transisi lahir"]
    B3 --> B4["Bulan 4: Tumbuh kembang + prematur"]
    B4 --> B5["Bulan 5: Cloud, PDF, edge cases"]
    B5 --> G1{{"Closed test dimulai: 12+ penguji, 14 hari"}}
    G1 --> B6["Bulan 6: Closed test & rilis"]
    B6 --> G2{{"Live di Play Store"}}
```

Empat bulan pertama membangun fitur per fase; bulan ke-5 menyatukan cloud dan PDF; bulan ke-6 dihabiskan untuk closed test wajib Play Store dan rilis.

| Bulan | Fokus | Hasil akhir bulan (definisi selesai) | Tugas utama istri | Tugas utama suami |
| --- | --- | --- | --- | --- |
| 1 | Riset & desain alur | Prototipe Figma yang bisa diklik untuk 4 fase; 1–2 reviewer medis bersedia | Wawancara 8–10 ibu (min. 4 orang tua alumni NICU), daftar konten, wireframe | Setup proyek Flutter, struktur database lokal, daftar akun Play Console & verifikasi identitas |
| 2 | Fondasi + Promil + Hamil | Onboarding, disclaimer, kalender haid, asam folat, HPL, kick counter, timer kontraksi berjalan offline | Konten janin minggu 4–42 (dicicil), teks onboarding & disclaimer | Navigasi fase, notifikasi lokal, rumus masa subur & HPL + unit test |
| 3 | Menyusui + transisi lahir | Timer menyusui, pumping, stok ASIP + kedaluwarsa, popok; alur “Bayi sudah lahir” | Skenario uji fitur menyusui, rekrut calon penguji tertutup | Modul menyusui, transisi fase, dukungan profil kembar |
| 4 | Tumbuh kembang + prematur | Kurva WHO, Fenton → WHO, usia koreksi, milestone, imunisasi IDAI, KMC, target susu | Data milestone & jadwal imunisasi, review medis rumus prematur | Tabel LMS WHO & Fenton, grafik, logika transisi, unit test usia koreksi |
| 5 | Cloud, PDF & edge cases | Login + sync Firestore, ekspor PDF, hapus akun, alur keguguran, uji internal keluarga | Kebijakan privasi, formulir Data Safety, uji alur sensitif dengan empati | Sync, Security Rules, PDF, enkripsi lokal, checklist keamanan |
| 6 | Closed testing & rilis | Closed test 14 hari lulus, aplikasi live di Play Store | Mengawal 15–20 penguji, listing & screenshot ASO, konten peluncuran | Perbaikan bug, ajukan akses produksi, rilis bertahap |

**Penting di bulan ke-6:** akun Play Console personal yang dibuat setelah 13 November 2023 wajib menjalankan closed test dengan minimal 12 penguji yang ikut tanpa putus selama 14 hari sebelum boleh mengajukan rilis produksi ([Google Play Console Help](https://support.google.com/googleplay/android-developer/answer/14151465)). Rekrut 15–20 penguji untuk cadangan dan mulai closed test di minggu pertama bulan ke-6.

### 11.3 Katup pengaman scope (dipotong jika terlambat)

Urutan fitur yang boleh digeser ke v1.1 tanpa merusak nilai inti:

1. Log promil detail (suhu basal, checklist persiapan); kalender & asam folat tetap ada
2. Timer kontraksi
3. Insight mingguan
4. Sinkronisasi cloud (aplikasi tetap bisa dirilis offline-only dengan fitur cadangan manual ke file)

Yang **tidak boleh** dipotong: mode prematur (usia koreksi, Fenton → WHO), transisi fase tanpa kehilangan data, disclaimer, dan alur keguguran.

## 12. Strategi promosi organik (tanpa biaya iklan)

**1.000 pengguna pertama didapat dari kepercayaan, bukan iklan: istri membangun audiens selama 6 bulan pengembangan lewat cerita jujur dan edukasi singkat, sehingga saat rilis sudah ada ±300 orang di daftar tunggu yang siap mengunduh.** Pesan intinya: “Setiap anak tumbuh sesuai waktunya.”

### 12.1 Target corong (funnel) 1.000 pengguna aktif \[ASUMSI\]

| Tahap | Target | Kapan | Sumber utama |
| --- | --- | --- | --- |
| Pengikut gabungan (TikTok, IG, Threads) | 3.000 | Akhir bulan 6 | Konten edukasi & cerita |
| Daftar tunggu (email/WhatsApp Channel) | 300 | Saat rilis | Tautan di bio, formulir Google gratis |
| Penguji tertutup | 15–20 | Awal bulan 6 | Daftar tunggu + grup komunitas |
| Unduhan | 2.000 | 3 bulan setelah rilis | Daftar tunggu, konten, grup, ASO |
| Pengguna aktif bulanan | 1.000 | 3 bulan setelah rilis | Retensi ±50% dari unduhan |

### 12.2 Kanal & taktik

| Kanal | Taktik | Frekuensi | PIC |
| --- | --- | --- | --- |
| TikTok & Instagram Reels | Video 30–60 detik: edukasi + cerita, wajah atau voice-over, teks besar | 3 video/minggu (dibuat batch Rabu malam) | Istri |
| Threads & Instagram Story | Cerita harian build in public, polling fitur, tanya jawab | 3–5 kali/minggu, ringan | Istri |
| Grup komunitas (Facebook/WhatsApp/Telegram ibu hamil, ASI, orang tua prematur) | Ikut berdiskusi & membantu dulu; perkenalkan aplikasi hanya jika relevan dan diizinkan admin | 2–3 interaksi/minggu | Istri |
| Kolaborasi | Konselor laktasi, bidan, dan akun komunitas prematur: live bersama, review jujur, kode “Pendukung Awal” | 1 kolaborasi/bulan mulai bulan 4 | Istri |
| Rumah sakit/klinik (opsional) | Kartu QR sederhana untuk ruang perina/klinik laktasi jika diizinkan | Setelah rilis | Istri + Suami |
| Play Store (ASO) | Judul, deskripsi, screenshot, ulasan | Optimasi bulanan | Istri (teks), Suami (data) |
| Konten “di balik layar” teknis | Proses membuat grafik Fenton, keamanan data | 1 video/bulan | Suami |

**Etika promosi di komunitas:** jangan spam tautan, jangan memanfaatkan unggahan duka, dan selalu ungkapkan bahwa kalian pembuat aplikasinya.

### 12.3 App Store Optimization (Play Store)

| Elemen | Usulan |
| --- | --- |
| Judul (≤30 karakter) | Dekap: Hamil, ASI & Prematur |
| Deskripsi singkat (≤80 karakter) | Catat promil, kehamilan, menyusui & tumbuh kembang, termasuk bayi prematur |
| Kata kunci di deskripsi panjang | kalender kehamilan, HPL, masa subur, program hamil, kick counter, timer menyusui, stok ASIP, tumbuh kembang bayi, bayi prematur, BBLR, usia koreksi, grafik pertumbuhan, imunisasi IDAI, KMC metode kanguru |
| Screenshot (8) | 1 nilai utama + 1 per fase + 2 khusus prematur (usia koreksi & grafik Fenton→WHO) + 1 PDF dokter + 1 privasi data |
| Ulasan | Minta ulasan setelah momen positif (mis. 7 hari mencatat berturut-turut), bukan saat cemas; balas semua ulasan dalam 48 jam |
| Kategori | Medis atau Parenting \[ASUMSI — pilih satu dan uji\] |

### 12.4 Ide konten build in public (dicicil selama 6 bulan)

| Bulan | Tema | Contoh konten singkat |
| --- | --- | --- |
| 1 | Kenapa kami membuat Dekap | “Kami suami-istri yang membuat aplikasi untuk ibu, ini alasannya”; “Apa yang paling bikin Bunda cemas saat cek tumbuh kembang?” (polling) |
| 1–6 | Seri “Usia Koreksi 101” | Cara menghitung usia koreksi dalam 30 detik; kenapa bayi prematur tidak bisa dibandingkan dengan bayi cukup bulan; kapan berhenti memakai usia koreksi |
| 2 | Promil & hamil | Mitos vs fakta masa subur; kenapa asam folat dimulai sebelum hamil; cara menghitung HPL dari HPHT |
| 3 | Menyusui | Aturan simpan ASIP (dengan sumber); tips stok ASIP untuk ibu bekerja; “Sisi mana tadi ya?” (relatable) |
| 4 | Bayi prematur | Cerita orang tua alumni NICU (dengan izin); apa itu metode kanguru (KMC); membaca grafik Fenton |
| 4–5 | Di balik layar | Sketsa desain lama vs baru; “Kami menghapus fitur ini karena masukan kalian”; cara kami menjaga data kesehatan tetap privat |
| 5 | Ajakan bergabung | “Cari 20 Bunda untuk uji coba aplikasi” + formulir pendaftaran |
| 6 | Peluncuran | Hitung mundur 7 hari; video demo 60 detik; terima kasih kepada penguji (dengan izin) |

**Aturan konten kesehatan:** setiap konten medis menyertakan sumber (Kemenkes, IDAI, WHO) dan kalimat “konsultasikan dengan tenaga kesehatan”; konten sensitif ditinjau reviewer medis sebelum tayang.

## 13. Estimasi biaya awal & operasional (tahun pertama)

**Jika rilis Android saja dengan semua layanan versi gratis, biaya wajib tahun pertama hanya ±Rp660.000. Versi “nyaman” dengan merek terdaftar, ikon profesional, dan honor reviewer medis ±Rp3,8 juta, dan menambah iOS menjadi ±Rp5,6 juta.** Kurs yang dipakai Rp18.400/US$ (kurs pertengahan Desember 2026); harga dalam dolar dapat berubah mengikuti kurs.

### 13.1 Rincian biaya

| Item | Jenis | Biaya asli | Rupiah (tahun 1) | Hemat | Nyaman | Nyaman + iOS |
| --- | --- | --- | --- | --- | --- | --- |
| Google Play Console (sekali bayar) | Wajib | US$25 | Rp460.000 | ✓ | ✓ | ✓ |
| Domain .com untuk website & kebijakan privasi \[estimasi\] | Wajib | — | Rp200.000 | ✓ | ✓ | ✓ |
| Hosting website (Firebase Hosting/GitHub Pages) | Wajib | Gratis | Rp0 | ✓ | ✓ | ✓ |
| Backend Firebase Spark (Firestore, Auth, Crashlytics, Remote Config) | Wajib | Gratis | Rp0 | ✓ | ✓ | ✓ |
| Email kontak @domain (Cloudflare Email Routing/Zoho gratis) | Wajib | Gratis | Rp0 | ✓ | ✓ | ✓ |
| Desain (Figma & Canva paket gratis) | Wajib | Gratis | Rp0 | ✓ | ✓ | ✓ |
| Pendaftaran merek “Dekap” di PDKI, 1 kelas, tarif UMK \[estimasi — cek tarif terbaru\] | Opsional | — | Rp500.000 |  | ✓ | ✓ |
| Ikon aplikasi & aset toko oleh desainer lepas \[estimasi\] | Opsional | — | Rp500.000 |  | ✓ | ✓ |
| Honor reviewer medis (2 sesi tinjauan) \[estimasi\] | Opsional | — | Rp1.000.000 |  | ✓ | ✓ |
| Apresiasi 20 penguji tertutup (e-wallet Rp25.000/orang) | Opsional | — | Rp500.000 |  | ✓ | ✓ |
| Cadangan jika pindah ke Firebase Blaze (Rp50.000/bulan) \[estimasi\] | Opsional | Pay-as-you-go | Rp600.000 |  | ✓ | ✓ |
| Apple Developer Program (per tahun) | Opsional | US$99 | Rp1.821.600 |  |  | ✓ |
| RevenueCat (Fase 2) | Opsional | Gratis di tahap awal | Rp0 |  | ✓ | ✓ |
| **Total tahun pertama** |  |  |  | **Rp660.000** | **Rp3.760.000** | **Rp5.581.600** |

Biaya Apple adalah keanggotaan tahunan US$99 ([Apple Developer](https://developer.apple.com/programs/enroll/)). Kuota Firestore gratis per hari dibahas di bagian 10.2 ([Firebase pricing](https://firebase.google.com/docs/projects/billing/firebase-pricing-plans)).

**Biaya tersembunyi yang perlu diingat:**

- Build iOS butuh macOS. Pinjam Mac atau pakai layanan CI build iOS berkuota gratis \[ASUMSI\]; jangan beli Mac di tahun pertama.
- Waktu kalian berdua (±360 jam gabungan selama 6 bulan) adalah “biaya” terbesar; jaga agar tetap menyenangkan.
- Biaya layanan Google Play 15% atas pendapatan langganan di Fase 2 ([Android Developers Blog](https://android-developers.googleblog.com/2021/10/evolving-business-model.html)).

### 13.2 Saran penghematan

1. **Android dulu, iOS belakangan.** Menunda iOS menghemat ±Rp1,8 juta per tahun dan waktu pengujian di dua platform. Kode Flutter tetap siap iOS; masuk iOS saat Premium sudah menghasilkan atau saat ≥20% permintaan datang dari pengguna iPhone.
2. **Hitung semua di HP.** PDF, grafik, dan pengingat lokal membuat tagihan server tetap Rp0.
3. **Jangan pakai OTP SMS** di awal; login Google/Apple/email gratis.
4. **Tetap di paket Spark** selama mungkin. Kalaupun pindah ke Blaze, pasang batas anggaran dan alert.
5. **Barter, bukan bayar:** reviewer medis dan konselor laktasi mendapat kredit di aplikasi, promosi di media sosial, dan akses Premium seumur hidup.
6. **Satu domain untuk semuanya:** landing page, kebijakan privasi, formulir daftar tunggu, dan email kontak.
7. **Gunakan HP lama** keluarga sebagai perangkat uji Android kelas bawah.
8. **Daftarkan merek setelah validasi**, misalnya saat daftar tunggu mencapai 300 orang, tetapi sebelum peluncuran publik.

### 13.3 Titik impas

| Skenario biaya | Biaya tahun 1 | Pelanggan tahunan Premium yang dibutuhkan (±Rp126.650 bersih) |
| --- | --- | --- |
| Hemat | Rp660.000 | 6 |
| Nyaman | Rp3.760.000 | 30 |
| Nyaman + iOS | Rp5.581.600 | 45 |

Pendapatan afiliasi dan donasi di Fase 1 dapat mengurangi angka ini.

## 14. Rencana rilis, risiko, asumsi & open questions

**Rencana 12 minggu di bawah berlaku jika tersedia tim penuh (1 PM, 1 desainer, 2 mobile engineer, 1 backend, 1 QA, 1 Medical Advisor paruh waktu) \[ASUMSI\]; untuk tim berdua, jadwal yang berlaku adalah roadmap 6 bulan di bagian 11.** Kriteria go/no-go, risiko, dan open questions di bagian ini berlaku untuk kedua skenario.

### 9.1 Rencana rilis

1. **Minggu 1–2 — Discovery & desain:** wawancara 8–10 orang tua (min. 4 alumni NICU), wireframe alur inti, validasi parameter klinis dengan Medical Advisor, keputusan tech stack (mis. Flutter/React Native + backend terkelola).
2. **Minggu 3–8 — Build:** sprint 1 akun, sync, promil; sprint 2 hamil & menyusui; sprint 3 tumbuh kembang & mode prematur (Fenton/WHO); transisi fase dan PDF di akhir.
3. **Minggu 9–10 — Beta tertutup:** 50–100 pengguna (komunitas ibu & orang tua bayi prematur), pen-test, review konten medis, persiapan listing toko.
4. **Minggu 11–12 — Rilis publik bertahap:** submit review toko, staged rollout Android 10% → 50% → 100%, iOS phased release.

**Kriteria go/no-go:** semua Must-have lolos acceptance criteria; crash-free ≥99,5% di beta; 0 temuan keamanan kritis/tinggi terbuka; seluruh konten & parameter klinis disetujui Medical Advisor; kebijakan privasi & disclaimer disetujui legal.

### 9.2 Risiko & mitigasi

| Risiko | Dampak | Kemungkinan | Mitigasi |
| --- | --- | --- | --- |
| Scope 27 Must-have terlalu besar untuk 12 minggu | Tinggi | Tinggi | Rilis bertahap per fase bila perlu; komponen bersama (timer, log, grafik) dibangun sekali; cadangan geser fitur Should-have |
| Kesalahan perhitungan klinis (usia koreksi, Fenton, z-score) | Tinggi | Sedang | Unit test dengan data referensi, review Medical Advisor, parameter konfigurabel di server |
| Lisensi data kurva Fenton/WHO & konten | Sedang | Sedang | Cek lisensi penggunaan komersial data Fenton; WHO growth standards; atribusi di aplikasi |
| Penolakan review App Store/Play (aplikasi kesehatan) | Tinggi | Sedang | Checklist kepatuhan sejak minggu 1, disclaimer jelas, tidak ada klaim diagnosis |
| Kebocoran data kesehatan | Sangat tinggi | Rendah | Enkripsi, pen-test, least privilege, rencana insiden UU PDP |
| Retensi rendah setelah minggu pertama | Tinggi | Sedang | Quick-log 1 ketukan, pengingat bernilai (bukan spam), insight mingguan |
| Notifikasi tidak sensitif saat kehilangan | Tinggi (reputasi & emosional) | Rendah | Alur 6.1 diuji khusus, penghentian notifikasi ≤60 detik di semua perangkat |
| Akuisisi 1.000 pengguna aktif tanpa budget besar | Sedang | Sedang | Kemitraan komunitas prematur, konselor laktasi, klinik tumbuh kembang |

### 9.3 Asumsi

| Asumsi | Bagian |
| --- | --- |
| Target 1.000 pengguna aktif diukur dalam 90 hari setelah rilis publik | 2 |
| Target D7 45%, aktivasi 60%, ekspor PDF 15% | 2 |
| Belum ada aplikasi berbahasa Indonesia yang menggabungkan semua fase + Fenton | 1 |
| Komposisi tim dan tech stack cross-platform | 9 |
| Server di region Jakarta; Android 8.0+ dan iOS 15+ | 7 |
| Parameter klinis default (kick counter 10 gerakan/2 jam, 5-1-1, masa simpan ASIP, transisi PMA 50 minggu, usia koreksi s.d. 24 bulan) | 4, 5 |

### 9.4 Open questions

- [ ] Nama final: Dekap atau alternatif lain? Perlu cek merek dagang dan ketersediaan nama di toko aplikasi. (PIC: PM + Legal)
- [ ] Sumber milestone resmi: KPSP/Buku KIA, CDC, atau kombinasi? (PIC: Medical Advisor)
- [ ] Batas transisi Fenton → WHO: PMA 50 minggu atau 40 minggu (term-equivalent)? (PIC: Medical Advisor)
- [ ] Lisensi penggunaan komersial data kurva Fenton. (PIC: Legal)
- [ ] Apakah akses bersama pasangan perlu naik ke Must-have mengingat ayah sering ikut mencatat di NICU? (PIC: PM, dari hasil wawancara)
- [ ] Kanal akuisisi utama dan budget untuk mencapai 1.000 pengguna aktif. (PIC: Growth)
- [ ] Penyedia cloud & region penyimpanan data. (PIC: Tech Lead)

### Sumber

- [Kemenkes RI — Upaya Pencegahan Bayi Lahir Prematur (15 Des 2023)](https://www.kemkes.go.id/id/upaya-pencegahan-bayi-lahir-prematur)
- [Google Play Console Help — App testing requirements for new personal developer accounts](https://support.google.com/googleplay/android-developer/answer/14151465)
- [Android Developers Blog — Evolving our business model (biaya layanan langganan 15%)](https://android-developers.googleblog.com/2021/10/evolving-business-model.html)
- [Firebase — Pricing plans (kuota paket Spark)](https://firebase.google.com/docs/projects/billing/firebase-pricing-plans)
- [Apple Developer — Become a member (US$99/tahun)](https://developer.apple.com/programs/enroll/)
- [Industry.co.id — Shopee Affiliate 2026 (kisaran komisi)](https://www.industry.co.id/read/151716/shopee-affiliate-cara-dapat-uang-dari-shopee-tanpa-modal-cuma-modal-hp)
- [Bisnis.com — Nilai tukar rupiah 16 Desember 2026](https://market.bisnis.com/read/20261216/93/2029919/nilai-tukar-rupiah-terhadap-dolar-as-hari-ini-rabu-16-desember-2026)
