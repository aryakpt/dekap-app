# PLAN Dekap

> Sementara. Rencana lengkap disusun lewat `pet-task-planner` setelah `docs/ARCHITECTURE.md` ada.

## Keputusan sementara (FE)

- Monorepo: `apps/mobile` (Flutter), `apps/backend` (backend kustom, stack menyusul).
- Paket FE: `go_router` (navigasi), `flutter_riverpod` (state), `shared_preferences` (status onboarding). Database lokal (Drift) menyusul saat fitur log.
- Login/sinkronisasi (F-01) menunggu backend; onboarding berjalan lokal dulu.
- Struktur FE: clean architecture per fitur (`lib/features/<fitur>/{domain,data,presentation}`); `domain` murni Dart (entities, repositories abstrak, usecases, validators), `data` (datasources, models, repository impl), `presentation` (providers Riverpod, pages, widgets). Kode lintas fitur di `lib/core`, design system di `lib/design_system`.
- Import selalu absolut `package:dekap/...` (lint `always_use_package_imports`).

## Task

- [x] T0 — Setup monorepo, project Flutter, design system di `lib/design_system`.
- [x] T1 — Onboarding FE (PRD 5.1 langkah 2–5, F-26): sambutan → disclaimer + consent → pilih fase → data minimum per fase → penjelasan mode prematur → Beranda ringkas. Tersimpan lokal; buka ulang aplikasi langsung ke Beranda.
  - Selesai bila: tombol lanjut terkunci sampai disclaimer & consent data kesehatan dicentang; consent analytics opsional dan terpisah; bayi < 37 minggu masuk layar mode prematur; BB lahir tidak wajar minta konfirmasi tapi tetap bisa disimpan (PRD 6.4); Beranda menampilkan usia kehamilan + HPL atau usia kronologis + koreksi dengan label "Perkiraan, bukan diagnosis".
  - Di luar scope: login, pengingat awal (langkah 6), data USG, data per bayi kembar.
- [x] T2 — App shell: bottom navigation 5 tab (Beranda, Catat, Grafik, Jadwal, Profil) dengan state per tab terjaga; tab yang belum ada isinya menampilkan empty state. Branch `feat/app-shell-navigation`.
  - Selesai bila: setelah onboarding, kelima tab tampil dan bisa dipindah tanpa kehilangan posisi scroll; onboarding tidak menampilkan bottom nav; komponen `EmptyState` di design system.
- [x] T2b — Pilih tanggal di Beranda: tombol kalender dan strip minggu yang bisa ditekan; PhaseHero mengikuti tanggal terpilih. Branch `feat/home-date-picker`.
  - Selesai bila: tanggal terpilih ditandai lingkaran hanya pada angkanya; tanggal di luar data (sebelum HPHT/lahir, jauh melewati HPL) menampilkan keterangan, bukan angka minus; ada jalan kembali ke hari ini.
- [x] T2c — Poles UI: bottom nav baru (menempel di bawah, label selalu tampil, tombol Catat bulat di tengah, ikon Phosphor lewat paket `phosphor_flutter`), animasi halus yang mengikuti reduced-motion, ornamen daun & lingkar di `DekapBackdrop`, warna awal `ProgressRing` tidak patah. Branch `feat/ui-polish`.
- [x] T3 — Profil & Pengaturan: lihat dan ubah data fase, ganti fase (F-24), cabut/berikan consent analytics (NFR-S6), pindahkan menu design system & atur ulang onboarding dari Beranda ke Profil. Branch `feat/profile-settings`.
  - Selesai bila: data fase aktif bisa diubah dengan validasi yang sama seperti onboarding; ganti fase butuh konfirmasi dan mengarsipkan data lama ke Riwayat; promil → hamil memakai haid terakhir sebagai HPHT, hamil → melahirkan menghitung usia kehamilan saat lahir.
  - Di luar scope: alur "Kehamilan berakhir" (Pemulihan), "Selesai menyusui", ekspor PDF.
- [x] T4 — Fondasi database lokal terenkripsi (NFR-S2): `drift` + `sqlite3` dengan SQLite3MultipleCiphers (AES-256, format SQLCipher 4), kunci di Keychain/Keystore lewat `flutter_secure_storage`.
  - Selesai bila: profil tersimpan di database terenkripsi; data lama di SharedPreferences dipindahkan lalu dihapus; kunci salah/hilang menampilkan layar gagal tanpa menghapus data diam-diam; backup otomatis Android mati.
  - Di luar scope: tabel haid dan log harian (T5), pengecualian backup iCloud (butuh Xcode).
- [x] T5 — Kalender haid (F-03) + prediksi masa subur (F-04) di tab Catat untuk fase promil. Branch `feat/period-calendar`.
  - Selesai bila: haid bisa dicatat, diubah, dan dihapus; rata-rata memakai 3–6 siklus terakhir (kurang dari 2 siklus memakai panjang siklus di profil, bawaan 28 hari); masa subur 6 hari (5 hari sebelum ovulasi sampai hari ovulasi); siklus tidak teratur (selisih > 7 hari) tampil sebagai rentang dengan anjuran konsultasi setelah 3 bulan; ada label bukan alat kontrasepsi; Beranda memakai perhitungan yang sama.
  - Di luar scope: grafik siklus di tab Grafik, log promil (F-06), pengingat, haid setelah melahirkan.
- [x] T5b — Kalender siklus interaktif di Beranda (fase promil): tombol kalender membuka kalender bertanda; mengetuk tanggal menampilkan haid dan perkiraan selesainya, masa subur, ovulasi, dan haid berikutnya. Branch `feat/home-cycle-calendar`.
- [x] T5c — Kalender kehamilan dan kalender si kecil di Beranda, menggantikan pemilih tanggal biasa. Branch `feat/phase-calendar`.
  - Selesai bila: kalender hamil menandai trimester dan perkiraan lahir; kalender bayi menandai hari lahir, genap bulan, dan awal usia koreksi (hanya prematur); hari yang ada catatannya bertitik; mengetuk tanggal menampilkan usia dan ringkasan catatan hari itu, terpisah per bayi kembar.
  - Di luar scope: jadwal kontrol, imunisasi, dan pengingat (T10).
- [x] T6 — Catatan harian semua fase di tab Catat dan Beranda. Branch `feat/daily-logs`.
  - Isi: gerakan janin (F-09), kontraksi (F-10), menyusui dan botol (F-12), pumping (F-13), stok ASIP (F-14), popok (F-15), KMC (F-22), target susu (F-23), log promil (F-06), suplemen harian (bagian catatan F-05 dan F-11), ukuran bayi (data untuk F-16 dan F-20).
  - Selesai bila: semua contoh Given/When/Then PRD 4.3 untuk F-09, F-14 (FIFO), F-22, dan F-23 (sisa target) lulus test; timer tetap benar setelah aplikasi ditutup; gagal simpan tidak menghilangkan timer atau membuat catatan ganda; catatan bayi kembar terpisah per bayi; semua layar muat di 320dp dengan huruf 2x.
  - Belum termasuk: notifikasi (F-05, F-11, F-14, F-23), tombol panggil kontak darurat (F-09), target gerakan janin yang bisa diatur.
  - [VALIDASI MEDIS]: batas 10 gerakan/2 jam, pola 5-1-1, batas simpan ASIP segar dan cair, warna tinja yang perlu diperiksa, isi daftar persiapan hamil, dan peringatan kontraksi sebelum 37 minggu (tanda "Perlu perhatian" muncul bila ada 2 kontraksi berjarak paling lama 1 jam dalam 24 jam terakhir).
- [x] T6b — Perbaikan audit anti-slop: kontrol bisa dipakai dengan keyboard, sumber anjuran kesehatan, latar lebih tenang, `docs/DESIGN.md`. Branch `fix/anti-slop-audit`.
  - Tab Grafik disembunyikan sampai T11 selesai. Tab Jadwal tampil lagi sejak T10.
  - Sakelar izin analytics disembunyikan sampai ada data yang dikirim. Saat fitur itu dibuat, minta izin ulang ke semua pengguna.
  - [VALIDASI MEDIS]: isi dan sumber anjuran di Beranda, layar prematur, dan stok ASI perah.
- [x] T7 — HPL dari USG, koreksi manual, dan riwayat perubahan (F-07); batas usia koreksi 24 bulan (F-19). Branch `feat/usg-due-date`.
  - Selesai bila: HPL bisa dihitung dari haid terakhir, hasil USG, atau tanggal dokter; setiap perubahan tercatat di Profil; profil versi lama tetap terbaca; koreksi HPL tidak menyembunyikan catatan harian; setelah 24 bulan Dekap memakai usia sejak lahir, memberi tahu di Profil, dan usia koreksi bisa tetap ditampilkan.
  - [VALIDASI MEDIS]: batas isian USG 4–42 minggu, HPL paling lama 4 minggu lewat, dan teks peralihan usia koreksi.
- [x] T8 — Kehamilan berakhir, mode Pemulihan, Kenangan, batalkan ganti fase 7 hari, selesai menyusui (F-24, PRD 6.1). Branch `feat/pregnancy-ended`.
  - Selesai bila: kehamilan atau bayi bisa ditutup lewat Ganti fase dengan tanggal dan catatan opsional; Beranda Pemulihan tidak memuat info janin, bayi, atau ajakan hamil lagi; data masuk Kenangan yang terpisah dari Riwayat dan bisa dihapus permanen lewat dua langkah; ganti fase bisa dibatalkan sampai 7 hari; selesai menyusui menyembunyikan catatan menyusui dan perah ASI, stok tampil sampai habis.
  - [VALIDASI MEDIS]: daftar tanda bahaya di Pemulihan, batas tampilnya sampai 6 minggu setelah melahirkan, dan rujukan Healing119.
- [x] T8b — Tampilan bayi di NICU dan tombol "Bayi sudah pulang" (PRD 6.2). Branch `feat/nicu-view`.
  - Selesai bila: bayi < 32 minggu atau < 1.500 g ditanyakan di Beranda apakah masih dirawat; selama dirawat, perah ASI, stok ASI, dan metode kanguru didahulukan dan pengingat imunisasi dijeda; "Bayi sudah pulang" mengembalikan tampilan dan pengingat; kembar diatur per bayi; bayi lain sampai usia 6 bulan bisa ditandai dari Profil.
  - Berbeda dari PRD: kartu menanyakan dulu, tidak aktif otomatis, karena bayi bisa sudah pulang saat Dekap dipasang. Beranda baru disederhanakan bila semua bayi yang aktif sedang dirawat. Yang dijeda hanya pengingatnya, bukan anjuran imunisasinya.
  - Belum termasuk: tanggal masuk dan pulang, penundaan milestone (T12), status perawatan di PDF.
  - [VALIDASI MEDIS]: jeda pengingat imunisasi selama dirawat, teks metode kanguru, dan anjuran penyimpanan ASI untuk rumah sakit.
- [x] T8c — Tombol "Bayi sudah lahir" dan form kelahiran cepat (PRD 6.2 butir 1–2, US-H6). Branch `feat/quick-birth`.
  - Selesai bila: tombol tampil di Beranda hamil sejak minggu ke-20; form hanya meminta tanggal lahir dan jumlah bayi; usia kehamilan dihitung dari perkiraan lahir dan bisa diubah; nama, berat, dan ukuran lahir bisa dilengkapi di Profil; perlu konfirmasi dan bisa dibatalkan 7 hari.
  - Aturan: batas bawah usia kehamilan saat lahir turun dari 22 ke 20 minggu di semua form, supaya kelahiran sejak minggu ke-20 bisa dicatat.
  - Belum termasuk: ajakan "HPL sudah lewat 7 hari, apakah bayi sudah lahir?", ajakan melengkapi berat lahir di Beranda.
  - [VALIDASI MEDIS]: batas bawah 20 minggu.
- [x] T8d — Perbaikan hasil uji menyeluruh di emulator. Branch `fix/e2e-findings`.
  - Selesai bila: akhir onboarding tidak menampilkan layar "Pilih fase dulu"; timer yang berjalan terlihat di Beranda; usia di bawah seminggu ditulis dalam hari; kata di Profil tidak terpotong pada huruf besar; judul dan tombol di Beranda dibaca terpisah oleh pembaca layar.
  - [VALIDASI MEDIS]: teks Hepatitis B saat lahir untuk bayi yang sudah lewat 1 hari.
- [x] T9 — Profil per bayi kembar (F-02, PRD 6.3). Branch `feat/twin-profiles`.
  - Selesai bila: nama panggilan dan ukuran lahir tersimpan per bayi; profil kembar lama tetap terbaca dan bisa dilengkapi; kehilangan salah satu bayi hanya memindahkan catatan bayi itu ke Kenangan, saudaranya tetap di Beranda, dan bisa dibatalkan dalam 7 hari tanpa membuang ubahan data saudaranya.
  - Aturan: nomor bayi tidak berubah dan tidak dipakai ulang selama saudaranya ada di Kenangan. Perah ASI dan stok ASI milik ibu, jadi tetap aktif.
  - Belum termasuk: usia kehamilan berbeda per bayi, kembar 4.
- [x] T10 — Jadwal dan pengingat (F-05, F-11, F-14, F-18, F-23). Branch `feat/reminders`.
  - Selesai bila: tab Jadwal tampil; janji kontrol, suplemen harian, imunisasi (H-3 dan H), ASI perah hampir kedaluwarsa, dan sisa target minum bisa diingatkan; izin notifikasi baru diminta saat pengingat pertama dibuat; pengingat berhenti saat fase berganti, kehamilan berakhir, atau bayi masuk Kenangan; hapus semua data ikut membatalkan notifikasi.
  - Privasi: isi notifikasi umum secara bawaan. Isi lengkap (contoh PRD F-14 dan F-23) hanya tampil bila pengguna menyalakannya, karena terbaca di layar kunci dan disimpan sistem di luar database terenkripsi.
  - Berbeda dari PRD: imunisasi memakai Kepmenkes HK.01.07/MENKES/1098/2024, bukan IDAI, karena jadwal IDAI butuh izin untuk dipakai di aplikasi komersial. Jadwal kontrol hamil diisi sendiri; pembagian 6 kontrol per trimester dihapus dari Beranda karena sumbernya bertentangan. Waktu notifikasi bisa bergeser beberapa menit (NFR ±1 menit) karena izin alarm persis tidak diminta.
  - Batasan: paling banyak 60 notifikasi terpasang sekaligus. Suplemen dipasang 30 hari dan target minum 7 hari ke depan, diperpanjang setiap kali aplikasi dibuka.
  - Belum termasuk: ringkasan pengingat yang berubah saat ganti fase, pengingat haid, pengingat perah ASI.
  - [VALIDASI MEDIS]: jadwal imunisasi, teks imunisasi kejar dan bayi prematur, serta jarak waktu pengingat.
- [x] T8e — Teks keselamatan bayi: tinja hitam dan Hepatitis B untuk bayi kecil. Branch `fix/baby-safety-text`.
  - Selesai bila: tinja hitam setelah usia 3 hari diberi peringatan; Hepatitis B saat lahir untuk berat lahir di bawah 2.000 g mengajak bertanya ke dokter, bukan menulis "sebelum usia 24 jam"; bayi prematur yang beratnya belum diisi mendapat teks serupa.
  - [VALIDASI MEDIS]: batas 3 hari untuk mekonium, terutama pada bayi prematur, dan batas 2.000 g.
- [ ] T11 — Kurva WHO dan Fenton (F-16, F-20). Butuh izin tertulis untuk pemakaian komersial; draf suratnya di [GROWTH_CHART_PERMISSION.md](GROWTH_CHART_PERMISSION.md). Tampilkan lagi tab Grafik.
- [ ] T12 — Info janin mingguan dan milestone (F-08, F-17, F-21). Butuh sumber isi dari tenaga medis.
- [ ] T15 — Pemeriksaan medis sebelum rilis. Semua butir [VALIDASI MEDIS] dikumpulkan di [MEDICAL_REVIEW.md](MEDICAL_REVIEW.md).
  - Selesai bila: setiap bagian sudah diperiksa tenaga medis, koreksinya diterapkan di aplikasi, dan sumber yang belum terverifikasi sudah diganti atau dipastikan.
- [x] T13 — Ekspor PDF (F-25). Branch `feat/pdf-export`.
  - Selesai bila: PDF bisa dibuat dari Profil, Kenangan, dan layar hapus data; fase, bayi, rentang, dan isi bisa dipilih; berisi identitas, usia sejak lahir dan usia koreksi, ringkasan per hari, rincian, grafik berat, dan disclaimer di setiap halaman; 30 hari jadi ≤10 detik dan ≤5 MB.
  - Privasi: PDF dibuat di HP dan tidak terkunci, jadi peringatannya tampil sebelum dibagikan. Nama file tidak memuat nama bayi. Salinan sementara untuk menu berbagi dihapus saat aplikasi dibuka lagi, sebelum PDF berikutnya, dan saat hapus semua data. Kenangan tidak muncul di daftar fase, dan catatan pribadinya tidak ikut kecuali dicentang.
  - Berbeda dari PRD: grafik hanya memuat angka yang dicatat, tanpa kurva WHO atau Fenton (menunggu T11). Stok ASI perah tidak dicetak.
  - Belum termasuk: unduh data JSON (NFR-S7), batas 1 kali ekspor untuk versi gratis, event `pdf_exported`, janji kontrol di PDF.
- [x] T14 — Hapus semua data di HP (bagian lokal F-27). Branch `feat/delete-local-data`.
  - Selesai bila: menu ada di Profil bagian Privasi; konfirmasi dua langkah menyebut apa saja yang terhapus; database, kunci enkripsi, dan salinan lama ikut terhapus; aplikasi kembali ke layar awal; penghapusan yang gagal di tengah memberi tahu dan bisa dicoba lagi.
  - Di luar scope: hapus akun di server.
