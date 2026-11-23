# Bukti tangkapan layar

Nama berkas harus sama dengan yang ditulis di laporan. Tanda [ada] berarti berkas sudah ada di folder ini, [belum] berarti belum diambil.

Status di bawah diperiksa ulang pada 2026-11-23 setelah uji lokal di laptop Riki Audy Bin G.

## Pekan 11 (dilaporkan pekan 12)

| Berkas | Isi | Tugas | Status |
|--------|-----|-------|--------|
| `dim-tanggal-pemeriksaan.png` | Hasil dua query pemeriksaan di bagian 5 `sql/ddl.sql`: 2.192 baris, 2010-01-01 sampai 2015-12-31, 20130315 hari Jumat | 1 | [ada] |
| `impor ddl.png` | Impor pertama `ddl.sql` di phpMyAdmin | 2 | [ada] (dari `ddl.sql` versi lama, tanpa `dim_tanggal`) |
| `ddl-jalan-dua-kali.png` | `sql/ddl.sql` dijalankan dua kali berturut-turut tanpa error, lalu tab Struktur yang menampilkan 9 tabel DW | 2 | [ada] |
| `uji-1.png` | Foreign key: produk 99999 tidak ada, error #1452 | 3 | [ada] |
| `uji-2.png` | CHECK: jumlah unit 0, error #4025 | 3 | [ada] |
| `uji-3.png` | Primary key: nomor pesanan ganda, error #1062 | 3 | [ada] |
| `cr01-keterangan-shiprate.png` | `SHOW FULL COLUMNS FROM purchasing_shipmethod;` di `adventureworks2`, kolom Comment pada baris `ShipRate` ("Shipping charge per pound.") | CR-01 | [belum] |
| `berat-produk-satuan.png` | Berat produk di sumber berupa LB dan G, tidak ada kg (pendukung CR-01) | CR-01 | [belum] |

ERD hasil reverse engineering ada di `docs/img/dw_kelompok_7.png` (dijelaskan di `docs/erd-perbandingan.md`).

## Pekan 12 (dilaporkan pekan 13)

| Berkas | Isi | Tugas | Status |
|--------|-----|-------|--------|
| `impor-tabel-staging-berhasil.png` | Impor `sql/ddl_staging.sql` di phpMyAdmin: 22 tabel staging dibuat | 1 | [ada] |
| `stg-vs-sumber.png` | Bagian A `sql/rekonsiliasi.sql` setelah `t01`: 22 tabel staging sama dengan sumber, selisih 0 | 1 | [ada] |
| `job-spoon.png` | `etl/job_utama.kjb` di Spoon, semua langkah hijau sampai Success | 2, 5 | [ada] |
| `scd2-versi.png` | Bagian E `sql/rekonsiliasi.sql`: 77 produk dan 3 sales person berversi banyak; produk 707 (3 versi) dan sales person 282 (2 versi) | 3 | [ada] |
| `kitchen-jalan-1.log`, `kitchen-jalan-2.log` | Keluaran Kitchen untuk dua kali jalan berturut-turut (2026-11-23 08:59 dan 09:02), keduanya `Job execution finished` tanpa ERROR | 5, 6 | [ada] |
| `rekon-jalan-1.png`, `rekon-jalan-2.png` | Bagian B dan C `sql/rekonsiliasi.sql`: semua `OK`, key -1 semuanya 0 | 4, 6 | [ada] |
| `rekon-jalan-1-lanjutan.png`, `rekon-jalan-2-lanjutan.png` | Bagian D dan F: tujuh dimensi `OK`, sidik jari 131754231471317 di kedua jalan | 2, 6 | [ada] |

Screenshot rekonsiliasi diambil setelah jalan ke-2, saat DW berisi hasil final. Bukti jalan ke-1 adalah `kitchen-jalan-1.log` dan kesamaan sidik jari bagian F.

Langkah lengkapnya ada di `docs/panduan-pekan12.md`.
