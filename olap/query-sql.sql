-- query-sql.sql | SQL pembanding untuk olap/query.mdx | Kelompok 7 | Pertemuan 13
--
-- Dijalankan di database DW (dw_kelompok_7) di phpMyAdmin atau DBeaver, SESUDAH job_utama.kjb selesai. Hanya membaca.
-- Satu query satu waktu. Nomor sama dengan nomor di olap/query.mdx. Tiap hasil SQL dibandingkan dengan hasil MDX
-- pasangannya: angka sama = cube benar. Selisih di bawah 0,01 per sel hanya pembulatan tampilan (format 2 desimal).
--
-- Margin kotor = nilai_penjualan - total_biaya_produk (tidak ada kolomnya di fakta, sama seperti di cube).
-- Mondrian menampilkan anggota yang sama dengan hasil GROUP BY di sini, hanya letak baris dan kolomnya berbeda
-- (MDX memutar satu dimensi menjadi kolom, SQL menaruhnya di baris).

-- P1. Nilai penjualan per tahun, kuartal, dan kategori. MDX: kuartal di baris, kategori di kolom.
SELECT t.tahun, t.kuartal, p.kategori, SUM(f.nilai_penjualan) AS nilai_penjualan
FROM fact_penjualan_reseller f
JOIN dim_tanggal t ON t.tanggal_key = f.tanggal_pesan_key
JOIN dim_produk  p ON p.produk_key  = f.produk_key
GROUP BY t.tahun, t.kuartal, p.kategori
ORDER BY t.tahun, t.kuartal, p.kategori;

-- P2. Sepuluh sales person terbesar pada 2012, dikelompokkan per versi (wilayah_tugas + sales_person_id). Ini pasangan
-- MDX P2: level Sales Person di cube ada di bawah Wilayah Tugas, jadi orang yang pindah wilayah muncul dua kali.
SELECT sp.wilayah_tugas, sp.sales_person_id, sp.nama_sales_person,
       SUM(f.nilai_penjualan)                            AS nilai_penjualan,
       SUM(f.nilai_penjualan - f.total_biaya_produk)     AS margin_kotor,
       COUNT(DISTINCT f.nomor_pesanan)                   AS jumlah_pesanan
FROM fact_penjualan_reseller f
JOIN dim_sales_person sp ON sp.sales_person_key = f.sales_person_key
JOIN dim_tanggal       t ON t.tanggal_key       = f.tanggal_pesan_key
WHERE t.tahun = 2012
GROUP BY sp.wilayah_tugas, sp.sales_person_id, sp.nama_sales_person
ORDER BY nilai_penjualan DESC
LIMIT 10;

-- P2-orang. Acuan kebenaran bisnis, BUKAN pasangan MDX: sepuluh sales person terbesar pada 2012 dengan satu baris
-- per orang (sales_person_id). Selisihnya dengan P2 menunjukkan batasan hierarki, dicatat sebagai kendala di laporan.
SELECT sp.sales_person_id, sp.nama_sales_person,
       SUM(f.nilai_penjualan)                            AS nilai_penjualan,
       SUM(f.nilai_penjualan - f.total_biaya_produk)     AS margin_kotor,
       COUNT(DISTINCT f.nomor_pesanan)                   AS jumlah_pesanan
FROM fact_penjualan_reseller f
JOIN dim_sales_person sp ON sp.sales_person_key = f.sales_person_key
JOIN dim_tanggal       t ON t.tanggal_key       = f.tanggal_pesan_key
WHERE t.tahun = 2012
GROUP BY sp.sales_person_id, sp.nama_sales_person
ORDER BY nilai_penjualan DESC
LIMIT 10;

-- P3. Nilai penjualan dan unit per wilayah per tahun. MDX: tahun x measure di kolom, wilayah di baris.
SELECT w.grup_wilayah, w.nama_wilayah, t.tahun,
       SUM(f.nilai_penjualan) AS nilai_penjualan, SUM(f.jumlah_unit) AS jumlah_unit
FROM fact_penjualan_reseller f
JOIN dim_wilayah w ON w.wilayah_key = f.wilayah_key
JOIN dim_tanggal t ON t.tanggal_key = f.tanggal_pesan_key
GROUP BY w.grup_wilayah, w.nama_wilayah, t.tahun
ORDER BY w.nama_wilayah, t.tahun;

-- P4. Nilai diskon dan unit per jenis promosi per kategori produk. MDX: kategori x measure di kolom.
SELECT pr.jenis_promosi, p.kategori,
       SUM(f.nilai_diskon) AS nilai_diskon, SUM(f.jumlah_unit) AS jumlah_unit
FROM fact_penjualan_reseller f
JOIN dim_promosi pr ON pr.promosi_key = f.promosi_key
JOIN dim_produk  p  ON p.produk_key   = f.produk_key
GROUP BY pr.jenis_promosi, p.kategori
ORDER BY pr.jenis_promosi, p.kategori;

-- P5 bagian 1. Margin kotor per tahun.
SELECT t.tahun,
       SUM(f.nilai_penjualan)                                              AS nilai_penjualan,
       SUM(f.total_biaya_produk)                                           AS total_biaya_produk,
       SUM(f.nilai_penjualan - f.total_biaya_produk)                       AS margin_kotor,
       SUM(f.nilai_penjualan - f.total_biaya_produk) / SUM(f.nilai_penjualan) AS persentase_margin
FROM fact_penjualan_reseller f
JOIN dim_tanggal t ON t.tanggal_key = f.tanggal_pesan_key
GROUP BY t.tahun
ORDER BY t.tahun;

-- P5 bagian 2. Sepuluh produk dengan total margin kotor paling negatif. Dikelompokkan per produk_id,
-- jadi semua versi biaya satu produk dijumlahkan (sama seperti level Produk di cube).
SELECT p.produk_id, p.nama_produk,
       SUM(f.nilai_penjualan - f.total_biaya_produk) AS margin_kotor,
       COUNT(*)                                       AS jumlah_baris_pesanan
FROM fact_penjualan_reseller f
JOIN dim_produk p ON p.produk_key = f.produk_key
GROUP BY p.produk_id, p.nama_produk
HAVING SUM(f.nilai_penjualan - f.total_biaya_produk) < 0
ORDER BY margin_kotor ASC
LIMIT 10;

-- U1. Angka total. Harus sama dengan rekonsiliasi (laporan/pekan-13.md bagian 2).
SELECT SUM(nilai_penjualan)                                   AS nilai_penjualan,
       SUM(nilai_diskon)                                      AS nilai_diskon,
       SUM(nilai_penjualan - total_biaya_produk)              AS margin_kotor,
       SUM(nilai_penjualan - total_biaya_produk) / SUM(nilai_penjualan) AS persentase_margin,
       COUNT(DISTINCT nomor_pesanan)                          AS jumlah_pesanan,
       SUM(jumlah_unit)                                       AS jumlah_unit,
       COUNT(*)                                               AS jumlah_baris_pesanan
FROM fact_penjualan_reseller;

-- U2. Produk 707 (tiga versi di dim_produk) dijumlahkan menjadi satu baris.
SELECT p.produk_id, p.nama_produk,
       SUM(f.nilai_penjualan) AS nilai_penjualan, SUM(f.jumlah_unit) AS jumlah_unit, COUNT(*) AS jumlah_baris_pesanan
FROM fact_penjualan_reseller f
JOIN dim_produk p ON p.produk_key = f.produk_key
WHERE p.produk_id = 707
GROUP BY p.produk_id, p.nama_produk;

-- U3. Batasan hierarki pada 2012: dikelompokkan per versi (wilayah_tugas + sales_person_id) seperti level
-- Wilayah Tugas -> Sales Person di cube. Tiga orang muncul dua kali. Urutan baris sama dengan MDX U3.
SELECT sp.wilayah_tugas, sp.sales_person_id, sp.nama_sales_person, SUM(f.nilai_penjualan) AS nilai_penjualan
FROM fact_penjualan_reseller f
JOIN dim_sales_person sp ON sp.sales_person_key = f.sales_person_key
JOIN dim_tanggal       t ON t.tanggal_key       = f.tanggal_pesan_key
WHERE t.tahun = 2012
GROUP BY sp.wilayah_tugas, sp.sales_person_id, sp.nama_sales_person
ORDER BY sp.wilayah_tugas, sp.sales_person_id;
