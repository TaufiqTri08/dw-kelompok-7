-- job_bersihkan_dw.sql | Isi langkah SQL "Bersihkan DW" di etl/job_utama.kjb (koneksi DW)
--
-- Urutan wajib: fakta dulu, baru dimensi, karena fakta merujuk dimensi lewat foreign key (TRUNCATE tidak bisa dipakai
-- pada tabel yang dirujuk foreign key, jadi memakai DELETE). Baris -1 di tiap dimensi TIDAK dihapus.
-- dim_tanggal tidak disentuh (standar sponsor, tidak berubah). Tabel staging dikosongkan sendiri oleh t01 (Truncate table).
-- ALTER TABLE ... AUTO_INCREMENT = 1 mengembalikan nomor surrogate key mulai dari 1. Kalau server tidak
-- menjalankannya, tidak apa-apa: nomor boleh melanjutkan, yang harus sama adalah jumlah baris dan jumlah uang.

DELETE FROM fact_penjualan_reseller;
DELETE FROM dim_produk WHERE produk_key <> -1;
DELETE FROM dim_reseller WHERE reseller_key <> -1;
DELETE FROM dim_sales_person WHERE sales_person_key <> -1;
DELETE FROM dim_promosi WHERE promosi_key <> -1;
DELETE FROM dim_wilayah WHERE wilayah_key <> -1;
DELETE FROM dim_mata_uang WHERE mata_uang_key <> -1;
DELETE FROM dim_metode_kirim WHERE metode_key <> -1;
ALTER TABLE dim_produk AUTO_INCREMENT = 1;
ALTER TABLE dim_reseller AUTO_INCREMENT = 1;
ALTER TABLE dim_sales_person AUTO_INCREMENT = 1;
ALTER TABLE dim_promosi AUTO_INCREMENT = 1;
ALTER TABLE dim_wilayah AUTO_INCREMENT = 1;
ALTER TABLE dim_mata_uang AUTO_INCREMENT = 1;
ALTER TABLE dim_metode_kirim AUTO_INCREMENT = 1;
