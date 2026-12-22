# dw-kelompok-7: Data Warehouse Penjualan Reseller Adventure Works

Proyek mata kuliah Data Warehouse, pekan 9 sampai 15.
Proses bisnis: **Penjualan Reseller** (pesanan dengan `OnlineOrderFlag = 0`).
Database: **MySQL/MariaDB di XAMPP**, untuk database sumber maupun data warehouse.

## Struktur repositori

```
dw-kelompok-7/
├─ docs/        piagam proyek, pertanyaan bisnis, desain, profil data, bus matrix
├─ sql/         DDL data warehouse, query uji, query profil data
├─ etl/         file .ktr dan .kjb Pentaho
├─ olap/        schema.xml Mondrian, query MDX
├─ dashboard/   kode web dashboard
└─ laporan/     pekan-10.md ... pekan-14.md
```

## Isi pekan 9 (dilaporkan pekan 10)

| File | Isi |
|------|-----|
| `docs/sumber-data.md` | Asal data (AdventureWorks2017 dari Microsoft), file dump dari dosen, cara import ke XAMPP, dan pemeriksaannya |
| `docs/piagam-proyek.md` | Piagam proyek: latar belakang, 5 pertanyaan bisnis, ruang lingkup, tim, risiko, kriteria sukses |
| `docs/pertanyaan-bisnis.md` | Pertanyaan bisnis beserta fakta, dimensi, dan hasil uji awal |
| `docs/desain-star-schema-v1.md` | Empat langkah desain dimensional, grain, kamus data awal, aturan ETL awal |
| `docs/star-schema-v1.png` | Diagram star schema v1 (`.svg` dan `.dbml` untuk diedit di dbdiagram.io) |
| `docs/bus-matrix.md` | Baris bus matrix tim dan dimensi conformed |
| `docs/profil-data.md` | Hasil profil data sumber dan dampaknya ke desain |
| `docs/catatan-sql.md` | Query yang sempat memberi hasil salah dan perbaikannya |
| `docs/bukti/` | Tangkapan layar bukti tiap anggota (lihat `docs/bukti/README.md`) |
| `sql/cek-kesiapan.sql` | Satu query untuk memastikan database sumber di laptop setiap anggota sudah benar |
| `sql/profil-data-sumber.sql` | Query profil data sumber (15 bagian) |
| `sql/uji-pertanyaan-bisnis.sql` | Query yang menjawab tiap pertanyaan bisnis langsung dari sumber (pembanding rekonsiliasi) |
| `laporan/pekan-10.md` | Laporan progres untuk Steering Review pekan 10 |

## Isi pekan 10 (dilaporkan pekan 11)

| File | Isi |
|------|-----|
| `docs/star-schema-v2.png` | Star schema v2 setelah `dim_tanggal` dan `dim_produk` mengikuti standar sponsor (`.svg` dan `.dbml` untuk diedit) |
| `docs/mapping.md` | Source-to-target mapping tiap kolom, strategi SCD, urutan load, daftar 22 tabel staging, rekonsiliasi |
| `docs/desain-cube-dashboard.md` | Dimensi, hierarki, measure, calculated member, dan rincian wireframe dashboard |
| `docs/Dashboard Penjualan Reseller - Wireframe v3 (acuan Finnova).png` | Wireframe dashboard dengan nomor pertanyaan P1–P5 |
| `etl/Test Koneksi Pentaho.ktr` | Transformasi uji koneksi ke `adventureworks2` (Table input + `SET time_zone`) |
| `docs/pembagian-tugas-pekan-11.md` | Pembagian tugas dan definition of done pekan 11 |
| `laporan/pekan-11.md` | Laporan progres untuk Steering Review pekan 11 |

## Isi pekan 11 (dilaporkan pekan 12)

| File | Isi |
|------|-----|
| `sql/dim_tanggal_mysql.sql` | Skrip standar sponsor v1.0 untuk `dim_tanggal` (12 kolom, 2.192 baris), tidak diubah |
| `sql/dim_tanggal_alternatif.sql` | Pemuat `dim_tanggal` tanpa recursive CTE untuk MariaDB (XAMPP), hasilnya sama |
| `sql/ddl.sql` | DDL semua tabel DW (8 dimensi termasuk `dim_tanggal`, dan 1 fakta): baris -1, foreign key, index. Bisa dijalankan berulang |
| `sql/uji-constraint.sql`, `sql/uji-dim-produk-scd2.sql`, `sql/uji-dim-sales-person-scd2.sql`, `sql/uji-dim-wilayah-mata-uang-metode.sql` | Uji constraint dan bukti SCD tipe 2 |
| `docs/kamus-data.md` | Kamus data semua tabel DW |
| `docs/erd-perbandingan.md`, `docs/img/dw_kelompok_7.png` | ERD hasil reverse engineering DBeaver dibandingkan dengan star schema v2 |
| `docs/perubahan/CR-01.md`, `docs/perubahan/CR-templat.md` | Permintaan perubahan nama kolom `tarif_per_lb` dan templatnya |
| `docs/bukti/` | Tangkapan layar bukti (daftar di `docs/bukti/README.md`) |
| `laporan/pekan-12.md` | Laporan progres untuk Steering Review pekan 12 |

## Isi pekan 12 (dilaporkan pekan 13)

| File | Isi |
|------|-----|
| `etl/job_utama.kjb` | Job Pentaho: ekstrak, kosongkan, dimensi, fakta. Bisa dijalankan dengan Kitchen |
| `etl/t01_ekstrak.ktr` | Salin 22 tabel sumber ke staging |
| `etl/t02_dim_produk.ktr` sampai `etl/t08_dim_metode_kirim.ktr` | Satu transformasi per dimensi |
| `etl/t10_fact_penjualan_reseller.ktr` | Fakta dengan Database lookup ke tiap dimensi, default -1 |
| `sql/ddl_staging.sql`, `docs/staging-kolom.md` | Tabel staging dan daftar kolomnya |
| `sql/etl/` | Query yang dipakai tiap transformasi dan langkah mengosongkan DW |
| `sql/rekonsiliasi.sql` | Pemeriksaan hasil load (jumlah baris, uang, key -1, SCD tipe 2, sidik jari dua kali jalan) |
| `docs/panduan-pekan12.md` | Langkah menjalankan di Spoon dan Kitchen, serta bukti yang harus disimpan |
| `laporan/pekan-13.md` | Laporan progres untuk Steering Review pekan 13 |

## Isi pertemuan 14 (dipresentasikan pekan 15)

Dashboard interaktif, laman Analysis, laman Eksplorasi, dan OLAP view dalam satu situs. Langkah dari nol ada di `dashboard/README.md`.

| File | Isi |
|------|-----|
| `dashboard/index.html`, `dashboard/analysis.html`, `dashboard/assets/` | Dashboard (P1 sampai P5, filter tahun dan wilayah) dan Analysis (temuan, rekomendasi, catatan data, penjelajah pesanan) |
| `dashboard/eksplorasi.html`, `dashboard/api/fungsi_eksplorasi.php` | Eksplorasi: pertanyaan lanjutan E1 sampai E4 (Pareto, waterfall, sebaran margin per pesanan, Sankey), tiap grafik dengan SQL pengecek |
| `dashboard/api/api.php`, `dashboard/api/fungsi.php` | Backend: nama query lewat `?q=`, nilai filter lewat parameter, tanpa SQL dari browser |
| `dashboard/api/config.example.php` | Contoh koneksi. `config.php` (kata sandi asli) tidak ikut Git |
| `dashboard/cek-angka.php`, `docs/cek-angka.md` | Bukti angka Dashboard, Analysis, OLAP view, dan SQL sama |
| `olap/queries.json`, `olap/buat_query.py`, `olap/web/` | 15 query MDX untuk OLAP view (Mondrian dan JPivot di Tomcat): per bagian Analysis, plus tiga untuk Eksplorasi |
| `sql/baca-dashboard.sql` | Akun database khusus baca untuk halaman web |
| `docs/latihan-demo.md` | Skenario demo, daftar periksa, dan cadangan |
| `docs/eksplorasi.md` | Pertanyaan lanjutan E1 sampai E4 di luar lima pertanyaan bisnis |
| `docs/pemulihan-mysql.md` | Resep memulihkan MySQL XAMPP dan data warehouse kalau database rusak |
| `tools/impor.php`, `tools/buat-akun-baca.php`, `tools/pasang-olap.php` | Pengimpor dump tanpa `mysql.exe`, pembuat ulang akun baca `dw_baca`, dan pemasang berkas OLAP ke Tomcat (mengisi kata sandi dari `config.php`) |

## Menyiapkan database sumber

Sumber data adalah dump MariaDB `adventureworks2` dari dosen (AdventureWorks2017 dari Microsoft, data 2011–2014, rincian di `docs/sumber-data.md`). Dump di-import apa adanya ke MySQL XAMPP. File dump dibagikan ke semua anggota dan **tidak** di-commit ke repositori.

1. Pasang XAMPP, lalu nyalakan **MySQL** dari XAMPP Control Panel.
2. Naikkan batas ukuran paket, karena ada satu perintah di dump yang besarnya sekitar 1 MB. Buka `C:\xampp\mysql\bin\my.ini`, cari `max_allowed_packet` di bagian `[mysqld]`, lalu ubah menjadi:
   ```
   max_allowed_packet=64M
   ```
   Setelah itu klik **Stop** lalu **Start** pada baris MySQL.
3. Klik tombol **Shell** di XAMPP Control Panel, lalu import lewat command line. Ukuran dump 96 MB, melebihi batas upload phpMyAdmin.
   ```
   mysql -u root -e "CREATE DATABASE adventureworks2"
   mysql -u root adventureworks2 < "C:\lokasi\dump-adventureworks2-202509271927.sql"
   ```
4. Cek di phpMyAdmin (`http://localhost/phpmyadmin`), pilih database `adventureworks2`, buka tab **SQL**:
   ```sql
   SELECT COUNT(*) FROM sales_salesorderheader;
   ```
   Hasilnya harus **31465**.
5. Jangan ubah isi database ini. Database sumber hanya dibaca.

## Menjalankan query profil

**Selalu jalankan `SET time_zone = '+05:30';` lebih dulu di setiap sesi.** Alasannya dijelaskan di `docs/sumber-data.md` bagian 3 dan di bagian 0 `sql/profil-data-sumber.sql`.

- **phpMyAdmin**: pilih `adventureworks2`, buka tab **SQL**, tempel baris `SET time_zone` lalu satu bagian query, kemudian klik **Go**.
- **HeidiSQL** atau **DBeaver** (keduanya gratis, diunduh terpisah): sambungkan ke `localhost`, port 3306, user `root`, buka file SQL, lalu jalankan per bagian. Di DBeaver, **Alt+X** menjalankan semua query, dan setiap hasil muncul di tab terpisah.
- **Command line** (semua sekaligus, hasil disimpan ke file teks):
  ```
  mysql -u root -t adventureworks2 < sql\profil-data-sumber.sql > hasil-profil.txt
  mysql -u root -t adventureworks2 < sql\uji-pertanyaan-bisnis.sql > hasil-uji.txt
  ```

Hasil bagian 1 dan 15 dari `profil-data-sumber.sql` harus sama di laptop semua anggota:
3.806 pesanan reseller, 60.919 baris detail, total nilai USD 80.487.704,18. Hasil lengkapnya ada di `docs/profil-data.md`.

## Isi pertemuan 14 (dipresentasikan pekan 15)

Dashboard interaktif, laman Analysis, laman Eksplorasi, dan OLAP view dalam satu situs. Langkah dari nol ada di `dashboard/README.md`.

| File | Isi |
|------|-----|
| `dashboard/index.html`, `dashboard/analysis.html`, `dashboard/assets/` | Dashboard (tata letak mengikuti wireframe v3: 5 KPI, filter aktif, P1 sampai P5, tren wilayah) dan Analysis (temuan, rekomendasi, catatan data, penjelajah pesanan) |
| `dashboard/eksplorasi.html`, `dashboard/api/fungsi_eksplorasi.php` | Eksplorasi: pertanyaan lanjutan P6 sampai P9 (Pareto, waterfall, sebaran margin per pesanan, Sankey), tiap grafik dengan SQL pengecek |
| `dashboard/api/api.php`, `dashboard/api/fungsi.php` | Backend: nama query lewat `?q=`, nilai filter lewat parameter, tanpa SQL dari browser |
| `dashboard/api/config.example.php` | Contoh koneksi. `config.php` (kata sandi asli) tidak ikut Git |
| `dashboard/cek-angka.php`, `docs/cek-angka.md` | Bukti angka Dashboard, Analysis, OLAP view, dan SQL sama |
| `olap/queries.json`, `olap/buat_query.py`, `olap/web/` | 15 query MDX untuk OLAP view (Mondrian dan JPivot di Tomcat): per bagian Analysis, plus tiga untuk Eksplorasi |
| `sql/baca-dashboard.sql` | Akun database khusus baca untuk halaman web |
| `docs/latihan-demo.md` | Skenario demo, daftar periksa, dan cadangan |


