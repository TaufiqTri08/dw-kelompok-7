# Latihan demo pertemuan 14 (presentasi pekan 15)

Kelompok 7 | Penjualan Reseller

Tujuan: empat laman (Dashboard, Analysis, Eksplorasi, OLAP view) didemokan dalam satu alur, berpindah dengan satu klik, dan angka yang sama
terlihat di ketiganya. Latih dengan pencatat waktu sampai pas. Lama total di bawah ini 9 menit, sesuaikan dengan waktu dari dosen (bagian Rencana cadangan menyebut yang bisa dilewati).

## Sebelum maju (5 menit sebelum giliran)

- [ ] MySQL di XAMPP menyala. `php -S localhost:8000` jalan di folder `dashboard` (jendela cmd dibiarkan terbuka).
- [ ] Tomcat menyala, http://localhost:8080/olap/ menampilkan 15 query.
- [ ] `php cek-angka.php` menghasilkan "0 BEDA". Keluaran jalan 1 sudah disimpan di `docs/bukti/cek-angka-jalan-1.txt`, dan tangkapan layar Analysis dan OLAP di `docs/bukti/cek-*.png` (cadangan kalau database mati).
- [ ] Empat tab terbuka berurutan: Dashboard (tanpa filter), Analysis (bagian Ringkasan), Eksplorasi (tanpa filter), OLAP view (query `ringkasan`). Zoom 100%, layar penuh.
- [ ] Jaringan: kalau tidak pasti, `dashboard/assets/chart.umd.min.js` sudah tersimpan (lihat `dashboard/README.md`).
- [ ] Satu tab cadangan: `analysis.html?simulasi=margin` untuk bagian narasi yang memeriksa dirinya sendiri.
- [ ] MySQL sudah menyala sejak sebelum presentasi dan tidak sedang mengimpor apa pun. Jangan impor database lain atau mengubah `my.ini` menjelang maju (`docs/pemulihan-mysql.md`, bagian penyebab).
- [ ] Notifikasi dimatikan, kata sandi tidak terlihat di layar (jangan buka `config.php` atau JSP di depan kelas).

## Alur 9 menit

| Menit | Siapa (usulan) | Yang dilakukan | Yang ditunjuk |
|-------|----------------|----------------|---------------|
| 0:00 | Anggoro (PM) | Konteks satu kalimat: reseller Adventure Works, 5 pertanyaan bisnis P1 sampai P5 (plus E1 sampai E4 di Eksplorasi), empat laman satu situs | Pita atas Dashboard: tab bagian halaman dan tautan Analysis, Eksplorasi, OLAP view |
| 0:30 | Zaky (Dashboard) | Dashboard tanpa filter: lima kartu KPI, lalu pita gelap P5 (produk di bawah biaya dan margin per tahun). Klik batang 2013: seluruh Dashboard menyaring ke 2013, lencana "Filter aktif" jadi 1 | Margin 2013 negatif; kartu menampilkan panah "dari periode lalu" dibanding periode yang sama tahun lalu; catatan tahun sebagian di kaki halaman |
| 2:00 | Zaky | P2 (sales person): hidupkan "Gabungkan per orang", tunjukkan tiga orang yang berhenti muncul dua kali. P3: klik satu wilayah. "Reset filter" | Perbedaan versi cube dan per orang adalah batasan hierarki, bukan galat |
| 3:00 | Taufiq (Data Modeler) | Klik "Penjelasan di Analysis" di panel P5. Analysis membuka di bagian Waktu. Tunjukkan bagian mengikuti schema (Waktu, Produk, Sales Person, Wilayah, Promosi, Reseller), tiga temuan, rekomendasi, dan Catatan data | Angka di kalimat berasal dari API (`data-v`), bukan diketik. Klaim arah punya penjaga (`data-expect`) |
| 4:30 | Taufiq | Buka tab `?simulasi=margin`: spanduk merah "klaim tidak lagi sesuai data" muncul. Kembali ke tab normal | Narasi memeriksa dirinya terhadap data |
| 5:15 | Chandra (OLAP) | Dari Analysis klik "Telusuri di OLAP view": query `margin_tahun` terbuka. Drill dari tahun ke kuartal, tukar sumbu, tunjukkan kotak "SQL pembanding" | Angka margin per tahun sama dengan Dashboard dan SQL |
| 6:15 | Zaky | Klik "Eksplorasi" di bar navigasi. E2 waterfall (filter Semua = tahun penuh terakhir, ukuran Margin kotor): kategori mana yang menyeret margin. Lalu E4 Sankey: klik kotak Bikes untuk menyorot jalurnya, arahkan kursor ke arus merah | Pertanyaan lanjutan E1 sampai E4 dijawab dari star schema yang sama; tiap grafik punya SQL pengecek di "Cara cek angka ini" |
| 7:15 | Riki (ETL) | Tabel `docs/cek-angka.md` atau keluaran `cek-angka.php`: total, per tahun, per panel semuanya OK. Sebutkan angka rekonsiliasi 60.919 baris, 3.806 pesanan | Dua kali jalan Kitchen hasilnya sama |
| 8:00 | Anggoro | Klik "Dashboard" di bar navigasi (di laman Eksplorasi atau Analysis): kembali ke awal dengan satu klik. Penutup: tiga rekomendasi dan apa yang belum terjawab cube | Rekomendasi dan Catatan data |

Pembagian di atas usulan. Ubah sesuai siapa yang paling lancar menjelaskan bagian itu. Yang penting tiap anggota bicara sekali.

## Pesan inti yang harus tersampaikan

1. Margin kotor reseller hanya 0,59% secara keseluruhan, negatif di 2013 dan 2014, dan Bikes bermargin negatif. Ada 21.829 baris pesanan yang dijual di bawah biaya standar.
2. Keempat laman memakai data dan angka yang sama. Dibuktikan per tahun di `docs/cek-angka.md`.
3. Batasan jujur: tahun 2011 dan 2014 tahun sebagian, tiga orang sales pindah wilayah (P2 di cube muncul dua kali), diskon tidak otomatis penyebab margin rendah.
4. Keamanan: akun baca saja, tanpa kata sandi di repo, tanpa SQL dari browser.

## Kemungkinan pertanyaan dosen

| Pertanyaan | Jawaban singkat |
|------------|-----------------|
| Dari mana angka di kalimat Analysis? | Dari `api.php?q=analisis`. Kalimat memakai `data-v`, angkanya diisi saat halaman dibuka. Kalau data berubah, kalimat ikut berubah |
| Bagaimana kalau data berubah dan kalimat jadi salah? | Klaim arah (naik, turun, negatif) punya `data-expect`. Bila tidak lagi benar, muncul spanduk merah. Demonya `?simulasi=margin` |
| Kenapa Dashboard dan OLAP angkanya sama? | Sama-sama dari tabel fakta yang sama. Dibuktikan per tahun dan per panel di `docs/cek-angka.md`, dan sel MDX dibandingkan dengan SQL di pekan 14 |
| Kenapa P2 di OLAP dua baris untuk satu orang? | Level Sales Person di cube ada di bawah Wilayah Tugas. Dashboard menyediakan tombol gabung per orang. Perbaikan permanen: hierarki Sales Person terpisah dari Wilayah Tugas, dicatat sebagai rekomendasi |
| Apakah browser bisa mengirim SQL? | Tidak. Browser hanya memilih nama query. Nilai filter lewat parameter. Akun database hanya bisa SELECT |
| Kenapa dua server (PHP dan Tomcat)? | Mondrian dan JPivot berjalan di Java. Dashboard, Analysis, dan Eksplorasi statis plus PHP. Keduanya membaca database yang sama |
| Kenapa E3 bukan lama kirim seperti contoh Northwind? | Laman Eksplorasi menghitung lama kirim langsung dari data (kotak biru di E3). Kalau lama kirim selalu sama, sebarannya tidak memberi informasi, jadi E3 memakai sebaran margin per pesanan |
| Sankey bisa menunjukkan jalur utuh? | Bisa. Data yang dimuat sudah per jalur utuh (kategori, negara, tipe sekaligus), jadi klik satu kotak menggambar ulang hanya jalur yang benar-benar melewatinya |
| Margin kotor kok bisa negatif? | Nilai penjualan dikurangi total biaya standar produk. Banyak baris dijual di bawah biaya standar. Kolomnya tidak ada di fakta, dihitung sebagai calculated member di cube dan dengan rumus yang sama di API |

## Rencana cadangan

| Kalau | Maka |
|-------|------|
| Database mati | Tampilkan tangkapan layar di `docs/bukti/` dan keluaran `cek-angka.php` yang sudah disimpan. Pemulihan (`docs/pemulihan-mysql.md`) dikerjakan sesudah sesi, bukan di depan kelas |
| Tomcat belum selesai menyala | Mulai dari Dashboard dan Analysis dulu (tanpa OLAP), nyalakan Tomcat sambil bicara, OLAP view paling akhir |
| Grafik kosong | Muat ulang. Kalau tetap, internet bermasalah: pakai salinan lokal Chart.js. Tabel dan angka tetap tampil |
| Waktu habis | Lewati P3, penjelajah pesanan, tab `?simulasi=margin`, dan E1/E3 di Eksplorasi. Jangan lewati: klik berpindah laman, bukti angka sama, rekomendasi |

## Catat hasil latihan

| Latihan ke | Lama total | Yang terlalu panjang | Perbaikan |
|-----------|------------|----------------------|-----------|
| 1 | | | |
| 2 | | | |
| 3 | | | |
