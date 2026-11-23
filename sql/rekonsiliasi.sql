-- rekonsiliasi.sql | MySQL/MariaDB | Kelompok 7 | Penjualan Reseller | Pertemuan 12 (ETL Pentaho)
--
-- Dijalankan di database DW (dw_kelompok_7) SETELAH etl/job_utama.kjb selesai. Hanya membaca.
-- Bagian A memakai database sumber lewat awalan adventureworks2. (keduanya ada di satu server XAMPP).
-- Jalankan SEMUA bagian setelah jalan ke-1, simpan hasilnya, lalu jalankan job lagi (jalan ke-2) dan jalankan
-- semua bagian sekali lagi. Angka bagian B sampai F harus sama persis di kedua jalan (fakta tidak menjadi dua kali lipat).
-- Satu perintah satu waktu di phpMyAdmin; di DBeaver pilih seluruh isi lalu Alt+X.
--
-- Toleransi uang: kolom fakta menyimpan 4 desimal, jadi jumlah uang di DW boleh berselisih di bawah USD 0,03
-- dari hitungan tanpa pembulatan (catatan pembulatan di docs/mapping.md bagian 5). Selisih lebih besar = periksa.
-- Kalau angka tidak cocok: jangan dipaksa cocok. Catat selisih dan penyebabnya di laporan.

-- A. Staging vs sumber: jumlah baris 22 tabel harus sama (tugas 1) ------------------------------------------
SELECT x.tabel_staging, x.baris_sumber, x.baris_staging, x.baris_staging - x.baris_sumber AS selisih,
       CASE WHEN x.baris_staging = x.baris_sumber THEN 'OK' ELSE 'PERIKSA' END AS status
FROM (
  SELECT 'stg_salesorderheader' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.sales_salesorderheader) AS baris_sumber, (SELECT COUNT(*) FROM stg_salesorderheader) AS baris_staging
  UNION ALL SELECT 'stg_salesorderdetail' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.sales_salesorderdetail) AS baris_sumber, (SELECT COUNT(*) FROM stg_salesorderdetail) AS baris_staging
  UNION ALL SELECT 'stg_customer' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.sales_customer) AS baris_sumber, (SELECT COUNT(*) FROM stg_customer) AS baris_staging
  UNION ALL SELECT 'stg_store' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.sales_store) AS baris_sumber, (SELECT COUNT(*) FROM stg_store) AS baris_staging
  UNION ALL SELECT 'stg_businessentityaddress' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.person_businessentityaddress) AS baris_sumber, (SELECT COUNT(*) FROM stg_businessentityaddress) AS baris_staging
  UNION ALL SELECT 'stg_address' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.person_address) AS baris_sumber, (SELECT COUNT(*) FROM stg_address) AS baris_staging
  UNION ALL SELECT 'stg_stateprovince' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.person_stateprovince) AS baris_sumber, (SELECT COUNT(*) FROM stg_stateprovince) AS baris_staging
  UNION ALL SELECT 'stg_countryregion' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.person_countryregion) AS baris_sumber, (SELECT COUNT(*) FROM stg_countryregion) AS baris_staging
  UNION ALL SELECT 'stg_salesperson' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.sales_salesperson) AS baris_sumber, (SELECT COUNT(*) FROM stg_salesperson) AS baris_staging
  UNION ALL SELECT 'stg_salesterritoryhistory' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.sales_salesterritoryhistory) AS baris_sumber, (SELECT COUNT(*) FROM stg_salesterritoryhistory) AS baris_staging
  UNION ALL SELECT 'stg_salesterritory' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.sales_salesterritory) AS baris_sumber, (SELECT COUNT(*) FROM stg_salesterritory) AS baris_staging
  UNION ALL SELECT 'stg_person' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.person_person) AS baris_sumber, (SELECT COUNT(*) FROM stg_person) AS baris_staging
  UNION ALL SELECT 'stg_employee' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.humanresources_employee) AS baris_sumber, (SELECT COUNT(*) FROM stg_employee) AS baris_staging
  UNION ALL SELECT 'stg_product' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.production_product) AS baris_sumber, (SELECT COUNT(*) FROM stg_product) AS baris_staging
  UNION ALL SELECT 'stg_productsubcategory' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.production_productsubcategory) AS baris_sumber, (SELECT COUNT(*) FROM stg_productsubcategory) AS baris_staging
  UNION ALL SELECT 'stg_productcategory' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.production_productcategory) AS baris_sumber, (SELECT COUNT(*) FROM stg_productcategory) AS baris_staging
  UNION ALL SELECT 'stg_productcosthistory' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.production_productcosthistory) AS baris_sumber, (SELECT COUNT(*) FROM stg_productcosthistory) AS baris_staging
  UNION ALL SELECT 'stg_productlistpricehistory' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.production_productlistpricehistory) AS baris_sumber, (SELECT COUNT(*) FROM stg_productlistpricehistory) AS baris_staging
  UNION ALL SELECT 'stg_specialoffer' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.sales_specialoffer) AS baris_sumber, (SELECT COUNT(*) FROM stg_specialoffer) AS baris_staging
  UNION ALL SELECT 'stg_currencyrate' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.sales_currencyrate) AS baris_sumber, (SELECT COUNT(*) FROM stg_currencyrate) AS baris_staging
  UNION ALL SELECT 'stg_currency' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.sales_currency) AS baris_sumber, (SELECT COUNT(*) FROM stg_currency) AS baris_staging
  UNION ALL SELECT 'stg_shipmethod' AS tabel_staging, (SELECT COUNT(*) FROM adventureworks2.purchasing_shipmethod) AS baris_sumber, (SELECT COUNT(*) FROM stg_shipmethod) AS baris_staging
) x
ORDER BY x.tabel_staging;

-- B. Fakta vs staging dan vs angka acuan dokumen (docs/mapping.md bagian 5) -------------------------------------
-- nilai_pembanding_stg dihitung ulang dari tabel staging tanpa pembulatan; angka_acuan dari dokumen mapping.
SELECT c.pemeriksaan, c.nilai_dw, c.nilai_pembanding_stg, c.angka_acuan,
       ROUND(c.nilai_dw - c.nilai_pembanding_stg, 4) AS selisih_vs_stg,
       CASE WHEN ABS(c.nilai_dw - c.nilai_pembanding_stg) < c.batas THEN 'OK' ELSE 'PERIKSA' END AS status_vs_stg,
       CASE WHEN ABS(c.nilai_dw - c.angka_acuan) < c.batas THEN 'OK' ELSE 'PERIKSA' END AS status_vs_acuan
FROM (
  SELECT 'Jumlah baris fakta' AS pemeriksaan,
         (SELECT COUNT(*) FROM fact_penjualan_reseller) AS nilai_dw,
         (SELECT COUNT(*) FROM stg_salesorderheader h JOIN stg_salesorderdetail d ON d.SalesOrderID = h.SalesOrderID WHERE h.OnlineOrderFlag = 0) AS nilai_pembanding_stg,
         60919 AS angka_acuan, 0.5 AS batas
  UNION ALL
  SELECT 'Jumlah pesanan berbeda',
         (SELECT COUNT(DISTINCT nomor_pesanan) FROM fact_penjualan_reseller),
         (SELECT COUNT(*) FROM stg_salesorderheader h WHERE h.OnlineOrderFlag = 0 AND EXISTS (SELECT 1 FROM stg_salesorderdetail d WHERE d.SalesOrderID = h.SalesOrderID)),
         3806, 0.5
  UNION ALL
  SELECT 'Total jumlah unit',
         (SELECT SUM(jumlah_unit) FROM fact_penjualan_reseller),
         (SELECT SUM(d.OrderQty) FROM stg_salesorderheader h JOIN stg_salesorderdetail d ON d.SalesOrderID = h.SalesOrderID WHERE h.OnlineOrderFlag = 0),
         214516, 0.5
  UNION ALL
  SELECT 'Total nilai penjualan (USD)',
         (SELECT SUM(nilai_penjualan) FROM fact_penjualan_reseller),
         (SELECT SUM(d.OrderQty * d.UnitPrice * (1 - d.UnitPriceDiscount)) FROM stg_salesorderheader h JOIN stg_salesorderdetail d ON d.SalesOrderID = h.SalesOrderID WHERE h.OnlineOrderFlag = 0),
         80487704.18, 0.03
  UNION ALL
  SELECT 'Total nilai diskon (USD)',
         (SELECT SUM(nilai_diskon) FROM fact_penjualan_reseller),
         (SELECT SUM(d.OrderQty * d.UnitPrice * d.UnitPriceDiscount) FROM stg_salesorderheader h JOIN stg_salesorderdetail d ON d.SalesOrderID = h.SalesOrderID WHERE h.OnlineOrderFlag = 0),
         527507.91, 0.03
  UNION ALL
  SELECT 'Margin kotor (nilai penjualan - total biaya produk, USD)',
         (SELECT SUM(nilai_penjualan) - SUM(total_biaya_produk) FROM fact_penjualan_reseller),
         (SELECT SUM(d.OrderQty * d.UnitPrice * (1 - d.UnitPriceDiscount)) - SUM(d.OrderQty * v.biaya_standar)
            FROM stg_salesorderheader h
            JOIN stg_salesorderdetail d ON d.SalesOrderID = h.SalesOrderID
            JOIN dim_produk v ON v.produk_id = d.ProductID AND DATE(h.OrderDate) BETWEEN v.berlaku_mulai AND v.berlaku_sampai
           WHERE h.OnlineOrderFlag = 0),
         476896.95, 0.03
) c;

-- C. Baris fakta yang memakai key -1 (tidak ketemu di dimensi). Semua harus 0. -------------------------------------
SELECT SUM(produk_key = -1)              AS produk,
       SUM(reseller_key = -1)            AS reseller,
       SUM(sales_person_key = -1)        AS sales_person,
       SUM(promosi_key = -1)             AS promosi,
       SUM(wilayah_key = -1)             AS wilayah,
       SUM(mata_uang_key = -1)           AS mata_uang,
       SUM(metode_key = -1)              AS metode_kirim,
       SUM(tanggal_pesan_key = -1)       AS tanggal_pesan,
       SUM(tanggal_jatuh_tempo_key = -1) AS tanggal_jatuh_tempo,
       SUM(tanggal_kirim_key = -1)       AS tanggal_kirim
FROM fact_penjualan_reseller;

-- D. Jumlah baris dimensi: harus sama dengan hitungan dari staging + 1 (baris -1) --------------------------------
SELECT d.dimensi, d.baris_dw, d.baris_dari_staging + 1 AS harapan, CASE WHEN d.baris_dw = d.baris_dari_staging + 1 THEN 'OK' ELSE 'PERIKSA' END AS status
FROM (
  SELECT 'dim_produk' AS dimensi, (SELECT COUNT(*) FROM dim_produk) AS baris_dw,
         (SELECT COUNT(*) FROM stg_productcosthistory) + (SELECT COUNT(*) FROM stg_product WHERE ProductID NOT IN (SELECT ProductID FROM stg_productcosthistory)) AS baris_dari_staging
  UNION ALL SELECT 'dim_reseller',      (SELECT COUNT(*) FROM dim_reseller),      (SELECT COUNT(*) FROM stg_store)
  UNION ALL SELECT 'dim_sales_person',  (SELECT COUNT(*) FROM dim_sales_person),
         (SELECT COUNT(*) FROM stg_salesperson sp LEFT JOIN stg_salesterritoryhistory h ON h.BusinessEntityID = sp.BusinessEntityID)
  UNION ALL SELECT 'dim_promosi',       (SELECT COUNT(*) FROM dim_promosi),       (SELECT COUNT(*) FROM stg_specialoffer)
  UNION ALL SELECT 'dim_wilayah',       (SELECT COUNT(*) FROM dim_wilayah),       (SELECT COUNT(*) FROM stg_salesterritory)
  UNION ALL SELECT 'dim_mata_uang',     (SELECT COUNT(*) FROM dim_mata_uang),     (SELECT COUNT(*) FROM stg_currency)
  UNION ALL SELECT 'dim_metode_kirim',  (SELECT COUNT(*) FROM dim_metode_kirim),  (SELECT COUNT(*) FROM stg_shipmethod)
) d;

-- E. Bukti SCD tipe 2 (tugas 3): produk dan sales person dengan lebih dari satu versi ----------------------------
SELECT 'dim_produk' AS dimensi, COUNT(*) AS jumlah_entitas_banyak_versi FROM (
  SELECT produk_id FROM dim_produk WHERE produk_key <> -1 GROUP BY produk_id HAVING COUNT(*) > 1) x
UNION ALL
SELECT 'dim_sales_person', COUNT(*) FROM (
  SELECT sales_person_id FROM dim_sales_person WHERE sales_person_key <> -1 GROUP BY sales_person_id HAVING COUNT(*) > 1) y;
-- Contoh satu produk dengan tiga versi (Sport-100 Helmet, Red). Harus 3 baris dengan biaya_standar berbeda.
SELECT produk_id, nama_produk, berlaku_mulai, berlaku_sampai, biaya_standar, harga_jual, is_current
FROM dim_produk WHERE produk_id = 707 ORDER BY berlaku_mulai;
-- Contoh satu sales person yang pindah wilayah (Jose Saraiva, id 282). Harus 2 baris.
SELECT sales_person_id, nama_sales_person, wilayah_tugas, berlaku_mulai, berlaku_sampai, is_current
FROM dim_sales_person WHERE sales_person_id = 282 ORDER BY berlaku_mulai;

-- F. Sidik jari untuk membandingkan jalan ke-1 dan ke-2 (tugas 6) ---------------------------------------------------
-- Memakai kunci asli (bukan nomor surrogate key), jadi tidak terpengaruh nomor urut AUTO_INCREMENT. Harus sama persis di kedua jalan.
SELECT COUNT(*) AS baris_fakta,
       CAST(SUM(f.nilai_penjualan) AS DECIMAL(18,4)) AS nilai_penjualan,
       SUM(CRC32(CONCAT_WS('|', f.nomor_pesanan, f.nomor_baris_pesanan, p.produk_id, p.berlaku_mulai, r.reseller_id,
                           sp.sales_person_id, sp.berlaku_mulai, pr.promosi_id, w.wilayah_id, mu.kode_mata_uang, mk.metode_id,
                           f.nilai_penjualan, f.total_biaya_produk))) AS sidik_jari
FROM fact_penjualan_reseller f
JOIN dim_produk       p  ON p.produk_key = f.produk_key
JOIN dim_reseller     r  ON r.reseller_key = f.reseller_key
JOIN dim_sales_person sp ON sp.sales_person_key = f.sales_person_key
JOIN dim_promosi      pr ON pr.promosi_key = f.promosi_key
JOIN dim_wilayah      w  ON w.wilayah_key = f.wilayah_key
JOIN dim_mata_uang    mu ON mu.mata_uang_key = f.mata_uang_key
JOIN dim_metode_kirim mk ON mk.metode_key = f.metode_key;
