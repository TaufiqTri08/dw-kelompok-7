# Dashboard, Analysis, Eksplorasi, dan OLAP view: Penjualan Reseller (Kelompok 7)

Empat laman satu situs, semuanya membaca data warehouse `dw_kelompok_7`. Dari satu laman, laman lain terbuka dengan satu klik.

| Laman | Berkas | Isinya |
|-------|--------|--------|
| Dashboard | `dashboard/index.html` | Tata letak mengikuti wireframe v3: pita navigasi, judul, 5 kartu KPI, bar filter aktif, pita gelap P5 (produk di bawah biaya dan margin per tahun), lalu P1 dan P2, P3 dan P4. Klik batang untuk menyaring |
| Analysis | `dashboard/analysis.html` | Temuan, penjelasan per bagian schema, rekomendasi, catatan data, penjelajah pesanan |
| Eksplorasi | `dashboard/eksplorasi.html` | Pertanyaan lanjutan E1 sampai E4: Pareto reseller, waterfall perubahan per kategori, sebaran margin per pesanan, Sankey kategori → negara → tipe reseller. Tiap grafik punya SQL pengecek |
| OLAP view | `olap/web/` (jalan di Tomcat) | 15 query MDX di tabel pivot Mondrian dan JPivot, drill down, putar, ekspor |

```
 Browser ──► PHP (localhost:8000)  index.html, analysis.html, api/api.php ──► MySQL dw_kelompok_7 (akun dw_baca, hanya baca)
        └──► Tomcat (localhost:8080/olap/)  JPivot + Mondrian ──────────────► MySQL dw_kelompok_7 (akun dw_baca, hanya baca)
```

Isi folder:

```
dashboard/
├─ index.html, analysis.html,     tiga laman statis, mengambil angka dari api/api.php
│  eksplorasi.html
├─ assets/                        app.js, app.css (bersama), dashboard.css (tata letak Dashboard), config.js (alamat API dan OLAP)
├─ api/api.php, fungsi.php,       backend: nama query lewat ?q=, nilai filter lewat parameter, tanpa SQL dari browser
│  fungsi_eksplorasi.php          (fungsi_eksplorasi.php berisi query laman Eksplorasi)
├─ api/config.example.php         contoh koneksi. Salin menjadi config.php (config.php TIDAK ikut Git)
├─ cek-angka.php                  bukti angka API sama dengan SQL mandiri (terminal)
olap/
├─ schema.xml                     satu-satunya sumber schema (dari Schema Workbench)
├─ queries.json                   daftar 15 query MDX: judul, deskripsi, pasangan SQL, MDX
├─ buat_query.py                  membuat berkas JSP dari queries.json (opsional, hasilnya sudah ada di olap/web)
└─ web/                           lapisan yang ditaruh di atas aplikasi `olap` dosen: index.jsp, view.jsp, css, WEB-INF
sql/baca-dashboard.sql            membuat akun dw_baca (hanya SELECT)
docs/cek-angka.md                 tabel bukti angka sama
docs/latihan-demo.md              skenario demo dan daftar periksa
```

## Menjalankan dari nol (Windows, XAMPP)

Langkah 1 sampai 3 menyiapkan data. Kalau database `dw_kelompok_7` sudah berisi hasil ETL pekan 12, lanjut ke langkah 4.

**1. Database.** Nyalakan MySQL di XAMPP Control Panel. Di phpMyAdmin jalankan `sql/ddl.sql` pada database `dw_kelompok_7`
(buat dulu, collation `utf8mb4_general_ci`), lalu isi dengan job Pentaho (`etl/job_utama.kjb`, panduan `docs/panduan-pekan12.md`).

**2. Periksa isinya.** Jalankan `sql/rekonsiliasi.sql`. Fakta harus 60.919 baris, 3.806 pesanan, nilai penjualan 80.487.704,20.

**3. Akun khusus baca.** Buka `sql/baca-dashboard.sql`, ganti `GANTI_KATA_SANDI` dengan kata sandi baru buatan sendiri, jalankan
di phpMyAdmin (tab SQL, login root). Halaman web tidak boleh memakai root. Jangan commit berkas itu sesudah diganti.

**4. Sambungan PHP.** Di folder `dashboard/api`, salin `config.example.php` menjadi `config.php`, buka, ganti `GANTI_KATA_SANDI`
dengan kata sandi tadi. `config.php` sudah ada di `dashboard/.gitignore`, jadi tidak ikut ke GitHub. Pastikan:

```
git status            (config.php tidak boleh muncul sebagai file baru)
```

**5. Jalankan Dashboard, Analysis, dan Eksplorasi.** Buka cmd, masuk ke folder `dashboard`:

```
cd /d "C:\folder\proyek\dw-kelompok-7\dashboard"
C:\xampp\php\php.exe -S localhost:8000
```

Buka http://localhost:8000/ (Dashboard), http://localhost:8000/analysis.html, dan http://localhost:8000/eksplorasi.html. Kalau kartu KPI kosong dan muncul pesan galat,
lihat bagian "Kalau ada yang salah" di bawah. Biarkan jendela cmd ini tetap terbuka selama Dashboard dipakai. Perintah ini bisa dijalankan dari terminal mana pun
(cmd, terminal di VS Code atau Antigravity). Tombol "Go Live" di editor tidak bisa menjalankan PHP, jadi jangan dipakai untuk laman ini. Ekstensi `pdo_mysql` harus aktif di `C:\xampp\php\php.ini` (di XAMPP biasanya sudah).

Tanpa `php -S`: salin folder `dashboard` ke `C:\xampp\htdocs\reseller`, nyalakan Apache, buka http://localhost/reseller/.
Kalau begitu, alamat OLAP di `assets/config.js` perlu disesuaikan (lihat langkah 7).

**6. Siapkan Tomcat dan aplikasi OLAP.** Dua jalur. Jalur A memakai Tomcat bawaan XAMPP (yang dipakai kelompok ini, Tomcat 8.5 di `C:\xampp\tomcat`).
Jalur B memakai Tomcat sendiri. Isi langkahnya sama, hanya folder `webapps` yang berbeda.

1. Java harus terpasang (`java -version` di cmd). Port 8080 hanya boleh dipakai satu Tomcat: matikan yang lain.
2. Dari zip "Tomcat - webapps" milik dosen (atau folder `webapps\mondrian` yang sudah ada di XAMPP), **salin** folder `mondrian` menjadi `webapps\olap`.
   Folder asli `mondrian` dibiarkan utuh. Folder itu sudah berisi JPivot, Mondrian, `web.xml`, dan driver MySQL Connector/J 5.1.x di `WEB-INF\lib`.
3. Hapus query bawaan Northwind di `webapps\olap\WEB-INF\queries\` (semua `*.jsp` dan `schema-northwind.xml`, `FoodMart.xml`).
   Berkas `WEB-INF\datasources.xml` milik dosen tidak dipakai dan tidak boleh disalin ke repo kita.
4. Halaman depan bawaan menutupi halaman kita. Ganti nama `webapps\olap\index.html` menjadi `index-bawaan.txt`.
5. Timpa dengan berkas kita: salin **seluruh isi** `olap\web\` dari repo ke `webapps\olap\` (pilih "timpa" kalau ditanya).
   Yang masuk: `index.jsp`, `view.jsp`, `css\olap-view.css`, `WEB-INF\nav.jspf`, `WEB-INF\queries\*.jsp` dan `schema-reseller.xml`.
6. Ubah `webapps\olap\WEB-INF\web.xml` (Notepad++), dua hal:
   - Di bagian `<welcome-file-list>`, isinya `index.jsp` (bukan `index.html`).
   - Di samping `<filter-mapping>` milik `JPivotController` yang sudah ada, tambahkan satu lagi untuk `/view.jsp`:
     ```
     <filter-mapping>
       <filter-name>JPivotController</filter-name>
       <url-pattern>/view.jsp</url-pattern>
     </filter-mapping>
     ```
7. Kata sandi dan driver. Berkas JSP kita memakai kelas driver `com.mysql.jdbc.Driver`, yang jalan di Connector/J 5.1 (isi folder dosen) maupun 8
   (Connector/J 8 hanya mencatat peringatan "deprecated" di log, itu wajar). Di Notepad++ pilih Search > Find in Files, folder `webapps\olap\WEB-INF\queries`:
   cari `GANTI_KATA_SANDI`, ganti dengan kata sandi akun `dw_baca`, klik Replace in Files.
   Cara lain, dengan Python: `python olap\buat_query.py --keluar "<webapps>\olap" --sandi KATASANDI`.
   Cara lain tanpa Python dan tanpa mengetik kata sandi: dari folder repo, `C:\xampp\php\php.exe tools\pasang-olap.php` (menyalin butir 5 sekaligus mengisi kata sandi dari `config.php`; folder Tomcat lain disebut sebagai argumen).
   Hasil dengan kata sandi asli hanya ada di folder Tomcat, tidak pernah di folder repo.
8. Alamat empat laman saling menunjuk lewat dua tempat. Di laptop kedua sudah benar: `dashboard\assets\config.js` memilih
   `http://localhost:8080/olap/` bila Dashboard dibuka di port 8000, dan `olap\web\WEB-INF\nav.jspf` menunjuk ke `http://localhost:8000/`.
   Kalau alamat berbeda (mis. di server), ubah dua tempat itu saja.
9. Nyalakan Tomcat. Di XAMPP: tombol Start pada baris Tomcat. Cara lain tanpa XAMPP Control Panel: set `JAVA_HOME` dan `CATALINA_HOME`,
   lalu jalankan `%CATALINA_HOME%\bin\catalina.bat run`. Tunggu sampai log berhenti bergerak, buka http://localhost:8080/olap/.
   Daftar 15 query muncul (termasuk kelompok Eksplorasi). Buka `ringkasan`: tabel pivot menampilkan semua measure per tahun.
   Setelah mengubah berkas di `webapps\olap`, matikan dan nyalakan lagi Tomcat.

**7. Cek angka.** Di cmd, folder `dashboard`: `C:\xampp\php\php.exe cek-angka.php`. Hanya dari terminal, jangan dibuka di browser (browser akan ditolak). Semua baris harus OK. Lalu isi `docs/cek-angka.md`
dengan tangkapan layar Dashboard, Analysis, dan OLAP view.

**8. Simpan versi akhir (tag v1.0).** Hanya sesudah semua jalan dan latihan demo selesai:

```
cd /d "C:\folder\proyek\dw-kelompok-7"
git rev-parse --show-toplevel          (harus menunjuk folder proyek ini, bukan folder user)
git status                             (config.php dan kata sandi asli tidak boleh ada)
git add dashboard olap sql docs
git commit -m "Pertemuan 14: dashboard, analysis, OLAP view"
git tag -a v1.0 -m "Versi akhir untuk presentasi pekan 15"
git push -u origin HEAD            (HEAD = cabang yang sedang aktif; lihat namanya dengan: git branch --show-current)
git push origin v1.0
```

## Di server (VirtualHost, satu alamat untuk empat laman)

Pola yang dipakai dosen: Apache XAMPP melayani PHP di satu port, Tomcat di 8080, dan `/olap/` diteruskan Apache ke Tomcat supaya
empat laman berada di satu alamat. Contoh (sesuaikan nama, port, dan folder; modul `proxy_module` dan `proxy_http_module` harus aktif di `httpd.conf`):

```
<VirtualHost *:82>
    ServerName reseller.contoh.id
    DocumentRoot "C:/xampp/htdocs/reseller"
    <Directory "C:/xampp/htdocs/reseller">
        Require all granted
    </Directory>
    ProxyPreserveHost On
    ProxyPass        /olap/ http://localhost:8080/olap/
    ProxyPassReverse /olap/ http://localhost:8080/olap/
</VirtualHost>
```

Di server, `config.js` otomatis memakai `/olap/` (karena port bukan 8000). Ganti alamat di `nav.jspf` menjadi `/` dengan
`python olap\buat_query.py --keluar "<tomcat>\webapps\olap" --sandi KATASANDI --web /`.

## Keamanan (diperiksa sebelum presentasi)

- Browser tidak pernah mengirim SQL. `api.php` hanya menerima nama query (`?q=`), dan nilai filter selalu lewat parameter (prepared statement).
- Akun database `dw_baca` hanya `SELECT` di `dw_kelompok_7`. Tidak ada kata sandi root di berkas mana pun.
- `dashboard/api/config.php` ada di `.gitignore`. Di repo hanya `config.example.php` dengan `GANTI_KATA_SANDI`.
- Kata sandi asli di JSP hanya ada di folder Tomcat, bukan di `olap/web` di repo.
- Rincian galat database ditulis ke log server, ke browser hanya pesan umum.
- `cek-angka.php` menolak dijalankan lewat browser.

## Yang bisa dicoba saat latihan

- `analysis.html?simulasi=margin` membalik tanda margin kotor. Kalimat yang bergantung pada angka (mis. "margin negatif di 2013")
  otomatis diberi spanduk merah "klaim tidak lagi sesuai data". Ini bukti narasi memeriksa dirinya sendiri terhadap data.
- Klik batang tahun di panel margin per tahun, dan klik batang wilayah di panel P3: seluruh Dashboard ikut tersaring. Tombol "Reset filter" mengembalikan. Tab di pita atas (Ringkasan, Margin, Penjualan, Sales Person, Wilayah, Promosi) menggulung halaman ke bagian itu.
- Di Eksplorasi: klik kotak di Sankey E4 untuk menyorot jalur utuh yang melewatinya, ganti ukuran waterfall E2 antara margin kotor dan nilai penjualan,
  lalu ganti filter tahun dan kategori. Alamat laman ikut berubah (mis. `eksplorasi.html?tahun=2013&kategori=Bikes`), jadi tampilan itu bisa dibagikan.
- Kolom tabel bisa diurutkan dengan klik judul kolom. Di Analysis, penjelajah pesanan punya pencarian nomor pesanan dan filter "hanya yang rugi".

## Demo tanpa internet

Chart.js dimuat dari CDN. Kalau jaringan presentasi tidak bisa diandalkan, simpan `https://cdnjs.cloudflare.com/ajax/libs/Chart.js/4.4.1/chart.umd.min.js`
sebagai `dashboard/assets/chart.umd.min.js` (klik kanan, simpan sebagai). Ketiga laman otomatis memakai salinan itu bila CDN tidak terjangkau. Sankey di Eksplorasi digambar sendiri (SVG), jadi tidak butuh pustaka lain.

## Kalau ada yang salah

| Gejala | Penyebab paling mungkin | Perbaikan |
|--------|-------------------------|-----------|
| Dashboard: "config.php belum ada" | langkah 4 belum | salin `config.example.php` menjadi `config.php` |
| Dashboard: "Koneksi database gagal" | kata sandi salah, MySQL mati, atau akun belum dibuat | jalankan `sql/baca-dashboard.sql`; cek kata sandi di `config.php`; nyalakan MySQL |
| Dashboard: "API ... gagal (500)" atau MySQL mati sendiri, log penuh "log sequence number is in the future" | folder data InnoDB rusak | ikuti `docs/pemulihan-mysql.md` (bangun ulang folder data, impor `dw_kelompok_7`, buat ulang akun `dw_baca`) |
| Kartu KPI kosong, panel kosong | `api.php` galat | buka http://localhost:8000/api/api.php?q=kpi langsung; lihat log PHP di jendela cmd `php -S` |
| Grafik tidak muncul, tabel muncul | Chart.js tidak termuat | cek internet, atau simpan salinan lokal (bagian di atas) |
| Tomcat: `ClassNotFoundException: com.mysql.jdbc.Driver` | jar MySQL Connector/J tidak ada di `WEB-INF\lib` | salin `mysql-connector-java-5.1.xx.jar` dari folder `mondrian` dosen, lalu restart Tomcat |
| http://localhost:8080/olap/ menampilkan halaman Mondrian bawaan | `index.html` bawaan masih ada, atau `welcome-file` bukan `index.jsp` | langkah 6 butir 4 dan 6 |
| `view.jsp` menampilkan galat JPivot atau tabel tidak muncul | `filter-mapping` untuk `/view.jsp` belum ada | langkah 6 butir 6 |
| 404 "[/olap/] is not available" | aplikasi `olap` gagal jalan | lihat `C:\xampp\tomcat\logs\catalina.*.log` untuk pesan galat paling bawah |
| Tomcat: `Access denied for user 'dw_baca'` | kata sandi di JSP masih placeholder atau salah | langkah 6 butir 7; cek juga host akun di `baca-dashboard.sql` |
| OLAP view: halaman kosong atau tulisan `${...}` muncul | `web.xml` bukan versi dosen | pakai `web.xml` dari folder `mondrian` dosen, lalu ubah dua hal di langkah 6 butir 6 |
| OLAP view: tabel kosong "No data" | akun bisa login tetapi MDX tidak menemukan anggota | cocokkan `schema-reseller.xml` dengan `olap/schema.xml` (harus identik) |
| Tombol OLAP view di Dashboard 404 | Tomcat belum jalan atau nama aplikasi bukan `olap` | buka http://localhost:8080/olap/ langsung; folder harus bernama `olap` |
| Port 8080 sudah dipakai | dua Tomcat jalan bersamaan, atau program lain | matikan salah satu, atau ubah port Tomcat di `conf\server.xml` dan alamat di `assets/config.js` |

## Catatan batas pengujian

Kode ini diuji di lingkungan tanpa MySQL dan tanpa Tomcat: API dibandingkan dengan agregat SQLite mandiri, Dashboard dan
Analysis dijalankan di browser otomatis (Chart.js diganti tiruan), dan schema serta 15 query MDX dijalankan di mesin Mondrian 3.5
yang sama dengan Tomcat dosen (basis data Derby sebagai pengganti MySQL). Sel hasil MDX dan API dibandingkan satu per satu
dan semuanya sama. Yang baru bisa dibuktikan di laptop kelompok: eksekusi SQL di MySQL/MariaDB sungguhan, tampilan JSP
di Tomcat, Chart.js asli, dan pemilihan driver JDBC. Karena itu `cek-angka.php` dan tabel `docs/cek-angka.md` wajib dijalankan sebelum presentasi.
