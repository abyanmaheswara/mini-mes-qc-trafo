# Dokumentasi Mini MES QC Trafo

## Tujuan dan ruang lingkup

Operator mencatat **pengujian**, bukan keputusan akhir per unit. Satu nomor seri dapat diuji beberapa kali tanpa menimpa hasil lama. Tegangan, batas penerimaan, dan waktu pada data contoh adalah simulasi, bukan acuan pabrik (`README.md:3–9`; `database/sample_data.sql:1–3,11–21`).

## Komponen dan alur form

Aplikasi mensyaratkan PHP `^8.2` dan Laravel `^12.0` (`composer.json:8–11`). Skema berasal dari PostgreSQL 18.2 (`database/qc_schema.sql:2–7`). Alur operator:

1. Buka `GET /hasil-uji`. Controller mengambil `id` dan `nomor_seri` dari `trafo`, diurutkan menurut nomor seri; Blade menampilkan nomor seri, tetapi mengirim ID (`routes/web.php:6–7`; `app/Http/Controllers/HasilUjiController.php:10–13`; `resources/views/hasil-uji.blade.php:8–14`).
2. Isi tegangan lalu pilih **Simpan**. Form mengirim `POST /hasil-uji` dengan perlindungan CSRF. Server mewajibkan `trafo_id` berupa bilangan bulat yang ada di tabel dan `nilai_ukur` numerik minimal nol. Kesalahan ditampilkan di form (`resources/views/hasil-uji.blade.php:7–15`; `routes/web.php:7`; `app/Http/Controllers/HasilUjiController.php:15–22`).
3. Server menambah satu baris dengan jenis `Tegangan keluaran (simulasi)`, satuan `V`, batas 215 dan 225. Database mengisi waktu dan status. Setelah berhasil, operator kembali ke form dengan pesan **Hasil uji tersimpan.** (`app/Http/Controllers/HasilUjiController.php:22–29`; `database/qc_schema.sql:35–46`).

## Kamus data PostgreSQL

| Objek | Field dan aturan | Sumber |
|---|---|---|
| `public.trafo` | `id bigint` identity, primary key; `nomor_seri text` unik. Keduanya `NOT NULL`. | `database/qc_schema.sql:70–73,100–107,124–134` |
| `public.hasil_uji` | `id bigint` identity, primary key; `trafo_id bigint` mengacu ke `public.trafo(id)`; `waktu_uji timestamp with time zone` default `now()`; `jenis_uji text`, `satuan text`, `nilai_ukur numeric`, `batas_min numeric`, `batas_max numeric`. Semua field tersebut `NOT NULL`. | `database/qc_schema.sql:32–40,55–62,115–116,142–143` |
| `public.hasil_uji.status` | `text GENERATED ALWAYS AS (...) STORED`: `LULUS` jika `batas_min <= nilai_ukur <= batas_max`, selain itu `GAGAL`. Constraint terpisah mewajibkan `batas_min <= batas_max`. | `database/qc_schema.sql:41–47` |
| `public.riwayat_qc` | Urutan kolom: `id_uji`, `nomor_seri`, `waktu_uji`, `jenis_uji`, `nilai_ukur`, `satuan`, `batas_min`, `batas_max`, `status`. `id_uji` adalah alias `hasil_uji.id`; join pada `trafo.id = hasil_uji.trafo_id`. | `database/qc_schema.sql:81–92` |

## Struktur folder dan fungsi file utama

| Lokasi | Fungsi dan acuan |
|---|---|
| `composer.json` | Persyaratan PHP dan Laravel serta perintah pengembangan (`composer.json:8–11,34–46`). |
| `routes/` | `web.php:6–7` menghubungkan GET dan POST form ke controller. |
| `app/Http/Controllers/` | `HasilUjiController.php:10–29` mengambil daftar unit, memvalidasi kiriman, dan menyimpan hasil. |
| `resources/views/` | `hasil-uji.blade.php:7–15` menampilkan kesalahan, pilihan unit, kolom tegangan, dan tombol Simpan. |
| `database/` | `qc_schema.sql:32–47,70–92` mendefinisikan tabel dan view; `sample_data.sql:5–22` mengisi data simulasi. |
| `docs/` | `handoff-mini-mes-qc-2026-12-21.md:11–28` mencatat demo dan laporan; `laporan/Dashboard_QC_Trafo.pdf` adalah artefak PDF yang ditautkan di bawah. |

## Setup awal Laravel — belum diuji dari instalasi baru

1. **Pasang dependensi.** Siapkan PHP yang memenuhi `^8.2`, Composer, dan driver PHP untuk PostgreSQL. Dari akar proyek jalankan `composer install`; bila membangun aset frontend, jalankan `npm install` lalu `npm run build`. Jangan gunakan skrip `setup` gabungan untuk prosedur ini karena mencakup migrasi (`composer.json:8–11,34–42`; ketersediaan driver belum diverifikasi).
2. **Siapkan konfigurasi privat.** Atur koneksi Laravel ke database demo PostgreSQL melalui konfigurasi lingkungan lokal; jangan salin nilainya ke dokumentasi. Pada instalasi baru, siapkan kunci aplikasi dengan `php artisan key:generate`. Untuk percobaan tanpa tabel sesi Laravel, pilih penyimpanan sesi berbasis file (saran belum diuji; `README.md:29`; `composer.json:35–39`).
3. **Siapkan PostgreSQL 18.** Gunakan database demo kosong yang dituju konfigurasi tadi. Muat skema, kemudian data contoh sekali saja sesuai bagian reproduksi di bawah (`database/qc_schema.sql:2–7`; `database/sample_data.sql:1–3`).
4. **Buka form.** Jalankan `php artisan serve`, buka alamat yang ditampilkan dengan rute `/hasil-uji`, lalu periksa apakah kedua nomor seri contoh muncul sebelum mencoba menyimpan (`composer.json:43–46`; `routes/web.php:6–7`; `database/sample_data.sql:5–7`; `app/Http/Controllers/HasilUjiController.php:10–13`).
5. **Hubungkan Power BI Desktop.** Pilih sumber PostgreSQL dan database demo yang sama, lalu pilih `public.riwayat_qc` dalam mode Import. Setelah operator menyimpan hasil baru, pilih **Home → Refresh**. Angka dasar 7/2/5/2 hanya berlaku sebelum ada kiriman tambahan (`docs/handoff-mini-mes-qc-2026-12-21.md:8–9,27`; `database/sample_data.sql:11–21`).

## Reproduksi dan status instalasi

Untuk demo terpisah, siapkan database kosong, terapkan `database/qc_schema.sql`, lalu `database/sample_data.sql` **sekali saja**. Penyisipan nomor seri mengabaikan konflik, tetapi penyisipan hasil uji tidak demikian. Jangan gunakan `migrate:fresh` untuk menyiapkan tabel QC (`database/sample_data.sql:1–22`; `README.md:23–29,46`). Siapkan koneksi Laravel secara privat sebelum membuka form. README melaporkan pemuatan SQL pernah diuji; instalasi Laravel dari awal belum teruji. Tidak ada instalasi atau pengujian ulang dalam penyusunan dokumen ini (`README.md:25–29`).

## Empat kasus pengujian

Pilih unit terdaftar untuk tiap kasus. Tabel membedakan nilai di luar rentang QC (tetap disimpan) dari input tidak valid (tidak disimpan). Hasil berikut dilaporkan di `README.md:31–38`, bukan hasil eksekusi baru; dasar perilaku: `resources/views/hasil-uji.blade.php:10–14`, `app/Http/Controllers/HasilUjiController.php:17–29`, `database/qc_schema.sql:41–46`.

| Tegangan | Hasil yang diperiksa |
|---|---|
| 215 V | Satu baris baru, LULUS pada batas bawah. |
| 225 V | Satu baris baru, LULUS pada batas atas. |
| 226 V | Satu baris baru, GAGAL karena melebihi batas atas. |
| Kosong | Browser mewajibkan isian; server juga menolak nilai kosong sebelum insert. Tidak ada baris baru. |

## Rekonsiliasi data simulasi (hitung statis)

| Nomor seri | Nilai LULUS (V) | Nilai GAGAL (V) | Jumlah uji |
|---|---|---|---:|
| TRF-001 | 220, 222, 225 | 235 | 4 |
| TRF-002 | 218, 215 | 226 | 3 |

Hasil: **7 pengujian, 2 unit unik, 5 LULUS, 2 GAGAL**. Perhitungan memakai tujuh tuple dan aturan inklusif, bukan kueri ke database aktif (`database/sample_data.sql:5–21`; `database/qc_schema.sql:41–45`). Handoff awal mencatat **3 pengujian, 1 unit** dan menyebut empat kasus sebagai usulan; cakupannya berbeda dari sampel lengkap dan laporan pengujian di README (`docs/handoff-mini-mes-qc-2026-12-21.md:13–19,30–32`; `README.md:27–38`).

## Power BI dan bukti visual

Power BI Desktop memakai mode Import dari `public.riwayat_qc`. Setelah kiriman baru, pilih **Home → Refresh**. `Total Pengujian` menghitung baris (`COUNTROWS`); `Unit Diuji` menghitung nomor seri berbeda (`DISTINCTCOUNT`). Pada demo awal, memilih batang GAGAL menyaring tabel riwayat. PDF adalah ekspor manual, bukan tampilan langsung (`docs/handoff-mini-mes-qc-2026-12-21.md:8–9,19,27–28`).

Artefak: [PDF dashboard](laporan/Dashboard_QC_Trafo.pdf). Kesesuaian PDF dengan tata letak terakhir dan tujuh baris sampel belum diverifikasi (`docs/handoff-mini-mes-qc-2026-12-21.md:27–28`; `database/sample_data.sql:13–19`).





## Pengembangan lanjutan — belum dikerjakan

- Tambahkan identitas operator agar setiap hasil uji dapat ditelusuri ke pencatatnya.
- Buat laporan per nomor seri agar seluruh pengujian satu unit dapat ditinjau bersama.

Keduanya adalah usulan, bukan fitur yang tersedia (`README.md:40–45`; `docs/handoff-mini-mes-qc-2026-12-21.md:30–32`).

## Batasan

Hanya satu jenis uji; identitas operator dan laporan per nomor seri belum tersedia. Pesan validasi dilaporkan masih memakai bahasa Inggris (`README.md:40–46`).
