-- Data contoh (simulasi) untuk demo Mini MES QC Trafo.
-- Jalankan SEKALI pada database kosong, setelah qc_schema.sql.
-- Waktu uji di bawah hanya contoh.

INSERT INTO public.trafo (nomor_seri)
VALUES ('TRF-001'), ('TRF-002')
ON CONFLICT (nomor_seri) DO NOTHING;

INSERT INTO public.hasil_uji
    (trafo_id, waktu_uji, jenis_uji, satuan, nilai_ukur, batas_min, batas_max)
SELECT t.id, v.waktu, 'Tegangan keluaran (simulasi)', 'V', v.nilai, 215, 225
FROM (VALUES
    ('TRF-001', '2026-12-21 15:15:49+07'::timestamptz, 235),
    ('TRF-001', '2026-12-21 15:16:19+07'::timestamptz, 220),
    ('TRF-001', '2026-12-21 16:39:37+07'::timestamptz, 222),
    ('TRF-002', '2026-12-21 18:00:48+07'::timestamptz, 218),
    ('TRF-002', '2026-12-21 18:02:30+07'::timestamptz, 215),
    ('TRF-001', '2026-12-21 18:03:44+07'::timestamptz, 225),
    ('TRF-002', '2026-12-21 18:05:01+07'::timestamptz, 226)
) AS v(nomor_seri, waktu, nilai)
JOIN public.trafo t ON t.nomor_seri = v.nomor_seri
ORDER BY v.waktu;