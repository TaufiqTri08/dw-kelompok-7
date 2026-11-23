# Laporan Progres Pekan 13
Kelompok      : 7
Proses bisnis : Penjualan Reseller
Status        : Hijau

> Job dijalankan ulang di laptop Riki Audy Bin G pada 2026-11-23 (08:59 dan 09:02). Angka di bagian 2 dan 3 berasal dari dua jalan Kitchen tersebut. Semua berkas bukti yang disebut di tabel bagian 1 sudah ada di `docs/bukti/`.

## 1. Target dan capaian
| Target pekan ini | Status | Bukti (tautan file, commit, tangkapan layar) |
|------------------|--------|-----------------------------------------------|
| 1. `etl/t01_ekstrak.ktr`: salin semua tabel sumber yang dibutuhkan ke staging. Jumlah baris sumber dan staging sama. | Selesai | `etl/t01_ekstrak.ktr` (22 tabel `stg_*`, dibuat dari `sql/ddl_staging.sql`). Hasil perbandingan 22 tabel: `docs/bukti/stg-vs-sumber.png` (`sql/rekonsiliasi.sql` bagian A). Daftar kolom: `docs/staging-kolom.md` |
| 2. Transformasi tiap dimensi: satu file .ktr per dimensi. Aturan NULL sesuai dokumen mapping. | Selesai | `etl/t02_dim_produk.ktr` sampai `etl/t08_dim_metode_kirim.ktr` (7 dimensi; `dim_tanggal` sudah dipasang dari skrip standar sponsor). Jumlah baris tiap dimensi: `docs/bukti/rekon-jalan-1-lanjutan.png` (bagian D: ketujuh dimensi `OK`) |
| 3. Minimal satu dimensi SCD tipe 2: tunjukkan satu produk yang punya lebih dari satu versi. | Selesai | `etl/t02_dim_produk.ktr` dan `etl/t04_dim_sales_person.ktr`. Bukti: `docs/bukti/scd2-versi.png` (bagian E: 77 produk dan 3 sales person punya lebih dari satu versi; produk 707 dengan 3 versi, sales person 282 dengan 2 versi) |
| 4. Transformasi fakta: dengan Database lookup ke setiap dimensi dan default -1. | Selesai | `etl/t10_fact_penjualan_reseller.ktr` (7 Database lookup, default -1, Calculator `total_biaya_produk`). Jumlah key -1 per kolom: `docs/bukti/rekon-jalan-1.png` (bagian C: semua 0) |
| 5. `etl/job_utama.kjb`: ekstrak, kosongkan, dimensi, fakta. Bisa dijalankan dengan Kitchen dari terminal. | Selesai | `etl/job_utama.kjb`. Log: `docs/bukti/kitchen-jalan-1.log` (`Job execution finished`, tanpa ERROR). Tampilan job di Spoon: `docs/bukti/job-spoon.png` |
| 6. Rekonsiliasi: hasil query rekonsiliasi setelah job dijalankan dua kali berturut-turut. | Selesai | `sql/rekonsiliasi.sql`. Jalan ke-1: `docs/bukti/rekon-jalan-1.png` dan `rekon-jalan-1-lanjutan.png`. Jalan ke-2: `docs/bukti/kitchen-jalan-2.log`, `rekon-jalan-2.png`, dan `rekon-jalan-2-lanjutan.png`. Semua angka dan sidik jari sama di kedua jalan (bagian 2) |
| 7. Laporan pekan 13: lampirkan log Kitchen dan hasil rekonsiliasi. | Selesai | `laporan/pekan-13.md` (berkas ini), `docs/bukti/kitchen-jalan-1.log`, `docs/bukti/kitchen-jalan-2.log`, bagian 2 |

## 2. Hasil rekonsiliasi
Diisi dari `sql/rekonsiliasi.sql` setelah setiap jalan job. Kolom acuan adalah angka dari `docs/mapping.md` bagian 5.

| Pemeriksaan | Acuan | Jalan ke-1 | Jalan ke-2 | Selisih / catatan |
|-------------|-------|------------|------------|-------------------|
| Baris `stg_salesorderheader` vs sumber | 31.465 | 31.465 (log: `I=31465, O=0, R=0, W=31465, U=0, E=0`) | 31.465 (log sama) | Bagian A setelah `t01`: 31.465 = 31.465 |
| Baris `stg_salesorderdetail` vs sumber | 121.317 | 121.317 (log: `I=121317, O=0, R=0, W=121317, U=0, E=0`) | 121.317 (log sama) | Bagian A setelah `t01`: 121.317 = 121.317 |
| Ke-22 tabel staging sama dengan sumber (bagian A) | 22 dari 22 `OK` | 22 dari 22 `OK`, selisih 0 (`stg-vs-sumber.png`) | tidak diulang | Bagian A dijalankan sekali, setelah `t01` di Spoon. Kedua jalan Kitchen mengosongkan lalu mengisi ulang staging dengan cara yang sama |
| Baris fakta | 60.919 | 60.919 | 60.919 | Tidak bertambah di jalan ke-2 |
| Pesanan (nomor pesanan berbeda) | 3.806 | 3.806 | 3.806 | 0 |
| Unit terjual | 214.516 | 214.516 | 214.516 | 0 |
| Nilai penjualan (USD) | 80.487.704,18 | 80.487.704,2043 | 80.487.704,2043 | +0,0243 dari acuan (+0,0251 dari hitungan staging), di bawah 0,03 karena pembulatan 4 desimal |
| Nilai diskon (USD) | 527.507,91 | 527.507,9262 | 527.507,9262 | +0,0162 dari acuan (+0,0127 dari staging) |
| Margin kotor (USD) | 476.896,95 | 476.896,9792 | 476.896,9792 | +0,0292 dari acuan (+0,0251 dari staging). Sebelum perbaikan Calculator: 467.126,20 (kendala 8) |
| Baris fakta yang memakai key -1 (bagian C) | 0 | 0 di kesepuluh kolom | 0 di kesepuluh kolom | |
| Rentang tanggal pesan | 2011-05-31 sampai 2014-05-01 | 2011-05-31 sampai 2014-05-01 | 2011-05-31 sampai 2014-05-01 | Query: `SELECT MIN(t.tanggal), MAX(t.tanggal) FROM fact_penjualan_reseller f JOIN dim_tanggal t ON t.tanggal_key = f.tanggal_pesan_key;` |
| Sidik jari fakta (bagian F) | sama di kedua jalan | 131754231471317 | 131754231471317 | Identik |

Cara membaca: baris fakta dan nilai pesanan dua kali lipat di jalan ke-2 berarti langkah mengosongkan DW tidak berjalan. Selisih uang di atas USD 0,03 bukan pembulatan dan harus diselidiki. **Angka tidak dipaksa cocok.** Selisih yang ada dicatat apa adanya di bagian 3.

Jumlah baris dimensi (bagian D, dibandingkan dengan hitungan dari staging ditambah satu baris -1):

| Dimensi | Diharapkan | Hasil |
|---------|-----------|-------|
| `dim_produk` (SCD tipe 2: 504 produk, 606 versi) | 607 | 607 di kedua jalan (`OK`) |
| `dim_reseller` | 702 | 702 di kedua jalan (`OK`) |
| `dim_sales_person` (SCD tipe 2: 17 orang, 20 versi) | 21 | 21 di kedua jalan (`OK`) |
| `dim_promosi` | 17 | 17 di kedua jalan (`OK`) |
| `dim_wilayah` | 11 | 11 di kedua jalan (`OK`) |
| `dim_mata_uang` | 106 | 106 di kedua jalan (`OK`) |
| `dim_metode_kirim` | 6 | 6 di kedua jalan (`OK`) |

## 3. Log Kitchen
| Jalan | Perintah | Hasil | Berkas |
|-------|----------|-------|--------|
| 1 | `Kitchen.bat /file:"C:\KULIAH\Semester 7\DATA WAREHOUSE & OLAP\baru4\etl\job_utama.kjb" /level:Basic > ...\docs\bukti\kitchen-jalan-1.log 2>&1` | `Job execution finished` pukul 09:00:02, tanpa ERROR. Fakta: W=60919, E=0 | `docs/bukti/kitchen-jalan-1.log` |
| 2 | Sama, tanpa mengubah apa pun | `Job execution finished` pukul 09:03:24, tanpa ERROR. Fakta: W=60919, E=0 | `docs/bukti/kitchen-jalan-2.log` |

Lama jalan: 55 detik untuk jalan ke-1 (08:59:06 sampai 09:00:02) dan 60 detik untuk jalan ke-2 (09:02:23 sampai 09:03:24). Penjalanan memakai Pentaho Data Integration 9.4 di folder `C:\pentaho\Pentaho2\pdi-ce-9.4.0.0-343\data-integration`. Job dijalankan langsung dari folder repo yang mengandung spasi dan tanda `&`; versi 9.4 membaca alamat itu tanpa masalah. Catatan lama yang menyebut perlunya folder tanpa spasi (`C:\Users\anggo\dw7`) berlaku untuk versi lain di laptop Anggoro.

Selisih atau galat yang muncul di log dan penjelasannya: tidak ada (pencarian `ERROR` di kedua log tidak menemukan baris apa pun).

Screenshot bagian B, C, D, E, dan F (`rekon-jalan-1*.png`, `rekon-jalan-2*.png`, `scd2-versi.png`) diambil setelah jalan ke-2, saat DW sudah berisi hasil final. Bukti bahwa jalan ke-1 menghasilkan angka yang sama adalah `kitchen-jalan-1.log` (selesai 09:00:02, tanpa ERROR) dan kesamaan sidik jari bagian F pada kedua log.

## 4. Kendala pengerjaan
| No | Kendala | Yang sudah dicoba | Status |
|----|---------|-------------------|--------|
| 1 | Pembuat tabel dari tombol SQL di Pentaho menebak tipe kolom dan sering menjadikan `DECIMAL` sebagai `DOUBLE`, sehingga jumlah uang bisa berselisih. | Tabel staging dibuat dari `sql/ddl_staging.sql` dengan tipe yang sama dengan sumber (`DECIMAL(19,4)` dan seterusnya). Jumlah uang di fakta berselisih paling besar 0,0292 dari acuan. | Selesai |
| 2 | Pesanan reseller dan online ada dalam satu tabel sumber. Jumlah baris sumber dan staging harus sama, sehingga staging tidak boleh menyaring. | Staging menyalin semua baris (31.465 pesanan dan 121.317 baris detail). Penyaringan `OnlineOrderFlag = 0` dipindah ke query Table input fakta (60.919 baris). Tercatat di `docs/staging-kolom.md`. | Selesai |
| 3 | Periode wilayah terakhir sales person sudah ditutup di sumber padahal ia masih menjual (Pamela Ansman-Wolfe, 280), sehingga 1.070 baris fakta tidak menemukan versi sales person. | Periode terakhir tiap orang diperpanjang sampai 9999-12-31 di `t04_dim_sales_person.ktr`. Hasilnya bagian C: 0 baris fakta dengan key -1 di kedua jalan. | Selesai |
| 4 | Atribut toko (tipe bisnis, spesialisasi, tahun buka, jumlah karyawan) tersimpan sebagai teks XML di `Demographics`. | Dibaca dengan `SUBSTRING_INDEX` pada query `t03_dim_reseller.ktr`. Tag yang tidak ada menjadi "Tidak diketahui" atau -1 sesuai aturan NULL. `t03` berjalan tanpa galat (701 toko, bagian D `OK`). Isi atribut belum diperiksa satu per satu. | Selesai |
| 5 | Job dijalankan dua kali: nomor surrogate key tidak bisa dipakai untuk membandingkan jalan ke-1 dan ke-2. | Job mengosongkan DW lebih dulu (fakta, lalu dimensi kecuali baris -1). Perbandingan memakai sidik jari dari kunci asli (bagian F), bukan surrogate key. Sidik jari kedua jalan identik: 131754231471317. | Selesai |
| 6 | Zona waktu: `OrderDate` bisa bergeser sehari kalau koneksi sumber tidak mengatur zona waktu. | Koneksi sumber menjalankan `SET time_zone = '+05:30'` setelah terhubung (`t01_ekstrak.ktr`, atribut `SQL_CONNECT`). Rentang tanggal pesan di DW 2011-05-31 sampai 2014-05-01 sama dengan `MIN`/`MAX` di database sumber, jadi tidak ada pergeseran. | Selesai |
| 7 | Output `dim_produk` gagal dengan `Column 'berlaku_sampai' cannot be null` (I=606, W=0). Query yang sama dijalankan di phpMyAdmin menghasilkan 606 baris tanpa NULL, jadi nilai kosong muncul saat Pentaho memindahkan tanggal sentinel `9999-12-31`. Pola yang sama ada di `t04_dim_sales_person`. | Query dicek di phpMyAdmin (606 baris, 0 NULL, 504 baris `9999-12-31`). `berlaku_mulai` dan `berlaku_sampai` dikirim sebagai teks lewat `DATE_FORMAT(..., '%Y-%m-%d')`, lalu `t02` dijalankan sendiri: W=606, E=0. Cara yang sama dipakai di `t04` (W=20). Job utama dan dua jalan Kitchen berhasil. | Selesai |
| 8 | Rekonsiliasi bagian B: margin kotor di DW 467.126,20 sedangkan hitungan dari staging 476.896,95 (selisih -9.770,75), padahal nilai penjualan cocok. Query pemeriksaan menunjukkan versi produk sudah benar untuk semua baris, tetapi `total_biaya_produk` tidak sama dengan `jumlah_unit` x `biaya_standar`. Penyebab: Calculator memakai `jumlah_unit` (Integer) sebagai field A sehingga `biaya_satuan` dibulatkan ke bilangan bulat sebelum dikali. | Field Calculator ditukar (A = `biaya_satuan`, B = `jumlah_unit`). Setelah job dijalankan ulang, baris dengan biaya tidak cocok menjadi 0 (sebelumnya 60.919) dan margin kotor 476.896,9792 (`OK`) di kedua jalan Kitchen. | Selesai |
| 9 | Langkah fakta menunggu hampir 4 menit sebelum baris pertama keluar (log berhenti setelah `Connected to database`), sehingga satu jalan job memakan sekitar 6 menit. Tabel staging dibuat tanpa index, dan query fakta menggabungkan header, detail, customer, dan kurs. | Empat index ditambahkan pada kolom join (`SalesOrderID` di header dan detail, `CustomerID`, `CurrencyRateID`) di akhir `sql/ddl_staging.sql`. Isi data tidak berubah. Jalan Kitchen menjadi sekitar 2 menit 15 detik. | Selesai |

## 5. Kendala tim
- Job ETL dijalankan dan diuji di laptop Riki Audy Bin G (Windows, XAMPP/MariaDB 10.4, Pentaho Data Integration 9.4). Chandra Febryan Saputra memeriksa hasil rekonsiliasi terhadap angka acuan di `docs/mapping.md` bagian 5.
- Angka di laporan ini berasal dari dua jalan Kitchen berturut-turut pada 2026-11-23 pukul 08:59 dan 09:02. Sidik jari fakta identik di kedua jalan (131754231471317), sehingga data yang dibandingkan benar-benar hasil yang sama.

## 6. Keputusan yang butuh persetujuan sponsor
1. **Nama kolom `tarif_per_lb` pada `dim_metode_kirim` (CR-01).** Status: diajukan, menunggu keputusan sponsor (`docs/perubahan/CR-01.md`). Kalau ditolak, ETL memakai `etl/alternatif-cr01-ditolak/t08_dim_metode_kirim.ktr` (kolom `tarif_per_kg`).
2. **Pengisian ulang penuh setiap job dijalankan** (kosongkan dulu, lalu isi) untuk dimensi dan fakta. Dipilih karena data sumber tidak berubah dan lebih mudah dibuktikan. Perubahan data sumber di masa depan membutuhkan strategi tambahan (muat sebagian), yang belum dikerjakan.
3. **Filter pesanan reseller berada di langkah fakta**, bukan di staging, supaya jumlah baris sumber dan staging sama (butir 2 di bagian 4).
4. **Baris -1 tetap di semua dimensi** dan tidak ikut dihapus saat job mengosongkan DW.

## 7. Rencana pekan depan
| Target | Penanggung jawab |
|--------|------------------|
| `olap/schema.xml`: schema Mondrian sesuai `docs/desain-cube-dashboard.md` (cube `Penjualan Reseller`, dimensi Waktu lewat `DimensionUsage`, minimal satu calculated member) | Chandra Febryan Saputra (OLAP Developer) |
| `olap/query.mdx`: minimal 5 query MDX, tiap query diberi nomor pertanyaan bisnis yang dijawabnya | Chandra Febryan Saputra (OLAP Developer) |
| Bukti MDX sama dengan SQL untuk tiap query: tangkapan layar Schema Workbench dan hasil SQL pembanding | Chandra Febryan Saputra (OLAP Developer), Taufiq Tri W (Data Modeler) |
| Kerangka web dashboard dari wireframe | Zaky (Dashboard Developer) |
| Perbaiki selisih atau galat yang tercatat di bagian 2 dan 4 | Riki Audy Bin G (ETL Developer), Taufiq Tri W (Data Modeler) |

## 8. Kontribusi anggota

| Nama | Peran | Yang dikerjakan pekan ini | Bukti commit |
|------|-------|---------------------------|--------------|
| Anggoro Adit H | Project Manager | Menyusun `laporan/pekan-13.md` bagian 1 sampai 6 dan merapikan `docs/bukti/README.md` | `f485f8c` |
| Taufiq Tri W | Data Modeler | Menyelaraskan `sql/ddl.sql` (`dim_tanggal` bagian 2.0, `tarif_per_lb`), kamus data, mapping, bus matrix, dan ERD | `f485f8c` |
| Riki Audy Bin G | ETL Developer | Menjalankan `sql/ddl.sql` dua kali, `sql/ddl_staging.sql`, job ETL di Spoon, dua jalan Kitchen, dan mengisi hasil rekonsiliasi | `f485f8c` |
| Chandra Febryan Saputra | OLAP Developer | Menguji `sql/rekonsiliasi.sql` bagian A sampai F dan menyiapkan rencana cube pekan 13 | `f485f8c` |
| Zaky | Dashboard Developer | Mengambil bukti tangkapan layar `ddl-jalan-dua-kali.png`, `dim-tanggal-pemeriksaan.png`, `stg-vs-sumber.png`, dan `rekon-jalan-*.png` | `f485f8c` |
