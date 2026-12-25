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
  - Selesai bila: haid bisa dicatat, diubah, dan dihapus; rata-rata memakai 3–6 siklus terakhir (kurang dari 2 siklus memakai panjang siklus di profil, bawaan 28 hari); masa subur ovulasi −5 s.d. +1 hari; siklus tidak teratur (selisih > 7 hari) tampil sebagai rentang dengan anjuran konsultasi setelah 3 bulan; ada label bukan alat kontrasepsi; Beranda memakai perhitungan yang sama.
  - Di luar scope: grafik siklus di tab Grafik, log promil (F-06), pengingat, haid setelah melahirkan.
- [x] T5b — Kalender siklus interaktif di Beranda (fase promil): tombol kalender membuka kalender bertanda; mengetuk tanggal menampilkan haid dan perkiraan selesainya, masa subur, ovulasi, dan haid berikutnya. Branch `feat/home-cycle-calendar`.
