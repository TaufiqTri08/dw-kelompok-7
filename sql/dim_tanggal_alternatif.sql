-- =====================================================================
--  dim_tanggal  versi 1.0  |  PEMUAT ALTERNATIF tanpa recursive CTE
--  Untuk server yang TIDAK menjalankan skrip dosen apa adanya, yaitu
--  MariaDB (XAMPP) atau MySQL 5.7, karena kedua jenis server itu tidak
--  punya variabel cte_max_recursion_depth (atau tidak punya CTE sama sekali).
--
--  Hasilnya SAMA dengan sql/dim_tanggal_mysql.sql dari dosen:
--  struktur tabel (12 kolom), isi (2191 hari + baris -1), rentang
--  2010-01-01 s.d. 2015-12-31. Yang berbeda hanya CARA membangkitkan hari
--  (gabungan angka 0-9, bukan recursive CTE). Skrip dosen tetap disimpan
--  tanpa diubah dan tetap menjadi acuan bila server sudah MySQL 8.0+.
--
--  Cara pakai : jalankan di database DW kelompok (bukan database sumber),
--               SEBELUM membuat tabel fakta (sql/ddl.sql).
--  Periksa    : empat pemeriksaan di akhir skrip harus memberi hasil sama
--               dengan skrip dosen (2192 baris, 2010-01-01 s.d. 2015-12-31,
--               2013-03-15 = Jumat minggu 11, 1 Januari = minggu 53/52/52).
-- =====================================================================

-- Tabel ini gagal dihapus jika sudah dirujuk tabel fakta. Itu disengaja,
-- supaya tidak terhapus tanpa sengaja.
DROP TABLE IF EXISTS dim_tanggal;

CREATE TABLE dim_tanggal (
    tanggal_key          INT          NOT NULL PRIMARY KEY,  -- format YYYYMMDD, -1 = tidak diketahui
    tanggal              DATE         NOT NULL UNIQUE,
    tahun                INT          NOT NULL,
    semester             INT          NOT NULL,     -- 1 = Jan-Jun, 2 = Jul-Des
    kuartal              INT          NOT NULL,     -- 1 s.d. 4
    bulan                INT          NOT NULL,     -- 1 s.d. 12
    nama_bulan           VARCHAR(15)  NOT NULL,     -- Januari ... Desember
    minggu_dalam_tahun   INT          NOT NULL,     -- minggu ISO 8601, 1 s.d. 53
    tanggal_dalam_bulan  INT          NOT NULL,     -- 1 s.d. 31
    hari_dalam_minggu    INT          NOT NULL,     -- Senin = 1 ... Minggu = 7
    nama_hari            VARCHAR(15)  NOT NULL,     -- Senin ... Minggu
    is_akhir_pekan       BOOLEAN      NOT NULL      -- 1 untuk Sabtu dan Minggu
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4
  COMMENT = 'Dimensi tanggal standar kelas DW, versi 1.0';

-- Satu baris per hari: angka 0 s.d. 3999 dari gabungan empat digit,
-- ditambahkan ke 2010-01-01, lalu dipotong sampai 2015-12-31 (2191 hari).
INSERT INTO dim_tanggal
SELECT
    CAST(DATE_FORMAT(d, '%Y%m%d') AS UNSIGNED),
    d,
    YEAR(d),
    IF(MONTH(d) <= 6, 1, 2),
    QUARTER(d),
    MONTH(d),
    ELT(MONTH(d), 'Januari','Februari','Maret','April','Mei','Juni','Juli',
                  'Agustus','September','Oktober','November','Desember'),
    WEEK(d, 3),                 -- mode 3 = minggu ISO 8601
    DAY(d),
    WEEKDAY(d) + 1,             -- WEEKDAY: Senin = 0, jadi ditambah 1
    ELT(WEEKDAY(d) + 1, 'Senin','Selasa','Rabu','Kamis','Jumat','Sabtu','Minggu'),
    WEEKDAY(d) >= 5
FROM (
    SELECT DATE('2010-01-01') + INTERVAL (s.n + 10 * p.n + 100 * r.n + 1000 * k.n) DAY AS d
    FROM (SELECT 0 AS n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) s
    CROSS JOIN (SELECT 0 AS n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) p
    CROSS JOIN (SELECT 0 AS n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) r
    CROSS JOIN (SELECT 0 AS n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3) k
) hari
WHERE d <= DATE('2015-12-31');


-- Baris "Tidak diketahui" untuk fakta yang tanggalnya kosong
INSERT INTO dim_tanggal VALUES
    (-1, '1900-01-01', 0, 0, 0, 0, 'Tidak diketahui', 0, 0, 0, 'Tidak diketahui', FALSE);

-- ---------------------------------------------------------------------
--  Pemeriksaan (hasil yang diharapkan ada di komentar)
-- ---------------------------------------------------------------------
-- 1. Jumlah baris: 2191 hari + 1 baris tidak diketahui = 2192
SELECT COUNT(*) AS jumlah_baris FROM dim_tanggal;

-- 2. Rentang tanggal: 2010-01-01 s.d. 2015-12-31
SELECT MIN(tanggal) AS awal, MAX(tanggal) AS akhir FROM dim_tanggal WHERE tanggal_key > 0;

-- 3. Contoh: 2013-03-15 adalah Jumat, kuartal 1, minggu ISO 11
SELECT * FROM dim_tanggal WHERE tanggal_key = 20130315;

-- 4. Perhatikan: 1 Januari bisa masuk minggu ISO 52/53 tahun sebelumnya
SELECT tanggal, nama_hari, minggu_dalam_tahun FROM dim_tanggal
WHERE tanggal IN ('2010-01-01', '2011-01-01', '2012-01-01');
