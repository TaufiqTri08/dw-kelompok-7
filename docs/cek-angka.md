# Bukti angka sama: Dashboard, Analysis, Eksplorasi, OLAP view, dan SQL

Kelompok 7 | Penjualan Reseller | Pertemuan 14

Tugas 6 pertemuan 14: angka yang tampil di Dashboard, Analysis, dan Eksplorasi harus sama dengan angka di OLAP view dan dengan SQL
langsung ke data warehouse (`dw_kelompok_7`). Satu angka, empat tempat, per tahun. Kalau ada yang beda, penyebabnya
dicatat, tidak dipaksa sama.

## Status bukti (2026-12-07)

| Bukti | Status |
|-------|--------|
| `cek-angka.php`, jalan 1 (77 pemeriksaan, 0 BEDA) | Selesai. Keluaran utuh: `docs/bukti/cek-angka-jalan-1.txt` |
| Analysis: tabel per tahun cocok dengan SQL dan OLAP | Selesai. `docs/bukti/cek-analysis-tahun.png` |
| OLAP view `ringkasan`: total dan per tahun cocok dengan SQL | Selesai. `docs/bukti/cek-olap-ringkasan.png` |
| Dashboard P1 sampai P4 tampil dengan data asli | Selesai (gambar, tanpa angka tertulis). `docs/bukti/cek-dashboard-p1-p2.png`, `cek-dashboard-p3-p4.png` |
| `cek-angka.php`, jalan 2 (versi baru: P1 per kuartal dan P2 sales person ikut diperiksa, label Eksplorasi E1 sampai E4) | **Belum.** Jalankan setelah paket ini disalin, tempel di bagian "Hasil" |
| Uji akun baca saja (`DELETE` ditolak, galat 1142) | **Belum** untuk instance MySQL yang baru. `tools\buat-akun-baca.php` mencetaknya |
| OLAP view per panel selain `ringkasan` (15 query terpanggil semua `200 OK`, isinya belum dibandingkan satu per satu) | Sebagian |

Dashboard (kartu KPI dan panel margin per tahun) tidak difoto sebagai angka tertulis. Angkanya berasal dari fungsi API yang sama dengan yang
diperiksa `cek-angka.php`, jadi kolom Dashboard di bawah memakai angka API itu, dan ditandai begitu.

## Cara mengambil sisa buktinya (sekitar 5 menit)

1. **SQL mandiri dan API sekaligus.** Di cmd, folder `dashboard`: `php cek-angka.php`. Skrip membandingkan fungsi yang dipakai
   Dashboard dan Analysis dengan SQL yang ditulis langsung ke tabel fakta, lalu mencetak OK atau BEDA per baris dan tabel
   "Per tahun" di akhir. Tempel keluarannya di bagian "Hasil" paling bawah.
2. **Akun baca saja.** Di cmd, folder repo: `php tools\buat-akun-baca.php`. Dua baris terakhirnya (`Baris fakta terbaca ... OK`, `DELETE ditolak, galat 1142  OK`) adalah buktinya.
3. **Eksplorasi.** Buka `eksplorasi.html` tanpa filter, buka blok "Cara cek angka ini" di tiap grafik, jalankan SQL-nya di phpMyAdmin (Tabel 4).
4. **OLAP view lain (opsional).** Buka `margin_tahun` lewat tombol "Telusuri di OLAP view" di Dashboard. Angka per tahunnya harus sama dengan `ringkasan` (Tabel 2).
5. Selisih sampai 0,01 per sel adalah pembulatan tampilan (OLAP 2 desimal, API menyimpan 4 desimal).

## Tabel 1. Total keseluruhan

Acuan: rekonsiliasi pekan 13 (`laporan/pekan-13.md` bagian 2). Kolom SQL dan Dashboard/API dari `cek-angka.php` jalan 1; kolom Analysis dan OLAP dari tangkapan layar.

| Angka | Acuan pekan 13 | SQL mandiri (`cek-angka.php`) | Dashboard (fungsi API yang sama, semua tahun) | Analysis (jumlah empat tahun) | OLAP view (`ringkasan`, baris Semua Tanggal) | Selisih terbesar |
|-------|---------------|-----------------------|-----|-----|-----|-----|
| Nilai penjualan (USD) | 80.487.704,18 | 80.487.704,2043 | 80.487.704,2043 | 80.487.704 (jumlah tabel per tahun, dibulatkan USD) | 80.487.704,20 | 0,02 (pembulatan, lihat catatan) |
| Nilai diskon (USD) | 527.507,91 | 527.507,9262 | 527.507,9262 | tidak ada di tabel per tahun | 527.507,93 | 0,02 |
| Margin kotor (USD) | 476.896,95 | 476.896,9792 | 476.896,9792 | 476.897 (jumlah tabel per tahun) | 476.896,98 | 0,03 |
| Persentase margin | 0,59% | 0,59% | 0,59% | tidak ditampilkan sebagai total | 0,59% | 0 |
| Jumlah pesanan | 3.806 | 3.806 | 3.806 | 3.806 (406 + 1.172 + 1.598 + 630) | 3.806 | 0 |
| Jumlah unit | 214.516 | 214.516 | 214.516 | tidak ada di tabel per tahun | 214.516 | 0 |
| Jumlah baris pesanan | 60.919 | 60.919 | 60.919 | tidak ada di tabel per tahun | 60.919 (laporan pekan 14; kolom terpotong di tangkapan layar) | 0 |

Selisih acuan dan cube sampai 0,03 adalah pembulatan 4 desimal di fakta (dijelaskan di laporan pekan 13 dan 14): acuan pekan 13 dihitung dari
sumber dengan pembulatan lain. Selisih antara SQL mandiri dan fungsi API: 0,0000 pada semua baris (`cek-angka-jalan-1.txt`).
Jumlah per tahun di OLAP: nilai diskon 4.439,95 + 186.595,62 + 299.571,67 + 36.900,69 = 527.507,93; unit 11.687 + 65.836 + 102.829 + 34.164 = 214.516.

## Tabel 2. Margin kotor per tahun (P5 bagian 1)

Pasangan di Dashboard: panel "Margin kotor per tahun". Di Analysis: bagian Waktu. Di OLAP view: query `ringkasan` (dan `margin_tahun`).
Angka acuan dari laporan pekan 14 (P5a), yang sudah cocok antara MDX dan SQL di pekan 14.

| Tahun | Margin kotor acuan (SQL pekan 14) | % margin acuan | `cek-angka.php` (SQL = API) | Analysis (tabel per tahun) | OLAP view `ringkasan` | Selisih terbesar |
|-------|-----------------|------|----|----|----|----|
| 2011 | 351.614,38 | 4,01% | 351.614,3764 (4,01%) | 351.614 (4,01%) | 351.614,38 (4,01%) | 0,004 |
| 2012 | 427.633,75 | 1,58% | 427.633,7522 (1,58%) | 427.634 (1,58%) | 427.633,75 (1,58%) | 0,002 |
| 2013 | −274.358,45 | −0,83% | −274.358,4458 (−0,83%) | −274.358 (−0,83%) | −274.358,45 (−0,83%) | 0,004 |
| 2014 | −27.992,70 | −0,24% | −27.992,7036 (−0,24%) | −27.993 (−0,24%) | −27.992,70 (−0,24%) | 0,004 |
| Jumlah | 476.896,98 | 0,59% | 476.896,9792 (0,59%) | tidak ada baris jumlah | 476.896,98 (0,59%) | 0,001 |

Selisih kolom OLAP terhadap SQL paling besar 0,004: pembulatan tampilan OLAP ke 2 desimal. Analysis menampilkan dolar bulat, jadi selisihnya
sampai 0,5 (contoh 351.614,38 tampil 351.614). Kolom Dashboard tidak difoto: panel "Margin kotor per tahun" memakai fungsi API yang sama dengan kolom `cek-angka.php`.

Nilai penjualan per tahun (`cek-angka.php` = Analysis = OLAP): 2011 8.778.551,9996 (8.778.552 / 8.778.552,00); 2012 27.133.701,3839 (27.133.701 / 27.133.701,38);
2013 32.890.351,7375 (32.890.352 / 32.890.351,74); 2014 11.685.099,0833 (11.685.099 / 11.685.099,08). Jumlah pesanan per tahun: 406, 1.172, 1.598, 630 di ketiganya.

Catatan membaca: 2011 hanya mulai 31 Mei dan 2014 berhenti 1 Mei, jadi keduanya tahun sebagian. Dashboard memberi catatan itu
di bawah panel, dan Analysis menandai keduanya dengan bintang. Angka margin per tahun di atas bukan untuk dibandingkan antartahun begitu saja.

## Tabel 3. Angka per panel (satu per pertanyaan bisnis)

| Panel | Dashboard menampilkan | OLAP view | SQL pembanding (`olap/query-sql.sql`) | Angka acuan (laporan pekan 14) | Cocok? |
|-------|----------------------|-----------|-------------------|-----------|--------|
| P1 | Nilai penjualan per kuartal per kategori | `waktu_kuartal` | P1 | 2011 kuartal 2: Accessories 1.695,67; Bikes 453.231,80; Clothing 2.875,15; Components 31.525,96 | Tampil benar di Dashboard (empat garis, kuartal awal dan akhir bertanda bintang). Pemeriksaan angka per sel baru ada di `cek-angka.php` versi baru: **menunggu jalan 2** |
| P2 | Sepuluh sales person terbesar 2012 (centang "Gabungkan per orang" mati = per versi, sama dengan cube) | `sales_person` | P2 (per versi), P2-orang (per orang) | Peringkat 1: Linda Mitchell (Southwest) 3.834.908,67 | Dashboard (tanpa filter tahun) menampilkan Linda Mitchell (Southwest) di peringkat 1, lalu Jae Pak (Canada) dan Tsvi Reiter (Southeast). Nilai 2012 per orang dan per versi: **menunggu jalan 2** |
| P3 | Penjualan per wilayah, bisa difilter tahun | `wilayah` | P3 | Canada: 2011 1.677.139,29; 2012 5.273.581,00; 2013 5.596.457,21; 2014 1.830.748,10 | Jumlah semua wilayah = total, per tahun dan semua tahun: OK. Jumlah tahun per wilayah = batang, sepuluh wilayah: OK (Canada 14.377.925,5965 = 1.677.139,29 + 5.273.581,00 + 5.596.457,21 + 1.830.748,10 dibulatkan) |
| P4 | Nilai diskon per jenis promosi per kategori | `promosi` | P4 | New Product pada Bikes: 223.552,48 (2.323 unit) | Jumlah semua sel diskon = total diskon 527.507,9262: OK. Dashboard menampilkan New Product 2.323 unit (sama dengan acuan), batang Bikes sekitar $223 rb |
| P5 | Margin kotor per tahun dan produk di bawah biaya | `margin_tahun`, `produk_bawah_biaya` | P5 bagian 1 dan 2 | Produk paling negatif: Touring-1000 Yellow, 60: −259.044,21 (293 baris) | Margin per tahun: Tabel 2. Sepuluh produk teratas (nomor dan nilai) sama dengan SQL, peringkat 1 produk 957 = −259.044,2133. Analysis menyebut Touring-1000 Yellow, 60 (−$259.044): sama |

Catatan P2: Dashboard punya dua cara baca (pilih tahun 2012 di filter untuk membandingkan dengan acuan). Per versi (centang mati) angkanya sama dengan cube, termasuk tiga orang yang
muncul dua kali karena pindah wilayah. Per orang (centang hidup) angkanya sama dengan SQL P2-orang dan menjadi acuan kebenaran
bisnis. Selisih keduanya bukan galat, melainkan batasan hierarki yang dicatat di laporan pekan 14 (kendala P2 dan U3).

Catatan produk di bawah biaya: Dashboard dan SQL mengelompokkan per `produk_id` (semua versi biaya SCD tipe 2 dijumlahkan),
sama dengan level Produk di cube.

## Tabel 4. Laman Eksplorasi (E1 sampai E4)

Eksplorasi adalah pertanyaan lanjutan di luar lima pertanyaan bisnis (`docs/eksplorasi.md`). Sebelumnya bernama P6 sampai P9; diganti E1 sampai E4 supaya
nomor P tidak bentrok dengan lima pertanyaan di `docs/pertanyaan-bisnis.md`. Keluaran `cek-angka.php` jalan 1 masih memakai label lama (P6 sampai P9), isinya sama.

Tiap grafik di `eksplorasi.html` punya blok **Cara cek angka ini** berisi SQL yang sudah memakai filter yang sedang dipilih.
Jalankan SQL itu di phpMyAdmin dan bandingkan dengan kalimat temuan di atas grafik. `cek-angka.php` bagian 7 memeriksa hal yang sama tanpa filter.

| Grafik | Angka (tanpa filter), dari `cek-angka.php` jalan 1 | SQL di blok Cara cek | OLAP view | `cek-angka.php` | Cocok? |
|--------|-------------------------------|----------------------|-----------|-----------------|--------|
| E1 Pareto | 635 reseller; porsi 20% reseller teratas 0,6668 (66,68%); jumlah semua reseller 80.487.704,2043 | (belum dijalankan di phpMyAdmin) | `reseller_pareto`: 20 baris teratas sama dengan tabel di bawah grafik (belum dibandingkan) | OK, 3 baris | SQL = API; laman dan OLAP belum |
| E2 Waterfall | Periode 2013-01-28 sampai 2013-12-31: nilai 32.890.351,7375, margin −274.358,4458; periode lalu 2012-01-28 sampai 2012-12-31: nilai 25.232.912,4535, margin 357.325,3624 | (belum dijalankan) | `perubahan_kategori`: dua kolom tahun (belum dibandingkan) | OK, 4 baris | SQL = API. Narasi Analysis memuat angka yang sama (32.890.352; 25.232.912; margin −274.358 lawan 357.325; `docs/bukti/cek-analysis-grafik.png`). Laman Eksplorasi dan OLAP belum |
| E3 Sebaran | 3.806 pesanan di semua pita; pesanan rugi (Semua tipe) 1.630 | (belum dijalankan) | tidak ada (cube tidak punya dimensi nomor pesanan) | OK, 3 baris | SQL = API; laman belum |
| E4 Sankey | Jumlah semua jalur = total nilai 80.487.704,2043 dan total margin 476.896,9792 | (belum dijalankan) | `arus`: baris yang sama (belum dibandingkan) | OK, 2 baris | SQL = API; laman dan OLAP belum |

Jumlah semua jalur E4 dan jumlah semua reseller E1 sama dengan total nilai penjualan di Tabel 1 (80.487.704,2043): terbukti di `cek-angka.php`.
Tiga kolom yang masih kosong di atas tidak menghalangi demo; kalau ada waktu, isi dari blok "Cara cek angka ini" dan query OLAP `reseller_pareto`, `perubahan_kategori`, `arus`.

## Hasil `cek-angka.php`

**Jalan 1** (2026-12-07, laptop Taufiq, MariaDB 10.4.32 sesudah dibangun ulang, data asli): `77 pemeriksaan, 0 BEDA`. Keluaran utuh: `docs/bukti/cek-angka-jalan-1.txt`.
Baris terakhirnya:

```
77 pemeriksaan, 0 BEDA.

Per tahun (bandingkan dengan OLAP view: ringkasan dan margin_tahun)
Tahun     Nilai penjualan        Total biaya       Margin kotor   % margin    Pesanan
2011         8.778.552,00       8.426.937,62         351.614,38      4,01%        406
2012        27.133.701,38      26.706.067,63         427.633,75      1,58%      1.172
2013        32.890.351,74      33.164.710,18        -274.358,45     -0,83%      1.598
2014        11.685.099,08      11.713.091,79         -27.992,70     -0,24%        630
Total       80.487.704,20      80.010.807,23         476.896,98      0,59%      3.806
```

**Jalan 2** (versi baru yang memeriksa juga P1 per kuartal dan P2 sales person; label Eksplorasi sudah E1 sampai E4). Tempel keluarannya di sini sesudah dijalankan:

```
(tempel di sini)
```

**Uji akun baca saja** (`tools\buat-akun-baca.php`), tempel dua baris terakhirnya:

```
(tempel di sini)
```

## Kalau ada angka yang beda

1. Cek dulu filter. Dashboard memulai tanpa filter (semua tahun, semua wilayah). Hasil MDX bawaan juga semua tahun.
2. Cek tahun sebagian (2011 dan 2014). Perbandingan "dengan tahun lalu" di Dashboard hanya memakai periode yang sama.
3. Cek pembulatan. Selisih 0,01 per sel normal. Selisih 0,03 pada total sudah dijelaskan di laporan pekan 13.
4. Selisih lebih besar: jalankan SQL pembanding di `olap/query-sql.sql` untuk bagian yang bersangkutan. Kalau SQL dan Dashboard sama
   tetapi OLAP beda, periksa schema dan pemetaan kolom. Kalau SQL dan OLAP sama tetapi Dashboard beda, periksa `dashboard/api/fungsi.php`.
5. Catat selisih apa adanya di laporan pekan 15. Jangan mengubah angka supaya kelihatan cocok.
