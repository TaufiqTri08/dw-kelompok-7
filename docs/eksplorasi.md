# Pertanyaan tambahan di laman Eksplorasi (E1 sampai E4)

Kelompok 7 | Penjualan Reseller | Pertemuan 14

Status: bonus di luar lima pertanyaan bisnis di piagam proyek. Tidak mengubah ruang lingkup, desain star schema, ETL, atau cube,
dan tidak dihitung sebagai bagian dari P1 sampai P5.

Laman `dashboard/eksplorasi.html` menambah empat pertanyaan, mengikuti contoh laman Eksplorasi dosen. Semuanya dijawab dari star schema
yang sama, tanpa mengubah tabel, ETL, atau cube. P1 sampai P5 (`docs/pertanyaan-bisnis.md`) tetap pertanyaan utama.

| No | Pertanyaan bisnis | Fakta (ukuran) | Dimensi | Bentuk visual | Pasangan OLAP |
|----|-------------------|----------------|---------|---------------|---------------|
| E1 | Seberapa bergantung penjualan pada sedikit reseller? | `nilai_penjualan`, margin kotor | Reseller, Tanggal pesan (tahun), Produk (kategori) | Pareto: porsi kumulatif dan nilai per reseller, dua panel dengan sumbu peringkat yang sama | `reseller_pareto` |
| E2 | Kategori mana yang paling menyumbang naik atau turunnya margin kotor dan nilai penjualan dibanding periode yang sama tahun lalu? | `nilai_penjualan`, margin kotor | Produk (kategori, subkategori), Tanggal pesan | Waterfall | `perubahan_kategori` |
| E3 | Berapa bagian pesanan tiap tipe reseller yang rugi, tipis, atau untung? | margin kotor per pesanan (`nomor_pesanan`) | Reseller (tipe bisnis), Tanggal pesan, Produk (kategori) | Batang 100% bertumpuk per pita persen margin, plus median dan persentil 10 | tidak ada (cube tidak punya dimensi nomor pesanan) |
| E4 | Barang apa dijual di negara mana, lewat reseller jenis apa, dan jalur mana yang rugi? | `nilai_penjualan`, margin kotor | Produk (kategori), Wilayah (negara), Reseller (tipe bisnis) | Sankey kategori → negara → tipe reseller, warna arus = persen margin | `arus` |

Catatan:

- E1 menghidupkan kembali pertanyaan reseller yang dilepas (lihat `docs/pertanyaan-bisnis.md`, bagian "Pertanyaan yang tidak dipakai"), dalam bentuk konsentrasi. Kolom `tipe_bisnis` yang dulu tetap disimpan sekarang terpakai.
- E3 di contoh Northwind memakai lama kirim. Laman Eksplorasi menghitung lama kirim langsung dari data (tanggal kirim dikurangi tanggal pesan per pesanan) dan menampilkannya di bawah grafik E3. Bila lama kirim selalu sama, sebarannya tidak memberi informasi, sehingga E3 memakai sebaran margin per pesanan yang sejalan dengan fokus P5.
- Tiap grafik punya blok "Cara cek angka ini" berisi SQL yang mengikuti filter yang sedang dipilih.
