# Panduan Pertemuan 12: ETL Penjualan Reseller dengan Pentaho

Kelompok : 7
Proses   : Penjualan Reseller
Sumber tugas : halaman pertemuan 12 (tujuh hasil kerja, dilaporkan di Steering Review pekan 13)

Panduan ini menjelaskan berkas ETL yang sudah disiapkan di folder `etl/` dan `sql/`, apa yang harus dikerjakan di laptop, dan bukti yang harus disimpan. **Berkas `.ktr` dan `.kjb` dibangkitkan lewat skrip dan sudah diuji logikanya terhadap database sumber, tetapi belum pernah dibuka di Spoon.** Buka satu per satu di Spoon dan jalankan (bagian 3). Kalau ada langkah yang tidak terbaca, bagian 8 menjelaskan cara membangunnya manual dari query di `sql/etl/`.

## 1. Gambaran: apa yang dilakukan job

`etl/job_utama.kjb` menjalankan seluruh pengisian data warehouse dalam satu kali klik, selalu dari awal:

| Urutan | Langkah di job | Berkas | Isinya |
|--------|----------------|--------|--------|
| 1 | Ekstrak ke staging | `t01_ekstrak.ktr` | Menyalin 22 tabel sumber ke `stg_*` (tanpa filter, tanpa transformasi, Truncate table) |
| 2 | Bersihkan DW | langkah SQL (isi: `sql/etl/job_bersihkan_dw.sql`) | Menghapus fakta lebih dulu, lalu dimensi kecuali baris -1 |
| 3 | Dimensi | `t02_dim_produk.ktr` sampai `t08_dim_metode_kirim.ktr` | Satu transformasi per dimensi, membaca `stg_*`, menulis ke dimensi |
| 4 | Fakta | `t10_fact_penjualan_reseller.ktr` | Membaca `stg_*`, mencari surrogate key lewat 7 Database lookup (default -1), menghitung total biaya, menulis ke fakta |
| 5 | Success | | Kalau ada langkah gagal, job berhenti di "Gagal: hentikan job" |

Kenapa ada job dan bukan satu transformasi besar: semua langkah dalam satu transformasi berjalan bersamaan, jadi urutan "dimensi dulu, baru fakta" hanya bisa dijamin oleh job. Kenapa fakta dihapus sebelum dimensi: fakta merujuk dimensi lewat foreign key.

Dimensi dimuat penuh setiap kali (strategi A di halaman dosen: kosongkan lalu isi ulang, kecuali baris -1). Karena itu job aman dijalankan berulang kali. Kalau job gagal dengan "Duplicate entry", langkah Bersihkan DW tidak jalan atau tidak lengkap.

Tabel dimensi `dim_tanggal` tidak disentuh sama sekali.

## 2. Persiapan (sekali saja)

1. **XAMPP MySQL berjalan.** Database `adventureworks2` (sumber) dan `dw_kelompok_7` sudah ada. Di `dw_kelompok_7` sudah dijalankan `sql/ddl.sql` versi terbaru, yang sekarang sudah memuat `dim_tanggal` standar sponsor di dalamnya (9 tabel: 8 dimensi dan 1 fakta). Menjalankan ulang `ddl.sql` mengosongkan semua dimensi dan fakta, jadi setelah itu jalankan job lagi.
2. **Periksa nama kolom tarif.** Jalankan `SHOW COLUMNS FROM dim_metode_kirim;` di `dw_kelompok_7`.
   - Kalau kolomnya `tarif_per_lb`: pakai `etl/t08_dim_metode_kirim.ktr` apa adanya.
   - Kalau kolomnya `tarif_per_kg` (CR-01 belum dipasang atau ditolak): pakai `etl/alternatif-cr01-ditolak/t08_dim_metode_kirim.ktr` sebagai gantinya, salin ke `etl/` dan timpa.
3. **Buat 22 tabel staging.** Jalankan seluruh `sql/ddl_staging.sql` di `dw_kelompok_7` (bukan di `adventureworks2`). Hasilnya 22 tabel `stg_*`. Skrip ini boleh dijalankan ulang. Kenapa tidak cukup tombol SQL di Pentaho: tombol itu menebak tipe kolom dan angka DECIMAL bisa menjadi DOUBLE, sehingga jumlah uang berselisih.
4. **Driver MySQL.** Pentaho butuh MySQL Connector/J. Berkas `Test Koneksi Pentaho.ktr` yang sudah jalan menandakan driver sudah terpasang. Kalau Spoon melaporkan driver tidak ditemukan, salin `.jar` ke folder `data-integration/lib` lalu mulai ulang Spoon.
5. **Salin folder repo ke laptop** (clone atau unduh). Berkas `etl/*.ktr` dan `etl/job_utama.kjb` harus berada di folder yang sama (job memanggil transformasi lewat `${Internal.Entry.Current.Directory}`, jadi tidak ada alamat yang perlu diubah).

## 3. Langkah kerja di laptop

### 3.1 Periksa koneksi (satu kali)

Setiap berkas membawa dua koneksi sendiri, tanpa perlu `shared.xml`:

| Nama koneksi | Database | Catatan |
|--------------|----------|---------|
| `sumber_adventureworks2` | `adventureworks2` | Sama dengan berkas tim yang sudah jalan. Memiliki `SET time_zone = '+05:30'` setelah terhubung |
| `dw_kelompok_7` | `dw_kelompok_7` | Tanpa pengaturan zona waktu |

Keduanya memakai `root` tanpa password (bawaan XAMPP). Kalau MySQL Anda memakai password, ubah di Spoon: tab View, Database connections, klik dua kali koneksi, isi password, Test. Lakukan di setiap berkas yang memakainya, atau jadikan koneksi bersama (klik kanan, Share).

### 3.2 Jalankan `t01_ekstrak.ktr`

1. File, Open, pilih `etl/t01_ekstrak.ktr`.
2. Klik Run (segitiga hijau), Log level **Basic**, Launch.
3. Semua 22 langkah harus berakhir hijau. Di tab Step Metrics, kolom Written tiap Output harus sama dengan kolom Read tiap Input.
4. Jalankan `sql/rekonsiliasi.sql` **bagian A**. 22 baris, semuanya `OK`. Simpan tangkapan layar `docs/bukti/stg-vs-sumber.png`.

### 3.3 Jalankan job penuh

1. Buka `etl/job_utama.kjb`, Run, log level Basic.
2. Semua langkah hijau sampai Success. Simpan tangkapan layar `docs/bukti/job-spoon.png`.
3. Jalankan `sql/rekonsiliasi.sql` bagian B sampai F (lihat bagian 5).

### 3.4 Jalankan dua kali berturut-turut lewat Kitchen

Tugas 5 meminta job bisa dijalankan dari terminal. Buka Command Prompt di folder Pentaho (`data-integration`), lalu:

```
Kitchen.bat /file:"C:\ALAMAT\dw-kelompok-7\etl\job_utama.kjb" /level:Basic > "C:\ALAMAT\dw-kelompok-7\docs\bukti\kitchen-jalan-1.log" 2>&1
```

Ganti `C:\ALAMAT` dengan lokasi repo. Di Linux atau macOS: `./kitchen.sh -file=/ALAMAT/dw-kelompok-7/etl/job_utama.kjb -level=Basic > /ALAMAT/dw-kelompok-7/docs/bukti/kitchen-jalan-1.log 2>&1`.

Urutan yang diminta tugas 6:

| Langkah | Yang dilakukan | Simpan |
|---------|----------------|--------|
| 1 | Jalankan Kitchen (jalan ke-1) | `docs/bukti/kitchen-jalan-1.log` |
| 2 | Jalankan `sql/rekonsiliasi.sql` bagian B sampai F | `docs/bukti/rekon-jalan-1.png` |
| 3 | Jalankan Kitchen lagi (jalan ke-2), tanpa mengubah apa pun | `docs/bukti/kitchen-jalan-2.log` |
| 4 | Jalankan `sql/rekonsiliasi.sql` bagian B sampai F lagi | `docs/bukti/rekon-jalan-2.png` |

Hasil bagian B sampai F di langkah 2 dan 4 harus **identik**: jumlah baris fakta tidak menjadi dua kali lipat (60.919, bukan 121.838), jumlah uang sama, dan `sidik_jari` di bagian F sama persis. Nomor surrogate key boleh berbeda antar jalan, itu sebabnya sidik jari memakai kunci asli.

Di dalam log Kitchen, cari baris `Job execution finished` dan pastikan tidak ada `ERROR`. Kalau ada, jangan dihapus: tulis penyebabnya di laporan.

## 4. Isi tiap transformasi

| Berkas | Dimensi / tujuan | Langkah | Aturan penting |
|--------|------------------|---------|----------------|
| `t01_ekstrak.ktr` | 22 tabel staging | 22 pasang Table input + Table output | Kolom eksplisit, tanpa filter. Table output: Truncate table |
| `t02_dim_produk.ktr` | `dim_produk` (SCD tipe 2) | Table input, Table output | 606 baris (504 produk, 77 punya lebih dari satu versi). `COALESCE` untuk warna ("Tidak ada") dan kategori ("Tanpa kategori"), `LEFT JOIN` supaya produk tanpa kategori tidak hilang. Periode terakhir diperpanjang ke 9999-12-31 |
| `t03_dim_reseller.ktr` | `dim_reseller` | Table input, Table output | 701 toko. Tipe bisnis, spesialisasi, tahun buka, jumlah karyawan diambil dari teks XML `Demographics`. Kosong: "Tidak diketahui" atau -1 |
| `t04_dim_sales_person.ktr` | `dim_sales_person` (SCD tipe 2) | Table input, Table output | 20 versi untuk 17 orang. Periode terakhir tiap orang diperpanjang ke 9999-12-31 (kalau tidak, 1.070 baris fakta Pamela Ansman-Wolfe jatuh ke -1) |
| `t05_dim_promosi.ktr` | `dim_promosi` | Table input, Table output | 16 promosi. `MaxQty` NULL menjadi -1 |
| `t06_dim_wilayah.ktr` | `dim_wilayah` | Table input, Table output | 10 wilayah |
| `t07_dim_mata_uang.ktr` | `dim_mata_uang` | Table input, Table output | 105 mata uang |
| `t08_dim_metode_kirim.ktr` | `dim_metode_kirim` | Table input, Table output | 5 metode. `tarif_per_lb` = `ShipRate` |
| `t10_fact_penjualan_reseller.ktr` | `fact_penjualan_reseller` | Table input, 7 Database lookup, Calculator, Table output | 60.919 baris. Lookup produk dan sales person memakai tanggal pesan di antara `berlaku_mulai` dan `berlaku_sampai`. Tidak ketemu: key -1 |

Nama berkas fakta mengikuti contoh dosen (`t10_...`). Nomor 09 sengaja kosong.

Query lengkap yang bisa dibaca dan dijalankan terpisah: `sql/etl/t01_ekstrak_queries.sql`, `sql/etl/t02_dimensi_queries.sql`, `sql/etl/t10_fakta_query.sql`. Tabel kolom staging: `docs/staging-kolom.md`.

**Bukti SCD tipe 2 (tugas 3).** `sql/rekonsiliasi.sql` bagian E menampilkan 77 produk dengan lebih dari satu versi dan contoh produk 707 (Sport-100 Helmet, Red) dengan tiga versi berbiaya 12,0278, 13,8782, dan 13,0863, serta José Saraiva (282) dengan dua versi (Canada, lalu United Kingdom). Simpan tangkapan layar `docs/bukti/scd2-versi.png`.

## 5. Rekonsiliasi: cara membaca hasilnya

`sql/rekonsiliasi.sql` berisi enam bagian. Jalankan semuanya setelah setiap jalan job.

| Bagian | Yang diperiksa | Hasil yang diharapkan |
|--------|----------------|-----------------------|
| A | Jumlah baris 22 tabel staging vs tabel sumber | 22 baris `OK` |
| B | Fakta vs staging vs angka acuan dokumen | 60.919 baris, 3.806 pesanan, 214.516 unit, nilai penjualan 80.487.704,18, diskon 527.507,91, margin 476.896,95. Status `OK` |
| C | Baris fakta yang memakai key -1 per dimensi | Semua 0 |
| D | Jumlah baris tiap dimensi vs hitungan dari staging + 1 | Semua `OK` (produk 607, reseller 702, sales person 21, promosi 17, wilayah 11, mata uang 106, metode kirim 6) |
| E | Bukti SCD tipe 2 | 77 produk dan 3 sales person punya lebih dari satu versi |
| F | Sidik jari fakta | Sama persis antara jalan ke-1 dan ke-2 |

**Selisih uang di bawah USD 0,03 itu wajar.** Fakta menyimpan 4 desimal, sedangkan acuan dihitung tanpa pembulatan (2.249 dari 60.919 baris punya lebih dari 4 desimal). Pada pengujian di sandbox, nilai penjualan di DW 80.487.704,2043 (selisih 0,0243 dari acuan), diskon 527.507,9262, dan margin 476.896,9792 (selisih 0,0292, tepat di bawah batas). Kalau di laptop Anda selisihnya lebih besar dari 0,03, itu bukan pembulatan: periksa lookup atau tipe kolom staging.

Kalau angka tidak cocok, **jangan dipaksa cocok.** Catat selisih dan penyebabnya di laporan. Halaman dosen menegaskan ini.

## 6. Pemetaan tujuh hasil kerja ke berkas dan bukti

| # | Hasil kerja (halaman tugas) | Berkas | Bukti di `docs/bukti/` |
|---|------------------------------|--------|------------------------|
| 1 | `etl/t01_ekstrak.ktr`: salin tabel sumber ke staging, jumlah baris sama | `etl/t01_ekstrak.ktr`, `sql/ddl_staging.sql` | `stg-vs-sumber.png` (bagian A) |
| 2 | Satu transformasi per dimensi sesuai aturan NULL mapping | `etl/t02` sampai `t08` | `job-spoon.png`, hasil bagian D |
| 3 | Minimal satu dimensi SCD tipe 2 dengan produk berversi lebih dari satu | `t02_dim_produk.ktr`, `t04_dim_sales_person.ktr` | `scd2-versi.png` (bagian E) |
| 4 | Transformasi fakta dengan Database lookup, default -1 | `etl/t10_fact_penjualan_reseller.ktr` | hasil bagian C (semua 0) |
| 5 | `etl/job_utama.kjb`: ekstrak, bersihkan, dimensi, fakta, jalan lewat Kitchen | `etl/job_utama.kjb` | `kitchen-jalan-1.log`, `job-spoon.png` |
| 6 | Hasil rekonsiliasi setelah job dijalankan dua kali berturut-turut | `sql/rekonsiliasi.sql` | `rekon-jalan-1.png`, `rekon-jalan-2.png`, `kitchen-jalan-2.log` |
| 7 | Laporan pekan 13 dengan log Kitchen dan hasil rekonsiliasi | `laporan/pekan-13.md` | semua di atas |

Aturan laporan sama dengan pekan 12: tulis **Selesai** hanya kalau berkas bukti ada di `docs/bukti/` dan isinya cocok. Hijau hanya jika ketujuh baris Selesai.

## 7. Pembagian tugas yang disarankan

Mengikuti rencana di `laporan/pekan-12.md` bagian 5, dengan pemeriksaan silang supaya semua anggota paham:

| Anggota | Peran | Mengerjakan | Diperiksa oleh |
|---------|-------|-------------|----------------|
| Riki Audy Bin G | ETL Developer | Buka dan jalankan `t01` sampai `t10` dan job di Spoon; perbaiki bila ada langkah yang gagal | Taufiq |
| Anggoro Adit H | Project Manager | Staging (jalankan `ddl_staging.sql` dan `t01` di laptopnya sebagai uji kedua), log Kitchen, laporan pekan 13 | Riki |
| Taufiq Tri W | Data Modeler | Rekonsiliasi (`rekonsiliasi.sql`), bukti SCD tipe 2, memeriksa lookup fakta | Chandra |
| Chandra Febryan Saputra | OLAP Developer | Siapkan skema Mondrian dari `docs/desain-cube-dashboard.md`; membandingkan angka cube dengan rekonsiliasi | Zaky |
| Zaky | Dashboard Developer | Siapkan kerangka web dashboard dari wireframe; menjalankan job di laptopnya sebagai uji ketiga | Anggoro |

Database DW ada di laptop masing-masing, jadi tiap orang yang mau memegang bukti harus menjalankan job di laptopnya sendiri. Berkas yang dibagikan lewat GitHub adalah skrip, bukan isi database.

## 8. Kalau berkas gagal dibuka atau dijalankan di Spoon

| Gejala | Penyebab yang mungkin | Perbaikan |
|--------|-----------------------|-----------|
| Spoon tidak mau membuka berkas, atau ada langkah tanpa pengaturan | Berkas dibangkitkan di luar Spoon dan versi Pentaho Anda membaca format sedikit berbeda | Bangun manual (lihat tabel di bawah). Query lengkap ada di `sql/etl/` |
| `Unknown column 'tarif_per_lb'` di t08 | DW masih memakai `tarif_per_kg` | Pakai `etl/alternatif-cr01-ditolak/t08_dim_metode_kirim.ktr`, atau jalankan `ddl.sql` versi `tarif_per_lb` |
| `Table 'dw_kelompok_7.stg_...' doesn't exist` | Staging belum dibuat | Jalankan `sql/ddl_staging.sql` |
| `Access denied for user 'root'` | MySQL memakai password | Isi password di koneksi (bagian 3.1) |
| `Duplicate entry ... for key` di dimensi | Langkah Bersihkan DW tidak jalan (misalnya satu transformasi dijalankan sendiri dua kali) | Jalankan `sql/etl/job_bersihkan_dw.sql`, lalu ulangi |
| `Cannot delete or update a parent row` | Dimensi dihapus sebelum fakta | Hapus fakta dulu (urutan di `job_bersihkan_dw.sql`) |
| Fakta kosong atau banyak key -1 | Lookup salah: tanggal atau kunci tidak cocok, atau dimensi belum terisi | Jalankan bagian C rekonsiliasi untuk tahu key mana. Bandingkan dengan `sql/etl/t10_fakta_query.sql` bagian 3 |
| Jumlah uang di fakta berselisih lebih dari 0,03 | Kolom uang di staging menjadi DOUBLE (dibuat lewat tombol SQL) | Buat ulang staging dengan `sql/ddl_staging.sql` |
| Tanggal pesanan bergeser satu hari | Koneksi sumber tidak menjalankan `SET time_zone = '+05:30'` | Periksa di koneksi sumber: Options, "SQL statements to run after connecting" |
| `Column 'berlaku_sampai' cannot be null` di Output `dim_produk` atau `dim_sales_person` (query sudah benar di MariaDB, tanpa NULL) | Pentaho tidak memindahkan tanggal `9999-12-31` sebagai tipe Date (diuji di Spoon 9.4 dengan MariaDB XAMPP) | Kolom `berlaku_mulai` dan `berlaku_sampai` di query sudah dikirim sebagai teks lewat `DATE_FORMAT(..., '%Y-%m-%d')`, dan MariaDB mengubahnya kembali menjadi `DATE`. Kalau Anda membangun manual, pakai query di `sql/etl/t02_dimensi_queries.sql` |
| Langkah fakta tidak bergerak lebih dari beberapa menit (log berhenti setelah `Output fact_penjualan_reseller ... Connected to database`) | Tabel staging tanpa index, jadi query fakta (join header, detail, customer, kurs) memindai tabel berulang-ulang di MariaDB | Jalankan empat `CREATE INDEX` di akhir `sql/ddl_staging.sql` pada staging yang sudah ada (atau jalankan ulang `ddl_staging.sql`), lalu ulangi job. Cek dengan `SHOW FULL PROCESSLIST;` untuk melihat query yang sedang berjalan |
| Margin kotor di rekonsiliasi bagian B berselisih sekitar -9.770,75 (nilai penjualan benar, biaya produk terlalu besar), dan `total_biaya_produk` semua baris bernilai bulat | Calculator `Hitung total biaya produk` memakai `jumlah_unit` (Integer) sebagai field A, sehingga Pentaho membulatkan `biaya_satuan` (BigNumber) ke bilangan bulat sebelum dikali | Field A harus `biaya_satuan` dan field B `jumlah_unit`. Sudah begitu di `etl/t10_fact_penjualan_reseller.ktr`. Jalankan ulang job, lalu bagian B rekonsiliasi |
| `Data truncated for column` di staging | Kolom teks terlalu pendek | Gunakan tipe di `sql/ddl_staging.sql` |

**Membangun manual satu transformasi** (kalau perlu):

- **Dimensi (t02 sampai t08):** seret Table input (koneksi `dw_kelompok_7`), tempel query dari `sql/etl/t02_dimensi_queries.sql`; seret Table output (tabel dimensi, **Specify database fields** dicentang, Get fields, hapus kolom yang tidak ada); hubungkan.
- **Fakta (t10):** Table input (query bagian 1 `t10_fakta_query.sql`) lalu tujuh Database lookup berantai sesuai tabel bagian 2 berkas itu (Enable cache dicentang, default -1 untuk key, 0 untuk biaya), Calculator `total_biaya_produk = jumlah_unit * biaya_satuan` (tipe BigNumber), Table output ke `fact_penjualan_reseller` (Specify database fields, 18 kolom).
- **Job:** START, t01, SQL (isi `job_bersihkan_dw.sql`, koneksi `dw_kelompok_7`, "Send one statement" dikosongkan), lalu t02 sampai t08, lalu t10, lalu Success.

## 9. Catatan konsistensi

Dua hal yang sebelumnya tidak sama antara repo dan database sudah diselaraskan:

1. **Nama kolom tarif** memakai `tarif_per_lb` di semua berkas (`sql/ddl.sql`, `docs/kamus-data.md`, `docs/mapping.md`, `docs/star-schema-v2.*`, `docs/bus-matrix.md`, skrip uji, dan `etl/t08_dim_metode_kirim.ktr`). Permintaan perubahannya ada di `docs/perubahan/CR-01.md`. Kalau sponsor menolak CR-01, kembalikan nama di berkas-berkas itu dan pakai `etl/alternatif-cr01-ditolak/t08_dim_metode_kirim.ktr`.
2. **Kolom `is_current`** ada di `dim_produk` dan `dim_sales_person`, dan sekarang tercatat di keduanya pada `docs/kamus-data.md`.

`dim_tanggal` dibuat di dalam `sql/ddl.sql` (bagian 2.0), jadi `ddl.sql` cukup dijalankan sekali dan tidak butuh skrip tanggal terpisah.
