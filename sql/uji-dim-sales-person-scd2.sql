-- uji-dim-sales-person-scd2.sql | MySQL/MariaDB | Kelompok 7 | Penjualan Reseller
--
-- Dijalankan di database SUMBER (adventureworks2), bukan di DW. Hanya membaca: tabel v_sales_person adalah
-- TEMPORARY (hilang saat sesi ditutup), jadi isi database sumber tidak berubah.
--
-- Tujuan: membuktikan bahwa dim_sales_person (SCD tipe 2 pada wilayah_tugas) bisa dibangun dari riwayat wilayah
-- di sumber, dan bahwa aturan "periode terakhir tiap orang berlaku sampai 9999-12-31" (docs/mapping.md bagian 1.3)
-- memang diperlukan: tanpa aturan itu 31 pesanan (1.070 baris fakta) tidak menemukan versi sales person.
-- Query bagian 1 sama dengan query Table input untuk dim_sales_person.
--
-- Jalankan dari atas ke bawah di satu sesi (phpMyAdmin tab SQL, HeidiSQL, atau DBeaver Alt+X).

SET time_zone = '+05:30';

-- 1. Bangun semua versi sales person ---------------------------------------------
-- sampai_asli  = tanggal tutup menurut sumber (kosong dianggap 9999-12-31)
-- berlaku_sampai = tanggal tutup yang dipakai dimensi (periode terakhir tiap orang diperpanjang ke 9999-12-31)
-- Tiga manajer tidak punya riwayat wilayah: satu versi, wilayah "Tidak ada wilayah", berlaku sejak 1900-01-01.
DROP TEMPORARY TABLE IF EXISTS v_sales_person;
CREATE TEMPORARY TABLE v_sales_person AS
SELECT sp.BusinessEntityID                             AS sales_person_id,
       CONCAT(pe.FirstName, ' ', pe.LastName)          AS nama_sales_person,
       COALESCE(t.Name, 'Tidak ada wilayah')           AS wilayah_tugas,
       COALESCE(DATE(h.StartDate), DATE('1900-01-01')) AS berlaku_mulai,
       COALESCE(DATE(h.EndDate), DATE('9999-12-31'))   AS sampai_asli,
       CASE WHEN h.StartDate IS NULL OR h.EndDate IS NULL
              OR h.StartDate = (SELECT MAX(z.StartDate) FROM sales_salesterritoryhistory z
                                WHERE z.BusinessEntityID = h.BusinessEntityID)
            THEN DATE('9999-12-31') ELSE DATE(h.EndDate) END AS berlaku_sampai
FROM sales_salesperson sp
JOIN person_person pe                       ON pe.BusinessEntityID = sp.BusinessEntityID
LEFT JOIN sales_salesterritoryhistory h     ON h.BusinessEntityID  = sp.BusinessEntityID
LEFT JOIN sales_salesterritory t            ON t.TerritoryID       = h.TerritoryID;

-- 2. Jumlah versi. Harus: 20 baris untuk 17 orang.
SELECT COUNT(*) AS jumlah_versi, COUNT(DISTINCT sales_person_id) AS jumlah_orang FROM v_sales_person;

-- 3. Orang yang punya lebih dari satu versi. Harus 3 baris: 275, 277, 282, masing-masing 2 versi.
SELECT sales_person_id, nama_sales_person, COUNT(*) AS versi
FROM v_sales_person
GROUP BY sales_person_id, nama_sales_person
HAVING COUNT(*) > 1
ORDER BY sales_person_id;

-- 4. Pesanan José Saraiva (282) per versi. Harus: Canada 100 pesanan, United Kingdom 171 pesanan.
SELECT v.wilayah_tugas, v.berlaku_mulai, v.berlaku_sampai, COUNT(DISTINCT h.SalesOrderID) AS pesanan
FROM sales_salesorderheader h
JOIN v_sales_person v ON v.sales_person_id = h.SalesPersonID
                     AND DATE(h.OrderDate) BETWEEN v.berlaku_mulai AND v.berlaku_sampai
WHERE h.OnlineOrderFlag = 0 AND h.SalesPersonID = 282
GROUP BY v.wilayah_tugas, v.berlaku_mulai, v.berlaku_sampai
ORDER BY v.berlaku_mulai;

-- 5. Kenapa periode terakhir harus diperpanjang. Satu baris fakta = satu baris detail pesanan reseller.
-- Harus: tanpa perpanjangan 1.070 baris (31 pesanan, semuanya sales person 280) tidak menemukan versi;
-- dengan perpanjangan 0 baris tidak menemukan versi dan 0 baris menemukan lebih dari satu versi.
SELECT
  SUM(x.cocok_asli = 0)  AS baris_tanpa_versi_sebelum_perpanjangan,
  COUNT(DISTINCT CASE WHEN x.cocok_asli = 0 THEN x.SalesOrderID END) AS pesanan_tanpa_versi_sebelum,
  MIN(CASE WHEN x.cocok_asli = 0 THEN x.SalesPersonID END) AS sales_person_pertama_tanpa_versi,
  MAX(CASE WHEN x.cocok_asli = 0 THEN x.SalesPersonID END) AS sales_person_terakhir_tanpa_versi,
  SUM(x.cocok_baru = 0)  AS baris_tanpa_versi_sesudah_perpanjangan,
  SUM(x.cocok_baru > 1)  AS baris_lebih_dari_satu_versi,
  COUNT(*)               AS jumlah_baris_fakta
FROM (
  SELECT h.SalesOrderID, h.SalesPersonID,
         (SELECT COUNT(*) FROM v_sales_person v
           WHERE v.sales_person_id = h.SalesPersonID
             AND DATE(h.OrderDate) BETWEEN v.berlaku_mulai AND v.sampai_asli)     AS cocok_asli,
         (SELECT COUNT(*) FROM v_sales_person v
           WHERE v.sales_person_id = h.SalesPersonID
             AND DATE(h.OrderDate) BETWEEN v.berlaku_mulai AND v.berlaku_sampai)  AS cocok_baru
  FROM sales_salesorderheader h
  JOIN sales_salesorderdetail d ON d.SalesOrderID = h.SalesOrderID
  WHERE h.OnlineOrderFlag = 0
) x;

-- 6. Pamela Ansman-Wolfe (280): satu periode Northwest yang ditutup 2012-09-29 di sumber.
-- Harus: 64 pesanan sampai tanggal tutup dan 31 pesanan sesudahnya.
SELECT SUM(DATE(h.OrderDate) <= v.sampai_asli) AS pesanan_sebelum_tutup,
       SUM(DATE(h.OrderDate) >  v.sampai_asli) AS pesanan_sesudah_tutup,
       MAX(v.sampai_asli)                      AS tanggal_tutup_di_sumber
FROM sales_salesorderheader h
JOIN v_sales_person v ON v.sales_person_id = h.SalesPersonID
WHERE h.OnlineOrderFlag = 0 AND h.SalesPersonID = 280;
