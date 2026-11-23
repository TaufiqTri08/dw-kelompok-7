-- t02_dimensi_queries.sql | Query Table input untuk etl/t02 sampai t08 (satu transformasi per dimensi)
--
-- Semua query jalan di koneksi DW (dw_kelompok_7) dan membaca tabel staging stg_*, bukan database sumber.
-- Kolom hasil diberi nama sama dengan kolom tabel dimensi; surrogate key (*_key) tidak ditulis karena AUTO_INCREMENT.
-- Hasil tiap query dipetakan ke tabel dimensi lewat Table output (Specify database fields = Ya).
-- ORDER BY dipasang supaya nomor surrogate key sama setiap kali ETL dijalankan.
-- Aturan NULL mengikuti docs/mapping.md bagian 1. Diuji: jumlah baris dan isi sama dengan hitungan dari staging (sql/rekonsiliasi.sql bagian D).

-- CATATAN: kolom berlaku_mulai dan berlaku_sampai dikirim sebagai teks (DATE_FORMAT). Pentaho menolak tanggal 9999-12-31 sebagai tipe Date
-- (Output: Column 'berlaku_sampai' cannot be null, diuji di Spoon 9.4); MariaDB mengubah teks itu kembali menjadi DATE saat disimpan.
-- ===== t02_dim_produk.ktr  ->  dim_produk  (SCD tipe 2 (biaya_standar, harga_jual). 606 baris untuk 504 produk.)
-- Kolom target: produk_id, nama_produk, nomor_produk, warna, subkategori, kategori, biaya_standar, harga_jual, berlaku_mulai, berlaku_sampai, is_current
SELECT v.produk_id, v.nama_produk, v.nomor_produk, v.warna, v.subkategori, v.kategori,
       v.biaya_standar, v.harga_jual,
       DATE_FORMAT(v.berlaku_mulai, '%Y-%m-%d') AS berlaku_mulai, DATE_FORMAT(v.berlaku_sampai, '%Y-%m-%d') AS berlaku_sampai,
       CASE WHEN v.berlaku_sampai = DATE('9999-12-31') THEN 1 ELSE 0 END AS is_current
FROM (
  -- Produk yang punya riwayat biaya dan harga: satu baris per periode (versi)
  SELECT p.ProductID AS produk_id, p.Name AS nama_produk, p.ProductNumber AS nomor_produk,
         COALESCE(p.Color, 'Tidak ada')           AS warna,
         COALESCE(sc.Name, 'Tanpa kategori')      AS subkategori,
         COALESCE(pc.Name, 'Tanpa kategori')      AS kategori,
         COALESCE(ch.StandardCost, 0)             AS biaya_standar,
         COALESCE(ph.ListPrice, 0)                AS harga_jual,
         DATE(ch.StartDate)                       AS berlaku_mulai,
         CASE WHEN ch.EndDate IS NULL
                OR ch.StartDate = (SELECT MAX(z.StartDate) FROM stg_productcosthistory z WHERE z.ProductID = ch.ProductID)
              THEN DATE('9999-12-31') ELSE DATE(ch.EndDate) END AS berlaku_sampai
  FROM stg_product p
  JOIN stg_productcosthistory      ch ON ch.ProductID = p.ProductID
  JOIN stg_productlistpricehistory ph ON ph.ProductID = ch.ProductID AND ph.StartDate = ch.StartDate
  LEFT JOIN stg_productsubcategory sc ON sc.ProductSubcategoryID = p.ProductSubcategoryID
  LEFT JOIN stg_productcategory    pc ON pc.ProductCategoryID = sc.ProductCategoryID
  UNION ALL
  -- Produk tanpa riwayat: satu versi dari tabel produk
  SELECT p.ProductID, p.Name, p.ProductNumber,
         COALESCE(p.Color, 'Tidak ada'), COALESCE(sc.Name, 'Tanpa kategori'), COALESCE(pc.Name, 'Tanpa kategori'),
         COALESCE(p.StandardCost, 0), COALESCE(p.ListPrice, 0), DATE(p.SellStartDate), DATE('9999-12-31')
  FROM stg_product p
  LEFT JOIN stg_productsubcategory sc ON sc.ProductSubcategoryID = p.ProductSubcategoryID
  LEFT JOIN stg_productcategory    pc ON pc.ProductCategoryID = sc.ProductCategoryID
  WHERE p.ProductID NOT IN (SELECT ProductID FROM stg_productcosthistory)
) v
ORDER BY v.produk_id, v.berlaku_mulai;

-- ===== t03_dim_reseller.ktr  ->  dim_reseller  (SCD tipe 1. 701 toko. tipe_bisnis, spesialisasi, tahun_buka, jumlah_karyawan dari teks XML Demographics.)
-- Kolom target: reseller_id, nama_reseller, tipe_bisnis, spesialisasi, tahun_buka, jumlah_karyawan, kota, provinsi, negara
SELECT s.BusinessEntityID AS reseller_id,
       s.Name AS nama_reseller,
       COALESCE(CASE s.tipe WHEN 'BM' THEN 'Value Added Reseller'
                            WHEN 'BS' THEN 'Specialty Bike Shop'
                            WHEN 'OS' THEN 'Warehouse' END, 'Tidak diketahui') AS tipe_bisnis,
       COALESCE(NULLIF(s.spesialisasi, ''), 'Tidak diketahui')                 AS spesialisasi,
       COALESCE(CAST(NULLIF(s.tahun, '') AS SIGNED), -1)                       AS tahun_buka,
       COALESCE(CAST(NULLIF(s.karyawan, '') AS SIGNED), -1)                    AS jumlah_karyawan,
       COALESCE(a.City, 'Tidak diketahui')                                     AS kota,
       COALESCE(sp.Name, 'Tidak diketahui')                                    AS provinsi,
       COALESCE(cr.Name, 'Tidak diketahui')                                    AS negara
FROM (
  -- Ambil empat nilai dari teks XML Demographics. Kalau tag tidak ada, hasilnya NULL (lalu diganti aturan NULL di atas).
  SELECT BusinessEntityID, Name,
         CASE WHEN LOCATE('<BusinessType>', Demographics) > 0
              THEN SUBSTRING_INDEX(SUBSTRING_INDEX(Demographics, '<BusinessType>', -1), '</BusinessType>', 1) END AS tipe,
         CASE WHEN LOCATE('<Specialty>', Demographics) > 0
              THEN SUBSTRING_INDEX(SUBSTRING_INDEX(Demographics, '<Specialty>', -1), '</Specialty>', 1) END AS spesialisasi,
         CASE WHEN LOCATE('<YearOpened>', Demographics) > 0
              THEN SUBSTRING_INDEX(SUBSTRING_INDEX(Demographics, '<YearOpened>', -1), '</YearOpened>', 1) END AS tahun,
         CASE WHEN LOCATE('<NumberEmployees>', Demographics) > 0
              THEN SUBSTRING_INDEX(SUBSTRING_INDEX(Demographics, '<NumberEmployees>', -1), '</NumberEmployees>', 1) END AS karyawan
  FROM stg_store
) s
LEFT JOIN stg_businessentityaddress bea ON bea.BusinessEntityID = s.BusinessEntityID AND bea.AddressTypeID = 3  -- 3 = Main Office
LEFT JOIN stg_address       a  ON a.AddressID = bea.AddressID
LEFT JOIN stg_stateprovince sp ON sp.StateProvinceID = a.StateProvinceID
LEFT JOIN stg_countryregion cr ON cr.CountryRegionCode = sp.CountryRegionCode
ORDER BY s.BusinessEntityID;

-- ===== t04_dim_sales_person.ktr  ->  dim_sales_person  (SCD tipe 2 (wilayah_tugas). 20 baris untuk 17 orang.)
-- Kolom target: sales_person_id, nama_sales_person, jabatan, wilayah_tugas, persen_komisi, berlaku_mulai, berlaku_sampai, is_current
SELECT v.sales_person_id, v.nama_sales_person, v.jabatan, v.wilayah_tugas, v.persen_komisi,
       DATE_FORMAT(v.berlaku_mulai, '%Y-%m-%d') AS berlaku_mulai, DATE_FORMAT(v.berlaku_sampai, '%Y-%m-%d') AS berlaku_sampai,
       CASE WHEN v.berlaku_sampai = DATE('9999-12-31') THEN 1 ELSE 0 END AS is_current
FROM (
  SELECT sp.BusinessEntityID                             AS sales_person_id,
         CONCAT(pe.FirstName, ' ', pe.LastName)          AS nama_sales_person,
         e.JobTitle                                      AS jabatan,
         COALESCE(t.Name, 'Tidak ada wilayah')           AS wilayah_tugas,
         sp.CommissionPct                                AS persen_komisi,
         COALESCE(DATE(h.StartDate), DATE('1900-01-01')) AS berlaku_mulai,
         -- Periode terakhir tiap orang diperpanjang ke 9999-12-31 (aturan docs/mapping.md bagian 1.3)
         CASE WHEN h.StartDate IS NULL OR h.EndDate IS NULL
                OR h.StartDate = (SELECT MAX(z.StartDate) FROM stg_salesterritoryhistory z
                                  WHERE z.BusinessEntityID = h.BusinessEntityID)
              THEN DATE('9999-12-31') ELSE DATE(h.EndDate) END AS berlaku_sampai
  FROM stg_salesperson sp
  JOIN stg_person   pe ON pe.BusinessEntityID = sp.BusinessEntityID
  JOIN stg_employee e  ON e.BusinessEntityID  = sp.BusinessEntityID
  LEFT JOIN stg_salesterritoryhistory h ON h.BusinessEntityID = sp.BusinessEntityID
  LEFT JOIN stg_salesterritory        t ON t.TerritoryID      = h.TerritoryID
) v
ORDER BY v.sales_person_id, v.berlaku_mulai;

-- ===== t05_dim_promosi.ktr  ->  dim_promosi  (SCD tipe 1. 16 promosi. qty_maks NULL di sumber (tanpa batas atas) menjadi -1.)
-- Kolom target: promosi_id, nama_promosi, jenis_promosi, kategori_promosi, persen_diskon, tanggal_mulai, tanggal_selesai, qty_min, qty_maks
SELECT SpecialOfferID AS promosi_id,
       Description     AS nama_promosi,
       `Type`          AS jenis_promosi,
       `Category`      AS kategori_promosi,
       DiscountPct     AS persen_diskon,
       DATE(StartDate) AS tanggal_mulai,
       DATE(EndDate)   AS tanggal_selesai,
       COALESCE(MinQty, 0)  AS qty_min,
       COALESCE(MaxQty, -1) AS qty_maks
FROM stg_specialoffer
ORDER BY SpecialOfferID;

-- ===== t06_dim_wilayah.ktr  ->  dim_wilayah  (SCD tipe 1. 10 wilayah.)
-- Kolom target: wilayah_id, nama_wilayah, kode_negara, nama_negara, grup_wilayah
SELECT t.TerritoryID AS wilayah_id, t.Name AS nama_wilayah, t.CountryRegionCode AS kode_negara,
       COALESCE(c.Name, 'Tidak diketahui') AS nama_negara, t.GroupName AS grup_wilayah
FROM stg_salesterritory t
LEFT JOIN stg_countryregion c ON c.CountryRegionCode = t.CountryRegionCode
ORDER BY t.TerritoryID;

-- ===== t07_dim_mata_uang.ktr  ->  dim_mata_uang  (SCD tipe 1. 105 mata uang.)
-- Kolom target: kode_mata_uang, nama_mata_uang
SELECT CurrencyCode AS kode_mata_uang, Name AS nama_mata_uang
FROM stg_currency
ORDER BY CurrencyCode;

-- ===== t08_dim_metode_kirim.ktr  ->  dim_metode_kirim  (SCD tipe 1. 5 metode. tarif_per_lb = ShipRate (tarif per pound).)
-- Kolom target: metode_id, nama_metode, tarif_dasar, tarif_per_lb
SELECT ShipMethodID AS metode_id, Name AS nama_metode, ShipBase AS tarif_dasar, ShipRate AS tarif_per_lb
FROM stg_shipmethod
ORDER BY ShipMethodID;
