# Laporan Progres Pekan 14
Kelompok      : 7
Proses bisnis : Penjualan Reseller
Status        : Hijau


## 1. Target dan capaian
| Target pekan ini | Status | Bukti (tautan file, commit, tangkapan layar) |
|------------------|--------|-----------------------------------------------|
| 1. `olap/schema.xml` sesuai tabel desain cube pekan 10. Schema Workbench tidak menampilkan elemen merah. | Selesai | https://github.com/TaufiqTri08/dw-kelompok-7/blob/743172313e2b3a3d76c5b30e6d4a5530daec96bf/docs/bukti/psw-schema-2.png |
| 2. Dimensi Waktu lewat DimensionUsage di tingkat Schema, bukan di dalam cube. | Selesai | https://github.com/TaufiqTri08/dw-kelompok 7/blob/743172313e2b3a3d76c5b30e6d4a5530daec96bf/docs/bukti/psw-schema-3.png |
| 3. Minimal satu calculated member. | Selesai | https://github.com/TaufiqTri08/dw-kelompok-7/blob/743172313e2b3a3d76c5b30e6d4a5530daec96bf/docs/bukti/psw-calculated-member.png |
| 4. Minimal 5 query MDX di `olap/query.mdx`, tiap query diberi nomor pertanyaan bisnis. | Selesai | https://github.com/TaufiqTri08/dw-kelompok-7/blob/743172313e2b3a3d76c5b30e6d4a5530daec96bf/olap/query.mdx |
| 5. Bukti MDX sama dengan SQL: tangkapan layar hasil MDX dan SQL pembanding tiap query. | Selesai | https://github.com/TaufiqTri08/dw-kelompok-7/blob/743172313e2b3a3d76c5b30e6d4a5530daec96bf/docs/bukti/mdx-p1.png |
| 6. Laporan pekan 14, termasuk pertanyaan bisnis yang belum bisa dijawab cube. | Selesai | commit |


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

Selisih atau galat: tidak ada pada baris yang dibandingkan. Selisih 0,03 atau kurang antara angka acuan di `docs/mapping.md` bagian 5 (80.487.704,18 dan 476.896,95) dan angka cube di U1 adalah pembulatan 4 desimal di fakta, bukan galat. Selisih P2 terhadap SQL P2-orang (satu baris per orang: Jillian Carson 4.317.306,57) bukan galat cube, melainkan batasan desain di kendala 1.

## 3. Pemeriksaan Schema Workbench
| Pemeriksaan | Hasil |
|-------------|-------|
| Versi Schema Workbench dan PDI | Schema Workbench 9.4 (`psw-ce-9.4.0.0-343`), PDI 9.4 |
| Elemen merah di pohon schema | Tidak ada (`docs/bukti/psw-schema.png`, `psw-schema-2.png`, `psw-schema-3.png`) |
| Penamaan level Sales Person di MDX | `[Sales Person].[Sales Person].Members` diterima di P2 dan U3 (`mdx-p2.png`, `mdx-u3.png`). Nama anggota memuat wilayah, misalnya `[Sales Person].[Southwest].[Linda Mitchell]`. Level atas ditulis `[Sales Person].[Wilayah Tugas]` |

## 4. Kendala pengerjaan
| No | Kendala | Yang sudah dicoba | Status |
|----|---------|-------------------|--------|
| 1 | Tautan unduhan Schema Workbench versi lama sudah tidak aktif (404). | Memakai `psw-ce-9.4.0.0-343.zip` dari mirror GitHub (`ambientelivre/legacy-pentaho-ce`), isinya diperiksa sebelum dipakai. Versinya sama dengan PDI 9.4. | Selesai |
| 2 | MySQL XAMPP berhenti dan tidak mau menyala lagi (tabel sistem `mysql\proxies_priv` rusak), sehingga koneksi dari Schema Workbench dan JPivot gagal. | Tabel diperbaiki dengan `aria_chk -r mysql\proxies_priv` di `C:\xampp\mysql\data`, log di `mysql_error.log` dibaca, lalu MySQL dinyalakan ulang. Pencegahan: MySQL dihentikan lewat panel XAMPP sebelum jendela ditutup. | Selesai |

## 5. Kendala tim


## 6. Keputusan yang butuh persetujuan sponsor


## 7. Pertanyaan bisnis yang belum bisa dijawab cube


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
| Anggoro Adit H | Project Manager | Tugas 6: mengoordinasi dan menyusun laporan pekan 14 untuk Steering Review, membawa dua keputusan sponsor di bagian 6 (batasan P2 2012 dan pertumbuhan kuartal), dan menindaklanjuti catatan P2 2012 di dashboard | commit |
| Taufiq Tri W | Data Modeler | Tugas 1 sampai 3: schema sesuai desain cube pekan 10 (Sales Person satu hierarki, dimensi Tanggal di tingkat Schema, calculated member). Tugas 4 dan 5: query MDX dan SQL pembandingnya, dijalankan di Schema Workbench dan phpMyAdmin, tangkapan layar di `docs/bukti/`. Tugas 6: hasil perbandingan (bagian 2), kendala Sales Person (kendala 1), dan pertanyaan yang belum terjawab (bagian 7) | commit |
| Riki Audy Bin G | ETL Developer | Tugas 4 dan 5: menyediakan database `dw_kelompok_7` hasil ETL (60.919 baris fakta, rekonsiliasi pekan 13) yang dibaca cube dan SQL pembanding, serta memeriksa angka SQL terhadap rekonsiliasi. Tugas 6: rujukan hasil ETL di bagian 1 | commit |
| Chandra Febryan Saputra | OLAP Developer | Tugas 1 sampai 5: penanggung jawab cube sesuai `docs/panduan-pekan13.md` (`olap/schema.xml`, `olap/query.mdx`, bukti MDX sama dengan SQL). Tugas 6: pemeriksaan Schema Workbench di bagian 3 | commit |
| Zaky | Dashboard Developer | Tugas 6: memakai hasil P1 sampai P5 sebagai dasar panel dashboard, dan memuat catatan P2 2012 (orang yang pindah wilayah tampil per wilayah) di panel peringkat sales person | commit |
