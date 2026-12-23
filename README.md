# Mini MES QC Trafo (Simulasi)

Demo kecil sistem pencatatan hasil uji kualitas (QC) trafo: operator memilih nomor seri, memasukkan hasil uji, lalu melihat riwayatnya di dashboard tanpa menimpa hasil sebelumnya. **Semua nilai dan batas adalah simulasi**, bukan standar penerimaan pabrik.

![Dashboard Power BI untuk hasil uji kualitas trafo simulasi](docs/dashboard-qc.png)

Pratinjau dari [laporan PDF](docs/laporan/Dashboard_QC_Trafo.pdf), bukan tampilan data langsung.

## Alur

1. Operator membuka `/hasil-uji`, memilih unit yang sudah terdaftar, dan mengisi tegangan (V).
2. Laravel memvalidasi input lalu **menambah** satu baris ke PostgreSQL. Operator tidak memilih status: kolom `status` dihitung otomatis oleh database (LULUS bila nilai 215–225 V, inklusif; di luar itu GAGAL).
3. Power BI Desktop mengimpor view `public.riwayat_qc`. Setelah input baru, pilih **Home → Refresh**.

## Teknologi

Laravel 12 (PHP 8.2), PostgreSQL 18, Power BI Desktop.

## Struktur data

- `trafo`: id dan nomor seri (unik).
- `hasil_uji`: referensi unit, waktu, jenis uji, nilai, satuan, batas min/maks, dan `status` (kolom generated).
- `riwayat_qc`: view yang menggabungkan unit dengan riwayat ujinya.

Skema ada di `database/qc_schema.sql` (tanpa data dan tanpa kredensial). Data contoh ada di `database/sample_data.sql`.

## Membuat ulang demo database

1. Buat database kosong, misalnya `qc_trafo`.
2. Jalankan `database/qc_schema.sql`, lalu `database/sample_data.sql` (sekali saja).
3. Hasil yang diharapkan: 7 pengujian, 2 unit unik, 5 LULUS, 2 GAGAL.

Langkah 1–3 sudah diuji pada database kosong. Konfigurasi aplikasi Laravel (`.env`) belum diuji dari instalasi baru; isi sendiri koneksi database di `.env` dan jangan membagikannya.

## Pengujian yang sudah dilakukan

| Input | Hasil |
|---|---|
| 215 V | LULUS |
| 225 V | LULUS |
| 226 V | GAGAL |
| Kosong | Ditolak (browser dan server), tidak menambah baris |

## Batasan

- Baru satu jenis uji: tegangan keluaran (simulasi).
- Belum ada identitas operator dan laporan per nomor seri.
- Pesan validasi masih bawaan Laravel (berbahasa Inggris).
- PDF laporan adalah ekspor manual, bukan laporan real-time atau terjadwal.
- Jangan menjalankan `migrate:fresh`; tabel QC dibuat dari skema SQL, bukan dari migrasi Laravel.

## Dokumentasi

- [Panduan teknis dan bukti](docs/DOKUMENTASI.md) membedakan data simulasi dari standar pabrik (`database/sample_data.sql:1–3`; `README.md:3`).
- Form Laravel mencatat satu hasil per kiriman yang valid (`app/Http/Controllers/HasilUjiController.php:15–29`).
- PostgreSQL menghitung status; Power BI membaca riwayat melalui view (`database/qc_schema.sql:41–46,81–92`; `docs/handoff-mini-mes-qc-2026-12-21.md:8–9`).
- Hitung statis: 7 pengujian, 2 unit unik, 5 LULUS, 2 GAGAL (`database/sample_data.sql:5–21`; `database/qc_schema.sql:41–45`).
- Empat kasus uji terdokumentasi; instalasi Laravel dari awal belum teruji (`README.md:29–38`).