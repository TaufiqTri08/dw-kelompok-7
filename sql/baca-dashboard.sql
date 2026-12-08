-- baca-dashboard.sql | Akun MySQL khusus baca untuk Dashboard, Analysis, dan OLAP view | Kelompok 7 | Pertemuan 14
--
-- Kenapa akun sendiri: halaman web TIDAK boleh memakai root. Kalau kata sandi bocor atau ada celah
-- injeksi, akun ini hanya bisa MEMBACA satu database dan tidak bisa mengubah atau menghapus apa pun.
--
-- Cara pakai (satu kali, di phpMyAdmin > tab SQL, login sebagai root):
--   1. Ganti GANTI_KATA_SANDI di bawah dengan kata sandi baru buatan sendiri (jangan kata sandi root,
--      jangan kata sandi yang dipakai di tempat lain). Catat, nanti dipakai di config.php dan buat_query.py.
--   2. Klik Kirim. Akun dw_baca dibuat dan hanya boleh SELECT di dw_kelompok_7.
--   3. Jangan commit berkas ini sesudah kata sandinya diganti. Di repo harus tetap GANTI_KATA_SANDI.
--
-- Dua alamat host dibuat karena XAMPP kadang membaca localhost sebagai 127.0.0.1 (TCP) dan kadang
-- sebagai socket. PHP (PDO) di config.example.php memakai 127.0.0.1, JDBC di Tomcat memakai localhost.

CREATE USER IF NOT EXISTS 'dw_baca'@'localhost' IDENTIFIED BY 'GANTI_KATA_SANDI';
CREATE USER IF NOT EXISTS 'dw_baca'@'127.0.0.1' IDENTIFIED BY 'GANTI_KATA_SANDI';

GRANT SELECT ON dw_kelompok_7.* TO 'dw_baca'@'localhost';
GRANT SELECT ON dw_kelompok_7.* TO 'dw_baca'@'127.0.0.1';
FLUSH PRIVILEGES;

-- Pemeriksaan (jalankan sebagai root). Harus muncul satu baris GRANT SELECT per host, tanpa INSERT, UPDATE, DELETE:
SHOW GRANTS FOR 'dw_baca'@'localhost';
SHOW GRANTS FOR 'dw_baca'@'127.0.0.1';

-- Bukti akun benar-benar hanya baca: login sebagai dw_baca (mysql -u dw_baca -p dw_kelompok_7), lalu
--   SELECT COUNT(*) FROM fact_penjualan_reseller;            -- harus 60919
--   DELETE FROM dim_wilayah WHERE wilayah_key = -999999;     -- harus gagal: galat 1142 "DELETE command denied" (barisnya memang tidak ada, jadi aman)
--
-- Kalau akun dihapus atau kata sandi perlu diganti:
--   ALTER USER 'dw_baca'@'localhost' IDENTIFIED BY 'kata_sandi_baru';
--   ALTER USER 'dw_baca'@'127.0.0.1' IDENTIFIED BY 'kata_sandi_baru';
