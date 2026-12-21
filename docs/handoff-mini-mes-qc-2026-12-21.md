# Handoff untuk Claude — Mini MES QC Trafo

**Status per 21 Desember 2026:** demo lokal berhasil diuji dari form Laravel sampai laporan Power BI. Tujuannya: operator memilih nomor seri, memasukkan hasil uji, lalu melihat riwayat tanpa menimpa hasil sebelumnya. Ini proyek mini MES QC, terpisah dari proyek monitoring sensor trafo. Semua nilai dan batas di bawah adalah simulasi, bukan standar penerimaan pabrik.

## Alur yang sudah berjalan

1. Operator membuka `http://127.0.0.1:8000/hasil-uji`, memilih unit yang sudah terdaftar, dan mengisi tegangan dalam volt.
2. Laravel memvalidasi unit dan nilai, lalu menambah satu baris ke PostgreSQL. Operator tidak memilih status. PostgreSQL memberi `LULUS` bila nilai berada dalam rentang 215–225 V (inklusif); di luar rentang itu `GAGAL`.
3. Power BI Desktop mengimpor view `public.riwayat_qc`. Setelah input baru, pengguna memilih **Home → Refresh**. PDF adalah hasil ekspor manual, bukan laporan real-time atau terjadwal.

## Bukti demo

| ID uji | Nomor seri | Nilai | Status | Cara input |
|---:|---|---:|---|---|
| 1 | TRF-001 | 235 V | GAGAL | SQL di pgAdmin |
| 2 | TRF-001 | 220 V | LULUS | SQL di pgAdmin |
| 3 | TRF-001 | 222 V | LULUS | Form Laravel |

Setelah refresh, baris ketiga muncul di dashboard dan dua baris sebelumnya tetap ada. Kartu menampilkan **3 pengujian, 1 unit unik**. Grafik menunjukkan **2 pengujian lulus, 1 gagal**. Klik batang GAGAL menyaring tabel ke hasil 235 V. Jadi 2 dari 3 pengujian lulus, tetapi satu-satunya unit **tidak lulus pada uji pertama**. Jangan menyebutnya dua unit lulus.

## Peta teknis

- Windows; proyek di `D:\qc-trafo-app`. Laravel Framework 12.77.0, PHP 8.2.12 (XAMPP CLI), driver `pdo_pgsql`. Jalankan `php artisan serve` dari folder proyek.
- `routes/web.php`: `GET /hasil-uji` untuk form dan `POST /hasil-uji` untuk menyimpan. `app/Http/Controllers/HasilUjiController.php`: metode `create` dan `store`. `resources/views/hasil-uji.blade.php`: form Blade dengan CSRF. Saat ini baru satu jenis uji, **Tegangan keluaran (simulasi)**.
- PostgreSQL 18 di `localhost:5432`, database `qc_trafo`. `public.trafo` menyimpan ID dan nomor seri unik. `public.hasil_uji` menyimpan ID uji, referensi unit, waktu, jenis uji, nilai, satuan, batas minimum/maksimum, dan status otomatis. `public.riwayat_qc` menggabungkan unit dengan riwayat uji.
- Akun dipisahkan: `postgres` untuk administrasi, `qc_app` untuk Laravel (baca unit dan tambah hasil), `qc_reader` untuk Power BI (baca view). Jangan meminta password, membagikan `.env`, atau mengganti aplikasi menjadi superuser. Tabel QC sudah ada; jangan menjalankan `migrate:fresh`. Migrasi bawaan Laravel saat instalasi berjalan di SQLite, bukan pada tabel QC PostgreSQL.
- Laporan `Dashboard_QC_Trafo.pbix` memakai mode Import. Measure: `Total Pengujian = COUNTROWS('public riwayat_qc')` dan `Unit Diuji = DISTINCTCOUNT('public riwayat_qc'[nomor_seri])`. Tabel memuat waktu uji lengkap, bukan date hierarchy.
- Ekspor PDF awal sudah berhasil dibuka. Layout kemudian ditata ulang dan diberi judul **Laporan QC Trafo — Data Simulasi**; penyimpanan salinan PDF versi layout terakhir belum dikonfirmasi.

## Titik lanjut

Prioritas yang disarankan: jadikan demo mudah direproduksi. Dokumentasikan skema dan data contoh tanpa kredensial, lalu uji unit kedua agar perbedaan jumlah pengujian dan unit unik terlihat. Verifikasi batas 215 dan 225 V lulus, nilai di luar batas gagal, dan input kosong ditolak tanpa menambah baris. Ini usulan pengujian, bukan hasil yang sudah diverifikasi. Untuk pengembangan berikutnya, pertimbangkan laporan per nomor seri dan identitas operator; jangan mengasumsikan keduanya sudah tersedia.

**Cara mendampingi:** pengguna memakai antarmuka aplikasi berbahasa Inggris dan ingin panduan berbahasa Indonesia. Berikan satu langkah konkret per giliran, berikut tanda berhasilnya. Jangan mulai ulang dari instalasi atau mengganti tabel yang sudah dipakai dashboard.
