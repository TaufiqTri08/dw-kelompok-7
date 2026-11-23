-- t10_fakta_query.sql | Query dan aturan lookup untuk etl/t10_fact_penjualan_reseller.ktr
--
-- BAGIAN 1. Query Table input (koneksi DW, membaca stg_*). Hanya pesanan reseller (OnlineOrderFlag = 0): 60.919 baris.
-- Kunci tanggal dihitung dengan EXTRACT (YYYYMMDD). Kunci dimensi belum dicari: itu tugas langkah Database lookup.

SELECT h.SalesOrderNumber    AS nomor_pesanan,
       d.SalesOrderDetailID  AS nomor_baris_pesanan,
       h.PurchaseOrderNumber AS nomor_po_reseller,
       COALESCE(EXTRACT(YEAR FROM h.OrderDate) * 10000 + EXTRACT(MONTH FROM h.OrderDate) * 100 + EXTRACT(DAY FROM h.OrderDate), -1) AS tanggal_pesan_key,
       COALESCE(EXTRACT(YEAR FROM h.DueDate)   * 10000 + EXTRACT(MONTH FROM h.DueDate)   * 100 + EXTRACT(DAY FROM h.DueDate),   -1) AS tanggal_jatuh_tempo_key,
       COALESCE(EXTRACT(YEAR FROM h.ShipDate)  * 10000 + EXTRACT(MONTH FROM h.ShipDate)  * 100 + EXTRACT(DAY FROM h.ShipDate),  -1) AS tanggal_kirim_key,
       DATE(h.OrderDate)     AS tanggal_pesan,
       d.ProductID           AS produk_id_sumber,
       c.StoreID             AS reseller_id_sumber,
       h.SalesPersonID       AS sales_person_id_sumber,
       d.SpecialOfferID      AS promosi_id_sumber,
       h.TerritoryID         AS wilayah_id_sumber,
       COALESCE(cr.ToCurrencyCode, 'USD') AS kode_mata_uang,
       h.ShipMethodID        AS metode_id_sumber,
       d.OrderQty            AS jumlah_unit,
       d.OrderQty * d.UnitPrice * (1 - d.UnitPriceDiscount) AS nilai_penjualan,
       d.OrderQty * d.UnitPrice * d.UnitPriceDiscount       AS nilai_diskon,
       d.UnitPrice           AS harga_satuan
FROM stg_salesorderheader h
JOIN stg_salesorderdetail d ON d.SalesOrderID = h.SalesOrderID
LEFT JOIN stg_customer     c  ON c.CustomerID = h.CustomerID
LEFT JOIN stg_currencyrate cr ON cr.CurrencyRateID = h.CurrencyRateID
WHERE h.OnlineOrderFlag = 0;

-- BAGIAN 2. Langkah Database lookup (semua koneksi DW, Enable cache = Ya).
-- Kolom "kondisi" dibaca: kolom tabel dimensi <kondisi> field dari aliran. Kalau tidak ketemu, hasilnya nilai default (-1 untuk key).
-- Satu baris fakta harus menemukan TEPAT SATU versi produk dan satu versi sales person (periode berlaku_mulai..berlaku_sampai).
--
-- Langkah               | Tabel dimensi      | Kondisi pencarian                                                   | Hasil (default)

-- Lookup produk         | dim_produk         | produk_id = produk_id_sumber DAN berlaku_mulai <= tanggal_pesan DAN berlaku_sampai >= tanggal_pesan | produk_key (-1), biaya_standar -> biaya_satuan (0)
-- Lookup reseller       | dim_reseller       | reseller_id = reseller_id_sumber                                    | reseller_key (-1)
-- Lookup sales person   | dim_sales_person   | sales_person_id = sales_person_id_sumber DAN berlaku_mulai <= tanggal_pesan DAN berlaku_sampai >= tanggal_pesan | sales_person_key (-1)
-- Lookup promosi        | dim_promosi        | promosi_id = promosi_id_sumber                                      | promosi_key (-1)
-- Lookup wilayah        | dim_wilayah        | wilayah_id = wilayah_id_sumber                                      | wilayah_key (-1)
-- Lookup mata uang      | dim_mata_uang      | kode_mata_uang = kode_mata_uang                                     | mata_uang_key (-1)
-- Lookup metode kirim   | dim_metode_kirim   | metode_id = metode_id_sumber                                        | metode_key (-1)
--
-- Setelah semua lookup: langkah Calculator "Hitung total biaya produk" = biaya_satuan * jumlah_unit -> total_biaya_produk.
-- URUTAN PENTING: field A harus biaya_satuan (BigNumber), field B jumlah_unit (Integer). Kalau dibalik, Calculator di Pentaho
-- membulatkan biaya_satuan ke bilangan bulat sebelum dikali (terbukti di rekonsiliasi: margin kotor selisih -9.770,75).
-- Terakhir Table output ke fact_penjualan_reseller (Specify database fields = Ya, 18 kolom).
--
-- BAGIAN 3. Versi SQL murni dengan hasil yang sama persis. Bukan bagian dari job. Dipakai untuk membandingkan: kalau
-- hasil Pentaho berbeda dengan hasil query ini, ada lookup yang salah dikonfigurasi. Jangan dijalankan setelah job
-- (fakta akan dobel): kosongkan dulu dengan sql/etl/job_bersihkan_dw.sql, atau jalankan di salinan database.

-- INSERT INTO fact_penjualan_reseller
--   (nomor_pesanan, nomor_baris_pesanan, nomor_po_reseller, tanggal_pesan_key, tanggal_jatuh_tempo_key, tanggal_kirim_key,
--    produk_key, reseller_key, sales_person_key, promosi_key, wilayah_key, mata_uang_key, metode_key,
--    jumlah_unit, nilai_penjualan, nilai_diskon, total_biaya_produk, harga_satuan)
-- SELECT f.nomor_pesanan, f.nomor_baris_pesanan, f.nomor_po_reseller,
--        f.tanggal_pesan_key, f.tanggal_jatuh_tempo_key, f.tanggal_kirim_key,
--        COALESCE(p.produk_key, -1), COALESCE(r.reseller_key, -1), COALESCE(sp.sales_person_key, -1),
--        COALESCE(pr.promosi_key, -1), COALESCE(w.wilayah_key, -1), COALESCE(mu.mata_uang_key, -1), COALESCE(mk.metode_key, -1),
--        f.jumlah_unit, f.nilai_penjualan, f.nilai_diskon, f.jumlah_unit * COALESCE(p.biaya_standar, 0), f.harga_satuan
-- FROM (
-- SELECT h.SalesOrderNumber    AS nomor_pesanan,
--        d.SalesOrderDetailID  AS nomor_baris_pesanan,
--        h.PurchaseOrderNumber AS nomor_po_reseller,
--        COALESCE(EXTRACT(YEAR FROM h.OrderDate) * 10000 + EXTRACT(MONTH FROM h.OrderDate) * 100 + EXTRACT(DAY FROM h.OrderDate), -1) AS tanggal_pesan_key,
--        COALESCE(EXTRACT(YEAR FROM h.DueDate)   * 10000 + EXTRACT(MONTH FROM h.DueDate)   * 100 + EXTRACT(DAY FROM h.DueDate),   -1) AS tanggal_jatuh_tempo_key,
--        COALESCE(EXTRACT(YEAR FROM h.ShipDate)  * 10000 + EXTRACT(MONTH FROM h.ShipDate)  * 100 + EXTRACT(DAY FROM h.ShipDate),  -1) AS tanggal_kirim_key,
--        DATE(h.OrderDate)     AS tanggal_pesan,
--        d.ProductID           AS produk_id_sumber,
--        c.StoreID             AS reseller_id_sumber,
--        h.SalesPersonID       AS sales_person_id_sumber,
--        d.SpecialOfferID      AS promosi_id_sumber,
--        h.TerritoryID         AS wilayah_id_sumber,
--        COALESCE(cr.ToCurrencyCode, 'USD') AS kode_mata_uang,
--        h.ShipMethodID        AS metode_id_sumber,
--        d.OrderQty            AS jumlah_unit,
--        d.OrderQty * d.UnitPrice * (1 - d.UnitPriceDiscount) AS nilai_penjualan,
--        d.OrderQty * d.UnitPrice * d.UnitPriceDiscount       AS nilai_diskon,
--        d.UnitPrice           AS harga_satuan
-- FROM stg_salesorderheader h
-- JOIN stg_salesorderdetail d ON d.SalesOrderID = h.SalesOrderID
-- LEFT JOIN stg_customer     c  ON c.CustomerID = h.CustomerID
-- LEFT JOIN stg_currencyrate cr ON cr.CurrencyRateID = h.CurrencyRateID
-- WHERE h.OnlineOrderFlag = 0
-- ) f
-- LEFT JOIN dim_produk       p  ON p.produk_id = f.produk_id_sumber AND f.tanggal_pesan BETWEEN p.berlaku_mulai AND p.berlaku_sampai
-- LEFT JOIN dim_reseller     r  ON r.reseller_id = f.reseller_id_sumber
-- LEFT JOIN dim_sales_person sp ON sp.sales_person_id = f.sales_person_id_sumber AND f.tanggal_pesan BETWEEN sp.berlaku_mulai AND sp.berlaku_sampai
-- LEFT JOIN dim_promosi      pr ON pr.promosi_id = f.promosi_id_sumber
-- LEFT JOIN dim_wilayah      w  ON w.wilayah_id = f.wilayah_id_sumber
-- LEFT JOIN dim_mata_uang    mu ON mu.kode_mata_uang = f.kode_mata_uang
-- LEFT JOIN dim_metode_kirim mk ON mk.metode_id = f.metode_id_sumber;
