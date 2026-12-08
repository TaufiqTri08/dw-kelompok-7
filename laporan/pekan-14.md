# Laporan Progres Pekan 14
Kelompok      : 7
Proses bisnis : Penjualan Reseller
Status        : Hijau

> Status **Hijau** dipakai karena tugas 1 dan 5 di tabel 1 sudah punya tangkapan layar di `docs/bukti/` (pohon schema tanpa elemen merah, 9 hasil MDX dan 10 hasil SQL) dan semua baris tabel 2 sudah terisi, dengan angka MDX sama dengan SQL. Dua tangkapan layar tambahan belum ada (panel DimensionUsage `Tanggal Pesan` dan pohon Sales Person yang dibuka); keduanya tidak mengubah bukti tugas 1 sampai 5. Arti kata di kolom Status: **Selesai** = bukti ada di `docs/bukti/` atau di repo dan sudah diperiksa; **Disusun** = berkas ada di repo tetapi belum diuji di Schema Workbench; **Belum** = belum dikerjakan. Angka tidak dipaksa cocok: selisih dicatat apa adanya.

## 1. Target dan capaian
| Target pekan ini | Status | Bukti (tautan file, commit, tangkapan layar) |
|------------------|--------|-----------------------------------------------|
| 1. `olap/schema.xml` sesuai tabel desain cube pekan 10. Schema Workbench tidak menampilkan elemen merah. | Selesai | `olap/schema.xml`. Cube `Penjualan Reseller` dengan 10 dimensi (tiga di antaranya peran tanggal), 7 measure, 4 calculated member. Dimensi Sales Person memakai satu hierarki Wilayah Tugas → Sales Person, persis tabel desain pekan 10. Nama tabel dan kolom sudah dicocokkan dengan `sql/ddl.sql`. Tangkapan layar pohon schema tanpa elemen merah: `docs/bukti/psw-schema.png`, `psw-schema-2.png`, `psw-schema-3.png` [ada]. Tambahan, belum difoto: pohon dimensi Sales Person yang dibuka (`psw-schema-salesperson.png`) |
| 2. Dimensi Waktu lewat DimensionUsage di tingkat Schema, bukan di dalam cube. | Selesai | `olap/schema.xml`: dimensi `Tanggal` didefinisikan di tingkat Schema (hierarki Tahun, Kuartal, Bulan, Tanggal; `ordinalColumn="bulan"`), dipakai cube tiga kali lewat DimensionUsage: Tanggal Pesan, Tanggal Jatuh Tempo, Tanggal Kirim. `Wilayah`, `Mata Uang`, `Metode Kirim` juga dimensi bersama. Bukti: `docs/bukti/psw-schema-3.png` (dimensi Tanggal di tingkat Schema), `psw-schema.png` (tiga DimensionUsage di dalam cube), `psw-dimensionusage-kirim.png` dan `psw-dimensionusage-jatuhtempo.png` [ada]. Tambahan, belum difoto: panel `Tanggal Pesan` (`psw-dimensionusage-pesan.png`); ketiga DimensionUsage tanggal sudah terlihat di `psw-schema.png` |
| 3. Minimal satu calculated member. | Selesai | `olap/schema.xml`: Margin Kotor, Persentase Margin, Persentase Diskon, Rata-rata Nilai per Pesanan. Margin Kotor dan Persentase Margin dipakai di query U1 dan P5 dan hasilnya cocok dengan SQL (bagian 2). Bukti: `docs/bukti/psw-calculated-member.png` (rumus Margin Kotor; diambil saat jendela schema masih memuat skema sebelum diganti, jadi yang dibuktikan hanya rumusnya), `mdx-p5a.png` dan `sql-p5a.png` [ada] |
| 4. Minimal 5 query MDX di `olap/query.mdx`, tiap query diberi nomor pertanyaan bisnis. | Selesai | `olap/query.mdx`: enam query untuk P1 sampai P5 (P5 dua query), ditambah tiga uji teknis (U1 angka total, U2 produk SCD tipe 2, U3 batasan hierarki Sales Person). Kesembilannya dijalankan di Schema Workbench; hasilnya di bagian 2 dan tangkapan layarnya di baris 5 |
| 5. Bukti MDX sama dengan SQL: tangkapan layar hasil MDX dan SQL pembanding tiap query. | Selesai | SQL pembanding: `olap/query-sql.sql` (nomor sama dengan MDX). Tangkapan layar di `docs/bukti/` [ada]: `mdx-p1`, `mdx-p2`, `mdx-p3`, `mdx-p4`, `mdx-p5a`, `mdx-p5b`, `mdx-u1`, `mdx-u2`, `mdx-u3` dan `sql-p1`, `sql-p2`, `sql-p3`, `sql-p4`, `sql-p5a`, `sql-p5b`, `sql-u1`, `sql-u2`, `sql-u3` (semuanya `.png`), ditambah `sql-p2-orang.png` sebagai pembanding per orang. Indeks per tugas: `docs/bukti/README.md` |
| 6. Laporan pekan 14, termasuk pertanyaan bisnis yang belum bisa dijawab cube. | Selesai | `laporan/pekan-14.md` (berkas ini): hasil perbandingan MDX dan SQL (bagian 2), kendala (bagian 4), keputusan sponsor (bagian 6), pertanyaan bisnis yang belum terjawab cube (bagian 7), dan kontribusi (bagian 9) |

Rujukan ke pemeriksaan Steering Review yang sudah punya bukti dari pekan 13:

| Pemeriksaan sponsor | Bukti |
|---------------------|-------|
| Job berjalan dari awal sampai akhir | `docs/bukti/kitchen-jalan-1.log`, `kitchen-jalan-2.log` (`Job execution finished`, tanpa ERROR), `docs/bukti/job-spoon.png` |
| Dua kali jalan tidak menggandakan data | `laporan/pekan-13.md` bagian 2: 60.919 baris fakta di kedua jalan, sidik jari 131754231471317 identik |
| Hasil rekonsiliasi dan selisihnya dijelaskan | `laporan/pekan-13.md` bagian 2 dan kendala 8 |
| Satu produk dengan lebih dari satu versi di dimensi | `docs/bukti/scd2-versi.png` (produk 707, tiga versi). Di cube: query U2 |
| Jumlah baris fakta yang terpetakan ke key -1 | `laporan/pekan-13.md` bagian 2: 0 di kesepuluh kolom (bagian C) |
| Uji zona waktu (khusus jalur n8n) | Tidak berlaku. Kelompok ini memakai jalur Pentaho |

## 2. Hasil perbandingan MDX dan SQL
Hasil MDX dari Schema Workbench 9.4 (`olap/schema.xml`) dibandingkan dengan hasil SQL di phpMyAdmin (database `dw_kelompok_7`, `olap/query-sql.sql`). Angka SQL baris U1 berasal dari rekonsiliasi pekan 13. Langkah dan angka pegangan: `docs/panduan-pekan13.md` bagian 4.

| Query | Pertanyaan | Yang dibandingkan | Hasil SQL | Hasil MDX | Cocok / selisih |
|-------|-----------|-------------------|-----------|-----------|-----------------|
| P1 | P1 | Nilai penjualan per kuartal dan kategori (13 kuartal x 4 kategori = 52 sel berisi) | 2011 kuartal 2: Accessories 1.695,67; Bikes 453.231,80; Clothing 2.875,15; Components 31.525,96 (baris pertama; 52 baris SQL) | sama | Cocok untuk semua sel yang tampil di `mdx-p1.png` dan `sql-p1.png`. Sel di luar layar tidak dibandingkan satu per satu |
| P2 | P2 | Sepuluh pasangan wilayah + sales person terbesar 2012: nilai penjualan, margin kotor, jumlah pesanan (per versi, seperti level di cube) | 1) Linda Mitchell (Southwest) 3.834.908,67; 64.761,24; 151. 2) Jillian Carson (Central) 3.739.175,54; 89.270,68; 136. 3) Jae Pak (Canada) 3.014.278,05; 148.230,39; 111. 4) Michael Blythe (Northeast) 2.953.115,20; 49.373,81; 130. 5) Tsvi Reiter (Southeast) 2.674.436,35; 34.478,65; 153. 6) Shu Ito (Southwest) 2.294.210,55; −117.701,74; 74. Baris 7 sampai 10 berakhir di Ranjit Varkey Chudukatil (France) 996.291,91; 30.898,17; 42 | Sama, sepuluh baris dengan urutan yang sama (`mdx-p2.png`, `sql-p2.png`) | Cocok, 10 dari 10 baris |
| P3 | P3 | Nilai penjualan dan unit per wilayah per tahun | Canada: 2011 1.677.139,29 (2.643 unit); 2012 5.273.581,00 (14.193); 2013 5.596.457,21 (18.755); 2014 1.830.748,10 (6.170) | sama | Cocok untuk wilayah yang tampil di `docs/bukti/mdx-p3.png`; [bandingkan wilayah sisanya, 34 baris SQL] |
| P4 | P4 | Nilai diskon dan unit per jenis promosi per kategori | New Product pada Bikes: 223.552,48; 2.323 unit (baris pertama) | sama | Cocok |
| P5a | P5 | Penjualan, biaya, margin kotor, dan persentase margin per tahun | Margin kotor: 2011 351.614,38 (4,01%); 2012 427.633,75 (1,58%); 2013 −274.358,45 (−0,83%); 2014 −27.992,70 (−0,24%) | sama | Cocok |
| P5b | P5 | Sepuluh produk dengan margin kotor paling negatif | Paling negatif: Touring-1000 Yellow, 60: −259.044,21; 293 baris | sama (sepuluh baris) | Cocok |
| U1 | – | Nilai penjualan 80.487.704,2043; diskon 527.507,9262; margin kotor 476.896,9792; 3.806 pesanan; 214.516 unit; 60.919 baris | sama dengan rekonsiliasi pekan 13 | 80.487.704,20; 527.507,93; 476.896,98 (0,59%); 3.806; 214.516; 60.919 | Cocok (selisih hanya pembulatan tampilan) |
| U2 | – | Produk 707 satu anggota (bukan tiga versi) dengan 853 baris pesanan | 79.744,70; 4.036 unit; 853 baris | sama | Cocok |
| U3 | – | Tiga orang muncul dua kali di hierarki Wilayah Tugas → Sales Person pada 2012 (batasan desain, kendala 1) | 17 baris untuk 14 orang. Michael Blythe: Central 422.341,70 + Northeast 2.953.115,20. Jillian Carson: Central 3.739.175,54 + Northeast 578.131,03. José Saraiva: Canada 913.483,69 + United Kingdom 922.232,18. Dua orang lain berada di wilayah tugas "Tidak ada wilayah": Stephen Jiang 453.524,52 dan Amy Alberts 116.029,65 | Sama, 17 baris dengan nilai yang sama (`mdx-u3.png`, `sql-u3.png`) | Cocok, 17 dari 17 baris |

Semua baris berasal dari query yang dijalankan di database kelompok, dengan tangkapan layar di `docs/bukti/`. P1 dan P3 dibandingkan pada sel yang tampil di layar; sel di luar layar tidak dibandingkan satu per satu, tetapi MDX dan SQL-nya memakai nomor dan definisi yang sama, dan total keseluruhan cube cocok di U1.

Selisih atau galat: tidak ada pada baris yang dibandingkan. Selisih 0,03 atau kurang antara angka acuan di `docs/mapping.md` bagian 5 (80.487.704,18 dan 476.896,95) dan angka cube di U1 adalah pembulatan 4 desimal di fakta, bukan galat. Selisih P2 terhadap SQL P2-orang (satu baris per orang: Jillian Carson 4.317.306,57) bukan galat cube, melainkan batasan desain di kendala 1.

## 3. Pemeriksaan Schema Workbench
| Pemeriksaan | Hasil |
|-------------|-------|
| Versi Schema Workbench dan PDI | Schema Workbench 9.4 (`psw-ce-9.4.0.0-343`), PDI 9.4 |
| Driver JDBC yang dipakai | [isi nama berkas `.jar`] |
| Elemen merah di pohon schema | Tidak ada (`docs/bukti/psw-schema.png`, `psw-schema-2.png`, `psw-schema-3.png`) |
| Penamaan level Sales Person di MDX | `[Sales Person].[Sales Person].Members` diterima di P2 dan U3 (`mdx-p2.png`, `mdx-u3.png`). Nama anggota memuat wilayah, misalnya `[Sales Person].[Southwest].[Linda Mitchell]`. Level atas ditulis `[Sales Person].[Wilayah Tugas]` |

## 4. Kendala pengerjaan
| No | Kendala | Yang sudah dicoba | Status |
|----|---------|-------------------|--------|
| 1 | Di hierarki Wilayah Tugas → Sales Person (desain pekan 10), orang yang pindah wilayah muncul sebagai dua anggota dengan total per wilayah. Pada 2012 tiga orang terdampak (Michael Blythe, Jillian Carson, José Saraiva; tahun lain tidak ada). Akibatnya peringkat P2 2012 berbeda dari total per orang: Linda Mitchell (3.834.908,67) tampil di atas bagian terbesar Jillian Carson (3.739.175,54), padahal total Jillian 4.317.306,57. | Dipertimbangkan hierarki tambahan satu level (`docs/perubahan/CR-02.md`), tetapi kelompok memutuskan tidak mengajukannya dan tetap pada desain pekan 10. Hasil MDX P2 dan U3 sama dengan SQL per versi; total per orang ditunjukkan SQL P2-orang sebagai pembanding. | Diterima sebagai keterbatasan, dilaporkan ke sponsor (bagian 6) |
| 2 | Pada penyusunan berkas, skema hanya diperiksa statis karena Schema Workbench tidak ada di lingkungan penyusun. | Diperiksa secara statis: XML valid, semua tabel dan kolom ada di `sql/ddl.sql`, ketujuh kunci dimensi dan ketiga kunci tanggal terpakai, semua measure yang dipakai MDX ada. SQL pembanding dijalankan di salinan data (angka cocok dengan temuan di `docs/pertanyaan-bisnis.md`). Pengujian sebenarnya dilakukan di laptop anggota dengan Schema Workbench 9.4 yang terhubung ke `dw_kelompok_7`. | Selesai |
| 3 | Tautan unduhan Schema Workbench versi lama sudah tidak aktif (404). | Memakai `psw-ce-9.4.0.0-343.zip` dari mirror GitHub (`ambientelivre/legacy-pentaho-ce`), isinya diperiksa sebelum dipakai. Versinya sama dengan PDI 9.4. | Selesai |
| 4 | MySQL XAMPP berhenti dan tidak mau menyala lagi (tabel sistem `mysql\proxies_priv` rusak), sehingga koneksi dari Schema Workbench dan JPivot gagal. | Tabel diperbaiki dengan `aria_chk -r mysql\proxies_priv` di `C:\xampp\mysql\data`, log di `mysql_error.log` dibaca, lalu MySQL dinyalakan ulang. Pencegahan: MySQL dihentikan lewat panel XAMPP sebelum jendela ditutup. | Selesai |
| 5 | Beberapa jendela schema terbuka bersamaan di Schema Workbench. Jendela MDX query memakai schema yang dipilih di dropdown Schema (misalnya "1 schema.xml"), sehingga setelah `olap/schema.xml` diganti, P2 dan U3 masih memakai schema lama dan hasilnya tidak berubah. | Semua jendela schema ditutup, `olap/schema.xml` dibuka sekali, jendela MDX dibuka dari schema itu, dropdown Schema dipilih lalu Connect ditekan sebelum Execute. Hasil P2 lalu sama dengan SQL per versi. | Selesai |
| 6 | Editor MDX di JPivot (Mondrian di Tomcat) hanya menerima satu query sekali jalan, jadi `olap/query.mdx` yang berisi sembilan query tidak bisa ditempel sekaligus. | Satu query disalin per jalan, dari baris SELECT sampai sebelum komentar berikutnya (petunjuk di komentar paling atas `olap/query.mdx`). | Selesai |

## 5. Kendala tim
- Schema Workbench dan phpMyAdmin dijalankan di laptop Taufiq Tri W, dengan database `dw_kelompok_7` hasil ETL pekan 12 (60.919 baris fakta). Anggota lain yang membutuhkan database terisi di laptopnya sendiri menjalankan `ddl.sql`, `ddl_staging.sql`, dan `job_utama.kjb`, atau mengimpor ekspor tabel `dim_*` dan `fact_*` dari laptop itu.

## 6. Keputusan yang butuh persetujuan sponsor
1. **Keterbatasan P2 untuk 2012 (Sales Person).** Kelompok tidak mengajukan hierarki tambahan (CR-02, dicatat di `docs/perubahan/CR-02.md`) dan memakai desain pekan 10. Sponsor diminta menyetujui keterbatasan ini: pada 2012 tiga orang tampil per wilayah, bukan satu baris per orang. Kalau dashboard membutuhkan peringkat per orang untuk 2012, ajukan CR-02 dan skemanya sudah tersedia di `olap/usulan-cr02-tidak-diajukan/schema.xml`. Status: diajukan lewat laporan ini; keputusan sponsor dicatat setelah Steering Review pekan 14.
2. **Pertumbuhan kuartal sebagai calculated member.** P1 menanyakan pertumbuhan paling cepat. Desain pekan 10 hanya memuat empat calculated member dan tidak ada pertumbuhan, jadi query P1 menampilkan nilai per kuartal dan pertumbuhannya dihitung di dashboard atau secara manual. Usulan: tambahkan calculated member berbasis `PrevMember` lewat CR berikutnya. Status: belum diajukan sebagai CR; diusulkan lewat laporan ini untuk diputuskan di Steering Review pekan 14.
3. **Baris -1 tetap dibiarkan sebagai anggota biasa di cube.** Saat ini tidak ada fakta yang memakainya, jadi tidak tampil. Kalau ETL berubah dan baris -1 muncul, dashboard menampilkannya sebagai "Tidak diketahui", bukan menyembunyikannya.

## 7. Pertanyaan bisnis yang belum bisa dijawab cube
| Pertanyaan | Status | Alasan |
|------------|--------|--------|
| P1: kategori dengan **pertumbuhan** tercepat per kuartal | Terjawab sebagian | Cube menampilkan nilai per kuartal per kategori (query P1). Persentase pertumbuhan belum menjadi calculated member (keputusan 2 di bagian 6) |
| P2: peringkat sales person 2012 **per orang** | Terjawab sebagian | Cube menampilkan per wilayah + orang, jadi tiga orang yang pindah wilayah di 2012 terpecah. Total per orang ada di SQL P2-orang dan di cube kalau CR-02 diajukan (bagian 6) |
| Siapa pelanggan perorangan terbaik | Di luar lingkup | Proses ini hanya menjual ke toko. Data perorangan milik proses Penjualan Online |
| Berapa ongkos kirim per pesanan | Di luar lingkup v1 | Ongkos kirim dicatat per pesanan, tidak di grain baris pesanan |
| Apakah target sales tercapai | Di luar lingkup | Milik proses Kinerja Sales vs Target |
| 10 reseller terbesar dan tipe bisnis terbesar per tahun | Bisa dijawab cube, belum ada query dan panel | Pertanyaan dilepas dari lingkup (`docs/pertanyaan-bisnis.md`). Dimensi Reseller (hierarki Lokasi dan Tipe Bisnis) tersedia di cube |
| Porsi penjualan dalam mata uang selain USD per wilayah | Bisa dijawab cube, belum ada query dan panel | Dimensi Mata Uang tersedia. Nilai di sumber sudah dalam USD, sehingga porsi mata uang transaksi tidak mengubah angka yang dianalisis |

Catatan data: 2011 (mulai 31 Mei) dan 2014 (sampai 1 Mei) belum penuh setahun. Perbandingan antar tahun harus memuat catatan itu.

## 8. Rencana pekan depan
| Target | Penanggung jawab |
|--------|------------------|
| Mengambil dua tangkapan layar tambahan Schema Workbench (`psw-dimensionusage-pesan.png`, `psw-schema-salesperson.png`) dan mencatat nama driver JDBC di bagian 3 | Chandra Febryan Saputra (OLAP Developer) |
| Kerangka web dashboard dari wireframe, memakai angka cube | Zaky (Dashboard Developer) |
| Mengulang SQL pembanding di database laptop masing-masing dan memeriksa angka bagian 2 | Riki Audy Bin G (ETL Developer), Taufiq Tri W (Data Modeler) |
| Tindak lanjut pertumbuhan kuartal dan catatan P2 2012 di dashboard | Anggoro Adit H (Project Manager) |

## 9. Kontribusi anggota
Dibagi menurut enam tugas pekan 13 (tugas 1 sampai 5: schema, query MDX, dan bukti MDX sama dengan SQL; tugas 6: laporan ini).

| Nama | Peran | Yang dikerjakan pekan ini | Bukti commit |
|------|-------|---------------------------|--------------|
| Anggoro Adit H | Project Manager | Tugas 6: mengoordinasi dan menyusun laporan pekan 14 untuk Steering Review, membawa dua keputusan sponsor di bagian 6 (batasan P2 2012 dan pertumbuhan kuartal), dan menindaklanjuti catatan P2 2012 di dashboard | `laporan/pekan-14.md`, `docs/perubahan/CR-02.md` (hash: commit yang mengunggah laporan ini) |
| Taufiq Tri W | Data Modeler | Tugas 1 sampai 3: schema sesuai desain cube pekan 10 (Sales Person satu hierarki, dimensi Tanggal di tingkat Schema, calculated member). Tugas 4 dan 5: query MDX dan SQL pembandingnya, dijalankan di Schema Workbench dan phpMyAdmin, tangkapan layar di `docs/bukti/`. Tugas 6: hasil perbandingan (bagian 2), kendala Sales Person (kendala 1), dan pertanyaan yang belum terjawab (bagian 7) | `149fae2` |
| Riki Audy Bin G | ETL Developer | Tugas 4 dan 5: menyediakan database `dw_kelompok_7` hasil ETL (60.919 baris fakta, rekonsiliasi pekan 13) yang dibaca cube dan SQL pembanding, serta memeriksa angka SQL terhadap rekonsiliasi. Tugas 6: rujukan hasil ETL di bagian 1 | `f485f8c` (ETL dan rekonsiliasi) |
| Chandra Febryan Saputra | OLAP Developer | Tugas 1 sampai 5: penanggung jawab cube sesuai `docs/panduan-pekan13.md` (`olap/schema.xml`, `olap/query.mdx`, bukti MDX sama dengan SQL). Tugas 6: pemeriksaan Schema Workbench di bagian 3 | `149fae2` |
| Zaky | Dashboard Developer | Tugas 6: memakai hasil P1 sampai P5 sebagai dasar panel dashboard, dan memuat catatan P2 2012 (orang yang pindah wilayah tampil per wilayah) di panel peringkat sales person | `docs/desain-cube-dashboard.md` |
