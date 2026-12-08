## Isi pertemuan 14 (dipresentasikan pekan 15)

Dashboard interaktif, laman Analysis, laman Eksplorasi, dan OLAP view dalam satu situs. Langkah dari nol ada di `dashboard/README.md`.

| File | Isi |
|------|-----|
| `dashboard/index.html`, `dashboard/analysis.html`, `dashboard/assets/` | Dashboard (tata letak mengikuti wireframe v3: 5 KPI, filter aktif, P1 sampai P5, tren wilayah) dan Analysis (temuan, rekomendasi, catatan data, penjelajah pesanan) |
| `dashboard/eksplorasi.html`, `dashboard/api/fungsi_eksplorasi.php` | Eksplorasi: pertanyaan lanjutan P6 sampai P9 (Pareto, waterfall, sebaran margin per pesanan, Sankey), tiap grafik dengan SQL pengecek |
| `dashboard/api/api.php`, `dashboard/api/fungsi.php` | Backend: nama query lewat `?q=`, nilai filter lewat parameter, tanpa SQL dari browser |
| `dashboard/api/config.example.php` | Contoh koneksi. `config.php` (kata sandi asli) tidak ikut Git |
| `dashboard/cek-angka.php`, `docs/cek-angka.md` | Bukti angka Dashboard, Analysis, OLAP view, dan SQL sama |
| `olap/queries.json`, `olap/buat_query.py`, `olap/web/` | 15 query MDX untuk OLAP view (Mondrian dan JPivot di Tomcat): per bagian Analysis, plus tiga untuk Eksplorasi |
| `sql/baca-dashboard.sql` | Akun database khusus baca untuk halaman web |
| `docs/latihan-demo.md` | Skenario demo, daftar periksa, dan cadangan |

