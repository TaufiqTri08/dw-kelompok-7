# Pemulihan MySQL (XAMPP) dan data warehouse

Kelompok 7 | Penjualan Reseller | Pertemuan 14

Dipakai kalau MySQL di XAMPP mati sendiri, tidak mau menyala, atau Dashboard menampilkan "Koneksi database gagal" / "API gagal (500)"
padahal MySQL tampak menyala. Resep ini sudah dijalankan di laptop Taufiq pada 2026-12-07 dan berhasil: 31 tabel dan 60.919 baris fakta kembali.

Hati-hati: resep ini mengganti **seluruh** folder data MySQL dengan folder bersih bawaan XAMPP. Folder lama tidak dihapus
(hanya diganti nama), tetapi database lain (adventureworks2 dan seterusnya) hilang dari server sampai diimpor lagi dari cadangan.

## Yang harus sudah ada sebelum bencana

| Berkas | Lokasi di laptop Taufiq | Fungsi |
|--------|-------------------------|--------|
| Cadangan semua database | `C:\xampp\mysql\cadangan_semua\semua.sql` (131,5 MB) | Sumber untuk memulihkan `dw_kelompok_7` |
| Pengimpor PHP | `C:\xampp\mysql\cadangan_semua\impor.php` (salinan di repo: `tools\impor.php`) | Mengimpor tanpa `mysql.exe`, dengan kemajuan terlihat |
| Folder bawaan XAMPP | `C:\xampp\mysql\backup` | Folder data bersih sebagai titik mulai |
| `dashboard\api\config.php` | di repo, tidak ikut Git | Kata sandi akun `dw_baca` |

Kalau `semua.sql` tidak ada, data warehouse bisa dibangun ulang dari `adventureworks2` lewat ETL (`docs/panduan-pekan12.md`), tetapi itu jauh lebih lama.
`mysql.exe` di laptop ini rusak (0 byte), karena itu impor memakai PHP. Hasilnya sama.

## Langkah pemulihan

Semua perintah di cmd. Satu perintah satu kali, tunggu selesai sebelum yang berikutnya. Jangan menempel baris yang diawali `C:\...>`.

**1. Matikan MySQL dengan baik.** Kalau gagal karena tidak jalan, lanjut ke langkah 2.

```
C:\xampp\mysql\bin\mysqladmin.exe -u root shutdown
```

**2. Pastikan tidak ada proses mysqld.** Keluaran kosong berarti aman. Kalau masih ada, matikan lewat Task Manager (aman karena folder data ini memang akan dibuang).

```
tasklist | findstr /i mysqld
```

**3. Ganti nama folder data lama.** Pakai nama yang belum dipakai (`data_gagal2` dan `data_gagal3` sudah ada di laptop Taufiq, jadi berikutnya `data_gagal4`).

```
ren C:\xampp\mysql\data data_gagal4
```

**4. Salin folder bersih bawaan XAMPP.** Harus menyalin sekitar 137 berkas.

```
xcopy C:\xampp\mysql\backup C:\xampp\mysql\data /E /I /H /Y
```

**5. Nyalakan MySQL sekali lewat XAMPP Control Panel (tombol Start).** Tunggu sampai tulisan MySQL hijau. Langkah 6 sampai 8 gagal dengan "actively refused" kalau MySQL belum menyala.

**6. Impor `dw_kelompok_7` dari cadangan.** Jalankan dari folder `cadangan_semua`. Akhir keluaran yang benar: 336 pernyataan, 0 galat, 31 tabel (sekitar 5 detik).

```
cd C:\xampp\mysql\cadangan_semua
```

```
C:\xampp\php\php.exe impor.php semua.sql dw_kelompok_7
```

**7. Buat ulang akun baca `dw_baca`.** Kata sandinya diambil dari `config.php`, tidak dicetak. Jalankan dari folder repo.

```
cd C:\Users\anggo\Downloads\dw-kelompok-7-main\dw-kelompok-7-main
```

```
C:\xampp\php\php.exe tools\buat-akun-baca.php
```

Keluaran yang benar: dua baris "dibuat, hanya SELECT", lalu `Baris fakta terbaca: 60.919  OK`, lalu `DELETE ditolak, galat 1142  OK`.
Kalau skrip ini bermasalah, cadangannya adalah `sql\baca-dashboard.sql` di phpMyAdmin (ganti `GANTI_KATA_SANDI` dengan kata sandi di `config.php`).

**8. Buktikan angka kembali.** Dari folder `dashboard`. Harus berakhir dengan `0 BEDA`.

```
cd dashboard
```

```
C:\xampp\php\php.exe cek-angka.php
```

Terakhir, muat ulang Dashboard di browser. Tomcat tidak perlu disentuh, karena OLAP view membaca database yang sama dengan akun yang sama.

## Setelah pulih

- Database lain (16 buah, termasuk `adventureworks2`) masih ada di `cadangan_semua\semua.sql` dan di folder `data_old`. Impor **satu per satu**,
  yang kecil dulu, `adventureworks2` terakhir, dan tidak sebelum presentasi (lihat di bawah).
- Folder `data_gagal*` boleh dihapus setelah presentasi. Jangan dihapus selama masih ada kemungkinan perlu dibaca.
- Akhiri hari dengan Stop MySQL dari XAMPP (atau `mysqladmin -u root shutdown`), jangan menutup laptop atau mematikan paksa saat MySQL menyala.

## Apa yang diketahui dan belum diketahui tentang penyebabnya

Pada 2026-12-07 MySQL mati atau rusak tiga kali. Ketiganya punya tanda yang sama di `mysql_error.log`: "log sequence number is in the future",
artinya halaman data InnoDB lebih baru daripada redo log yang tersisa, sehingga MySQL tidak bisa memulihkan diri dengan rapi. Yang ditemukan:

- Disk tidak penuh (sisa 51,7 GB).
- Pengaturan InnoDB bawaan XAMPP kecil: buffer pool 16 MB, redo log 2 × 5 MB. Impor besar (adventureworks2, 96 MB) memberi tekanan berat pada pengaturan itu.
- Pada kejadian terakhir tidak ada pesan galat fatal di log sebelum mati, dan satu transaksi dengan 1.267 operasi baris dibatalkan saat pemulihan.
- Log XAMPP tidak bisa dipercaya sepenuhnya: tidak selalu mencatat "ready for connections" maupun penghentian, dan barisnya sebagian terpotong.

**Penyebab pastinya belum terbukti.** Dugaan terkuat: impor database besar pada pengaturan InnoDB yang kecil. Karena itu sampai presentasi selesai:
jangan impor database besar, jangan ubah `my.ini`, dan jangan mematikan MySQL dengan cara paksa. Setelah presentasi, kalau mau mengimpor `adventureworks2` lagi,
naikkan `innodb_buffer_pool_size` dan `innodb_log_file_size` di `my.ini` lebih dulu (perubahan ukuran redo log hanya aman setelah MySQL berhenti dengan bersih), dan impor satu database sekali jalan.
