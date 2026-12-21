# Skrip Video Paparan Akhir Proyek Data Warehouse

| Keterangan | Detail |
|---|---|
| **Judul Video (Wajib)** | `DW Kelompok 7 – Data Warehouse Penjualan Reseller Adventure Works` |
| **Kelompok / Proses Bisnis** | Kelompok 7 — Penjualan Reseller (`OnlineOrderFlag = 0`) |
| **Target Durasi** | ± 8 menit 00 detik *(syarat wajib: 5–10 menit)* |
| **Bobot Penilaian Video** | 20 poin *(Produk berjalan sesuai susunan: 10, Semua anggota tampil & bicara: 5, Durasi/audio/teks/akses tautan: 5)* |
| **Tenggat Pengumpulan (ILMU2)** | Selasa, 22 Desember 2026, pukul 16.00 WIB *(diunggah oleh PM)* |

---

## 1. Pembagian Pembicara & Alur Waktu

| No | Bagian | Waktu | Durasi | Pembicara (Peran) | Fokus Rubrik |
|---|---|---|---|---|---|
| 1 | **Pembuka** | 0:00 – 1:00 | ± 1 menit | Anggoro Adit H *(Project Manager)* | Kelompok, anggota & peran, 5 pertanyaan bisnis |
| 2 | **Desain Star Schema** | 1:00 – 2:05 | ± 1 menit | Taufiq Tri W *(Data Modeler)* | Grain, fakta, dimensi, measure, 1 keputusan desain penting |
| 3 | **ETL & Rekonsiliasi** | 2:05 – 3:45 | ± 1 mnt 40 dtk | Riki Audy Bin G *(ETL Developer)* | Jalankan job dari awal, jumlah baris & rekonsiliasi |
| 4A | **Dashboard** | 3:45 – 4:45 | ± 1 menit | Muhammad Zakky Ulil Amry *(Dashboard Developer)* | 5 pertanyaan bisnis (P1–P5) & filter global |
| 4B | **Analysis** | 4:45 – 5:45 | ± 1 menit | Taufiq Tri W *(Data Modeler)* | Temuan utama + angka dari API (`data-v` & `data-expect`), rekomendasi |
| 5 | **OLAP View** | 5:45 – 7:05 | ± 1 mnt 20 dtk | Chandra Febryan Saputra *(OLAP Developer)* | 1 query JPivot, 1 drill-down, angka sama dengan Dashboard |
| 6 | **Penutup & Refleksi** | 7:05 – 8:00 | ± 55 detik | Anggoro Adit H *(Project Manager)* | Kendala terbesar & hal yang diubah jika proyek diulang |

---

## 2. Naskah Lengkap per Bagian

### Bagian 1 — Pembuka *(0:00 – 1:00 | Anggoro Adit H – Project Manager)*

**Arahan layar:**
- Tampilkan slide pembuka singkat (nama kelompok, daftar anggota & peran, 5 pertanyaan bisnis), lalu berpindah ke tampilan awal laman Dashboard.
- Kamera wajah pembicara tampil jelas di pojok layar.

**Naskah bicara:**
> "Assalamu'alaikum warahmatullahi wabarakatuh, selamat pagi/siang Pak Irwan. Kami dari **Kelompok 7** akan memaparkan proyek akhir Data Warehouse dengan proses bisnis **Penjualan Reseller Adventure Works** (`OnlineOrderFlag = 0`).
>
> Tim kami terdiri dari 5 orang: saya **Anggoro Adit H** sebagai Project Manager, **Taufiq Tri W** sebagai Data Modeler, **Riki Audy Bin G** sebagai ETL Developer, **Chandra Febryan Saputra** sebagai OLAP Developer, dan **Muhammad Zakky Ulil Amry** sebagai Dashboard Developer.
>
> Proyek ini dibangun dari database operasional `adventureworks2` dengan rentang data **31 Mei 2011 sampai 1 Mei 2014** untuk menjawab **5 pertanyaan bisnis utama**:
> 1. Pertumbuhan nilai penjualan kategori dan subkategori produk dari kuartal ke kuartal.
> 2. Peringkat sales person berdasarkan nilai penjualan, margin kotor, dan jumlah pesanan per tahun.
> 3. Tren nilai penjualan reseller per wilayah dan grup wilayah.
> 4. Jenis promosi dengan nilai diskon terbesar, kategori produk, dan jumlah unit terjualnya.
> 5. Produk dan kategori yang dijual di bawah biaya standar beserta total margin negatifnya per tahun.
>
> Untuk desain data warehouse-nya akan dijelaskan oleh Taufiq."

---

### Bagian 2 — Desain Star Schema *(1:00 – 2:05 | Taufiq Tri W – Data Modeler)*

**Arahan layar:**
- Tampilkan `docs/star-schema-v2.png` (perbesar agar nama tabel & relasi terbaca jelas).
- Tunjukkan sekilas `docs/bus-matrix.md` saat menyebut 7 dimensi *conformed*.

**Naskah bicara:**
> "Terima kasih Anggoro. Saya **Taufiq**, Data Modeler Kelompok 7.
>
> Ini adalah rancangan **Star Schema versi 2** yang kami implementasikan di database `dw_kelompok_7`.
> **Grain** kami dalam satu kalimat: *satu baris pada tabel `fact_penjualan_reseller` mewakili satu baris pesanan reseller, yaitu satu produk dalam satu pesanan (`sales_salesorderdetail`) yang dibuat sales person untuk satu toko reseller.*
>
> Di bagian tengah ada 1 tabel fakta dengan 5 *measure*: `jumlah_unit`, `nilai_penjualan`, `nilai_diskon`, `total_biaya_produk`, dan `harga_satuan` yang non-aditif, ditambah ukuran turunan **Margin Kotor** dan **Persentase Margin**. Fakta ini terhubung ke **8 tabel dimensi**: 7 dimensi *conformed* sesuai bus matrix kelas — yaitu `dim_tanggal` standar sponsor versi 1.0 (2.192 baris, dipakai dalam 3 peran: tanggal pesan, jatuh tempo, dan kirim), `dim_produk` standar 12 kolom, `dim_sales_person`, `dim_wilayah`, `dim_promosi`, `dim_mata_uang`, dan `dim_metode_kirim` — serta 1 dimensi khusus proses ini, yaitu `dim_reseller`. Setiap dimensi memiliki baris `-1` untuk data *Tidak diketahui*.
>
> **Keputusan desain paling penting** yang kami ambil adalah menerapkan **SCD Type 2 pada `dim_produk` dan `dim_sales_person`**. Alasannya, di data sumber ada 77 produk yang berubah biaya standarnya dan memengaruhi 14.387 baris transaksi. Jika memakai biaya terbaru, perhitungan margin pada Pertanyaan 5 akan salah. Dengan SCD Type 2 (606 versi untuk 504 produk), setiap pesanan terhubung tepat ke biaya yang berlaku pada tanggal pesan. Begitu pula 3 sales person yang pindah wilayah tetap tercatat riwayatnya dalam 20 versi.
>
> Selanjutnya, proses ETL dan rekonsiliasinya akan didemokan oleh Riki."

---

### Bagian 3 — ETL & Rekonsiliasi *(2:05 – 3:45 | Riki Audy Bin G – ETL Developer)*

**Arahan layar:**
- Buka `etl/job_utama.kjb` di Pentaho Spoon atau jalankan `Kitchen.bat` dari terminal (`cmd`).
- *(Tips editing: bagian tunggu ~2 menit boleh dipercepat/timelapse 4–8x, lalu kembalikan ke kecepatan normal saat muncul `Job execution finished` tanpa `ERROR`.)*
- Tampilkan hasil query `sql/rekonsiliasi.sql` di phpMyAdmin/DBeaver (jumlah baris fakta, angka uang, key `-1`, dan sidik jari 2x jalan).

**Naskah bicara:**
> "Saya **Riki**, ETL Developer. Di layar ini saya menjalankan `etl/job_utama.kjb` dari awal menggunakan Pentaho Kitchen.
>
> Alur job terdiri dari empat tahap: pertama `t01_ekstrak.ktr` menyalin seluruh 22 tabel sumber ke tabel staging apa adanya dengan `SET time_zone = '+05:30'` agar tanggal pesanan tidak bergeser; kedua mengosongkan tabel fakta lalu dimensi kecuali baris `-1` supaya job aman dijalankan berulang; ketiga memuat semua dimensi termasuk SCD Type 2 pada `dim_produk` dan `dim_sales_person`; dan keempat memuat `fact_penjualan_reseller` dengan *Database lookup* ke setiap dimensi serta nilai default `-1`.
>
> Job selesai tanpa *error*. Sekarang kita lihat hasil rekonsiliasi terhadap database sumber lewat `sql/rekonsiliasi.sql`:
> - Seluruh 22 tabel staging cocok dengan sumber, termasuk `stg_salesorderheader` **31.465 baris** dan `stg_salesorderdetail` **121.317 baris**.
> - Di tabel fakta terbentuk tepat **60.919 baris**, **3.806 pesanan**, dan **214.516 unit terjual**.
> - Total nilai penjualan **USD 80.487.704,20**, nilai diskon **USD 527.507,93**, dan margin kotor **USD 476.896,98** — selisih terhadap acuan sumber di bawah USD 0,03 karena pembulatan 4 desimal.
> - Baris fakta yang jatuh ke key `-1` berjumlah **0** di seluruh sepuluh foreign key.
> - Job juga sudah kami jalankan **dua kali berturut-turut** dan menghasilkan sidik jari fakta yang identik (`131754231471317`), membuktikan tidak ada data ganda.
>
> Selanjutnya, penyajian di Dashboard akan didemokan oleh Zaky."

---

### Bagian 4A — Laman Dashboard *(3:45 – 4:45 | Muhammad Zakky Ulil Amry – Dashboard Developer)*

**Arahan layar:**
- Buka `dashboard/index.html` (`http://localhost:8000`) dengan zoom 110%–125%.
- Tunjukkan 5 kartu KPI dan panel P1–P5.
- Di P2, klik centang **"Gabungkan per orang"**.
- Klik filter tahun **2013** (tunjukkan semua panel berubah dan margin 2013 negatif), lalu klik **Reset filter**.

**Naskah bicara:**
> "Saya **Zaky**, Dashboard Developer. Ini adalah laman **Dashboard** yang mengambil data dari backend `dashboard/api/api.php` dengan *parameterized query* dan akun database khusus baca (`dw_baca`), sehingga browser tidak pernah mengirim SQL secara langsung.
>
> Di bagian atas tampil 5 kartu KPI utama, diikuti kelima pertanyaan bisnis yang masing-masing diberi label nomor:
> - **P1:** nilai penjualan per kuartal per kategori, didominasi kategori Bikes.
> - **P2:** peringkat sales person terbaik, dilengkapi opsi *Gabungkan per orang* agar 3 sales person yang pindah wilayah tampil menyatu.
> - **P3:** penjualan per wilayah dan tren per tahun, dipimpin Southwest dan Canada.
> - **P4:** nilai diskon per jenis promosi, terbesar dari *Volume Discount* dan *Excess Inventory*.
> - **P5:** margin kotor per tahun dan daftar produk dengan margin paling negatif.
>
> Saat saya memilih filter tahun **2013**, seluruh visual langsung tersaring ke 2013 dan terlihat margin kotor tahun 2013 negatif **−USD 274.358**. Sekarang saya reset filter, dan untuk laman Analysis akan dijelaskan oleh Taufiq."

---

### Bagian 4B — Laman Analysis *(4:45 – 5:45 | Taufiq Tri W – Data Modeler)*

**Arahan layar:**
- Dari panel P5 di Dashboard, klik tombol **"Penjelasan di Analysis"** → halaman `analysis.html` terbuka.
- Gulir perlahan menunjukkan **Temuan utama**, bagian **Waktu** & **Produk**, **Catatan data**, dan **Rekomendasi**.
- Buka sebentar tab `analysis.html?simulasi=margin` untuk menunjukkan spanduk merah peringatan `data-expect`, lalu kembali ke tab normal.

**Naskah bicara:**
> "Dari Dashboard, satu klik langsung membawa kita ke laman **Analysis** yang bagian-bagiannya disusun mengikuti dimensi pada `schema.xml`.
>
> Temuan utama kami menunjukkan bahwa **margin kotor kanal reseller sangat tipis**: dari penjualan **USD 80,49 juta**, margin kotornya hanya **USD 476.897** atau **0,59%**, bahkan negatif pada **2013 (−USD 274.358)** dan **2014 (−USD 27.993)**. Akar masalahnya bukan semata diskon, melainkan karena **kategori terbesar yaitu Bikes (>80% penjualan) justru bermargin negatif**, dan **21.829 dari 60.919 baris pesanan** (>35%) dijual di bawah biaya standarnya.
>
> Semua angka di kalimat narasi ini bukan diketik manual, melainkan diambil langsung dari `api.php?q=analisis` melalui atribut `data-v` dan dijaga klaim arahnya dengan `data-expect`. Jika data berubah sehingga narasi tidak lagi sesuai — seperti pada tab simulasi ini — muncul spanduk merah secara otomatis. Di bawahnya juga tersedia **Catatan data** mengenai tahun parsial 2011 dan 2014 serta **5 rekomendasi** berbasis data.
>
> Sekarang kita klik tautan **Telusuri di OLAP view** untuk pembuktian di Mondrian oleh Chandra."

---

### Bagian 5 — OLAP View *(5:45 – 7:05 | Chandra Febryan Saputra – OLAP Developer)*

**Arahan layar:**
- Klik tautan *"Telusuri di OLAP view"* dari Analysis → terbuka JPivot/Mondrian di Tomcat (`http://localhost:8080/olap/`) pada query `ringkasan` atau `margin_tahun`.
- Tunjukkan angka total & per tahun di tabel pivot.
- **Klik ikon `+` (drill-down)** pada tahun **2013** hingga turun ke **Kuartal 1–4** (dan opsional ke **Bulan**).
- Sorot angka yang cocok dengan Dashboard & Analysis (serta kotak SQL pembanding).

**Naskah bicara:**
> "Saya **Chandra**, OLAP Developer. Tautan tadi langsung membuka **OLAP View** berbasis Mondrian dan JPivot di Tomcat 9 menggunakan `olap/schema.xml` yang telah kami validasi di Schema Workbench.
>
> Pada query ini, dimensi bersama `Tanggal` dipanggil lewat `DimensionUsage`, disertai *calculated member* **Margin Kotor** dan **Persentase Margin**.
>
> Sekarang saya lakukan **drill-down** pada tahun **2013** — rincian dari Kuartal 1 hingga Kuartal 4 langsung tampil secara interaktif, dan kita juga bisa menelusuri lebih dalam sampai level bulan.
>
> Jika kita cocokkan angkanya dengan Dashboard dan Analysis sebelumnya:
> - Total nilai penjualan di OLAP View adalah **80.487.704,20**, dengan **3.806 pesanan** dan **214.516 unit**.
> - Margin kotor tahun **2013** tercatat **−274.358,45 (−0,83%)**, dan total margin keseluruhan **476.896,98 (0,59%)**.
>
> Seluruh angka ini cocok dengan Dashboard, laman Analysis, maupun SQL pembandingnya. Selanjutnya penutup akan disampaikan oleh Anggoro."

---

### Bagian 6 — Penutup & Refleksi *(7:05 – 8:00 | Anggoro Adit H – Project Manager)*

**Arahan layar:**
- Klik navigasi 1 klik kembali ke **Dashboard**, lalu tampilkan sekilas halaman rilis GitHub `dw-kelompok-7` pada tag `v1.0`.

**Naskah bicara:**
> "Sebagai penutup, saya **Anggoro** menyampaikan refleksi singkat tim kami.
>
> **Kendala terbesar** selama proyek ini adalah menjaga konsistensi data lintas perangkat dan alat: mulai dari pergeseran zona waktu `−05:30` pada dump sumber, perbedaan MariaDB XAMPP terhadap skrip `dim_tanggal` recursive CTE, hingga sempat munculnya selisih margin sebesar USD 9.770 di ETL akibat urutan field *Calculator* Pentaho yang membulatkan angka. Seluruh kendala tersebut berhasil kami selesaikan dan dokumentasikan lengkap beserta bukti rekonsiliasinya.
>
> **Jika proyek ini diulang**, ada dua hal yang akan kami ubah sejak desain awal: pertama, memisahkan hierarki **Sales Person** dari **Wilayah Tugas** di cube agar peringkat per orang pada Pertanyaan 2 langsung menyatu tanpa terpecah wilayah; kedua, menambahkan *calculated member* pertumbuhan kuartal (`PrevMember`) sejak Pekan 10.
>
> Seluruh kode, dokumentasi, dan panduan menjalankan proyek dari nol tersedia di repositori GitHub Kelompok 7 pada tag rilis `v1.0`. Terima kasih atas perhatiannya, wassalamu'alaikum warahmatullahi wabarakatuh."

---

## 3. Kartu Angka Acuan (Wajib Sama di Video, PDF & Screenshot)

| Metrik | Angka Acuan |
|---|---|
| Rentang data pesanan reseller | `31 Mei 2011` s.d. `1 Mei 2014` *(2011 & 2014 tahun parsial)* |
| Jumlah baris fakta (`fact_penjualan_reseller`) | **60.919 baris** |
| Jumlah pesanan (`COUNT(DISTINCT nomor_pesanan)`) | **3.806 pesanan** |
| Jumlah unit terjual | **214.516 unit** |
| Total nilai penjualan | **USD 80.487.704,20** *(acuan sumber: 80.487.704,18; selisih pembulatan ≤ 0,03)* |
| Total nilai diskon | **USD 527.507,93** |
| Total margin kotor & persentase | **USD 476.896,98** (**0,59%**) |
| Margin kotor per tahun | 2011: **USD 351.614,38** (4,01%) · 2012: **USD 427.633,75** (1,58%) · 2013: **−USD 274.358,45** (−0,83%) · 2014: **−USD 27.992,70** (−0,24%) |
| Baris dijual di bawah biaya standar | **21.829 baris** (>35% dari 60.919 baris) |
| Dimensi SCD Type 2 | `dim_produk`: **606 versi** (+ baris `-1` = 607) dari 504 produk · `dim_sales_person`: **20 versi** (+ baris `-1` = 21) dari 17 orang |
| Baris fakta dengan key `-1` | **0 baris** di seluruh 10 kolom FK |
| Sidik jari 2x jalan Kitchen | **`131754231471317`** *(identik)* |

---

## 4. Checklist Sebelum Rekam & Upload (Target Nilai 20/20)

- [ ] **Durasi akhir 5–10 menit** *(target ideal 7–8,5 menit)*.
- [ ] **Rekaman layar produk berjalan** tampil jelas untuk Desain, ETL, Dashboard, Analysis, dan OLAP View *(bukan hanya slide)*.
- [ ] **Semua 5 anggota tampil wajahnya dan bicara** minimal di satu bagian.
- [ ] **Zoom browser 110%–125%**, suara jernih, notifikasi dimatikan, dan **`config.php` / kata sandi tidak tampil di layar**.
- [ ] **Judul video:** `DW Kelompok 7 – Data Warehouse Penjualan Reseller Adventure Works`.
- [ ] **Akses tautan:** YouTube **Unlisted / Publik** *(jangan Private)* atau Google Drive **"Siapa saja yang memiliki link" (Viewer)**.
- [ ] **Uji tautan di jendela penyamaran (*Incognito*):** pastikan video langsung bisa diputar tanpa permintaan akses.
- [ ] **Pengumpulan di ILMU2 (sebelum Selasa, 22 Des 2026 pukul 16.00 WIB):** PM mengunggah `DW-Kelompok-7-Laporan-Akhir.pdf` dan menempelkan tautan video + tautan repositori (`v1.0`) di kolom teks pengumpulan.
