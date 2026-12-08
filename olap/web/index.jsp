<%@ page session="true" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jstl/core" prefix="c" %>
<%-- Dibuat oleh buat_query.py dari queries.json. Jangan diedit langsung. --%>
<!doctype html>
<html lang="id">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OLAP view Penjualan Reseller</title>
  <link rel="stylesheet" href="css/olap-view.css">
</head>
<body class="pv-home">
<header class="pv-header"><div class="wrap">
  <a class="pv-brand" href="./" aria-label="OLAP view Penjualan Reseller, Kelompok 7">K7</a>
  <%@ include file="/WEB-INF/nav.jspf" %>
</div></header>

<main class="wrap">
  <h1 class="pv-title">Telusuri cube sendiri</h1>
  <p class="pv-sub">Setiap query membuka tabel pivot dari cube <b>Penjualan Reseller</b>. Tabel bisa di-drill, diputar, difilter, dan diekspor.
    Ada 15 query dalam 9 kelompok, mengikuti bagian di laman Analysis dan grafik di laman Eksplorasi. Angkanya sama dengan Dashboard dan Analysis.</p>

  <section class="pv-group" id="ringkasan">
    <div class="pv-group-head"><h2>Ringkasan</h2><span class="pv-count">1 query</span></div>
    <div class="pv-grid">
      <a class="pv-cube" href="view.jsp?query=ringkasan"><strong>Total dan per tahun</strong><span>Semua measure dan calculated member sekaligus: total keseluruhan dan per tahun pesan. Dasar untuk mencocokkan angka KPI di Dashboard.</span><em>Buka</em></a>
    </div>
  </section>
  <section class="pv-group" id="waktu">
    <div class="pv-group-head"><h2>Waktu</h2><span class="pv-count">2 query</span></div>
    <div class="pv-grid">
      <a class="pv-cube" href="view.jsp?query=waktu_kuartal"><strong>Nilai penjualan per kuartal per kategori (P1)</strong><span>Kategori produk apa yang tumbuh paling cepat dari kuartal ke kuartal? Baris: kuartal di bawah tahun. Kolom: kategori. Klik + pada tahun atau kategori untuk turun ke subkategori.</span><em>Buka</em></a>
      <a class="pv-cube" href="view.jsp?query=margin_tahun"><strong>Margin kotor per tahun (P5)</strong><span>Margin Kotor dan Persentase Margin adalah calculated member, tidak ada kolomnya di fakta. Tahun 2013 dan 2014 negatif.</span><em>Buka</em></a>
    </div>
  </section>
  <section class="pv-group" id="produk">
    <div class="pv-group-head"><h2>Produk</h2><span class="pv-count">2 query</span></div>
    <div class="pv-grid">
      <a class="pv-cube" href="view.jsp?query=produk_kategori"><strong>Margin per kategori</strong><span>Nilai penjualan, biaya, margin kotor, persentase margin, dan diskon per kategori. Klik + untuk turun ke subkategori lalu ke produk.</span><em>Buka</em></a>
      <a class="pv-cube" href="view.jsp?query=produk_bawah_biaya"><strong>Sepuluh produk dengan margin paling negatif (P5)</strong><span>Produk yang dijual di bawah biaya standar. Jumlah Baris Pesanan = banyaknya baris pesanan produk itu.</span><em>Buka</em></a>
    </div>
  </section>
  <section class="pv-group" id="sales">
    <div class="pv-group-head"><h2>Sales person</h2><span class="pv-count">2 query</span></div>
    <div class="pv-grid">
      <a class="pv-cube" href="view.jsp?query=sales_person"><strong>Sepuluh sales person terbesar pada 2012 (P2)</strong><span>Level Sales Person ada di bawah Wilayah Tugas, jadi orang yang pindah wilayah tampil dua kali. Ganti tahun lewat navigator (tombol kubus) atau editor MDX.</span><em>Buka</em></a>
      <a class="pv-cube" href="view.jsp?query=sales_pindah"><strong>Sales person pada 2012 menurut wilayah tugas</strong><span>Semua anggota level Sales Person pada 2012. Tiga orang muncul dua kali karena pindah wilayah: batasan hierarki yang dicatat sebagai kendala.</span><em>Buka</em></a>
    </div>
  </section>
  <section class="pv-group" id="wilayah">
    <div class="pv-group-head"><h2>Wilayah</h2><span class="pv-count">1 query</span></div>
    <div class="pv-grid">
      <a class="pv-cube" href="view.jsp?query=wilayah"><strong>Penjualan per wilayah per tahun (P3)</strong><span>Wilayah mana yang terbesar dan bagaimana trennya per tahun? Baris diurutkan dari nilai terbesar. Tahun 2011 dan 2014 belum penuh.</span><em>Buka</em></a>
    </div>
  </section>
  <section class="pv-group" id="promosi">
    <div class="pv-group-head"><h2>Promosi</h2><span class="pv-count">1 query</span></div>
    <div class="pv-grid">
      <a class="pv-cube" href="view.jsp?query=promosi"><strong>Nilai diskon per jenis promosi per kategori (P4)</strong><span>Jenis promosi mana yang memberi diskon terbesar, untuk kategori apa, dan berapa unit yang terjual. No Discount tampil dengan diskon 0.</span><em>Buka</em></a>
    </div>
  </section>
  <section class="pv-group" id="reseller">
    <div class="pv-group-head"><h2>Reseller</h2><span class="pv-count">1 query</span></div>
    <div class="pv-grid">
      <a class="pv-cube" href="view.jsp?query=reseller_tipe"><strong>Penjualan dan margin per tipe bisnis</strong><span>Hierarki kedua dimensi Reseller (Tipe Bisnis). Hierarki utama Negara, Provinsi, Kota, Reseller bisa dipilih lewat navigator.</span><em>Buka</em></a>
    </div>
  </section>
  <section class="pv-group" id="data">
    <div class="pv-group-head"><h2>Catatan data</h2><span class="pv-count">2 query</span></div>
    <div class="pv-grid">
      <a class="pv-cube" href="view.jsp?query=produk_707"><strong>Uji SCD tipe 2: produk 707</strong><span>Produk 707 punya tiga versi biaya di dim_produk, tetapi di cube tampil satu anggota dengan total semua versi (level Produk memakai produk_id).</span><em>Buka</em></a>
      <a class="pv-cube" href="view.jsp?query=tanggal_kirim"><strong>Pesanan per tahun kirim (tiga peran tanggal)</strong><span>Dimensi Tanggal yang sama dipakai tiga kali: Tanggal Pesan, Tanggal Jatuh Tempo, Tanggal Kirim (role-playing). Di sini dipakai sebagai tahun kirim.</span><em>Buka</em></a>
    </div>
  </section>
  <section class="pv-group" id="eksplorasi">
    <div class="pv-group-head"><h2>Eksplorasi</h2><span class="pv-count">3 query</span></div>
    <div class="pv-grid">
      <a class="pv-cube" href="view.jsp?query=reseller_pareto"><strong>20 reseller terbesar (E1)</strong><span>Reseller dengan nilai penjualan terbesar beserta margin kotornya. Baris teratas sama dengan batang paling kiri di grafik Pareto. Pindahkan Tanggal Pesan ke filter untuk memilih tahun.</span><em>Buka</em></a>
      <a class="pv-cube" href="view.jsp?query=perubahan_kategori"><strong>Kategori per tahun (E2)</strong><span>Nilai penjualan dan margin kotor tiap kategori per tahun pesan. Selisih dua kolom tahun = batang perubahan di waterfall bila periodenya setahun penuh. Klik + pada kategori untuk turun ke subkategori.</span><em>Buka</em></a>
      <a class="pv-cube" href="view.jsp?query=arus"><strong>Kategori × negara × tipe reseller (E4)</strong><span>Satu baris per jalur utuh di Sankey: kategori produk, negara wilayah penjualan, dan tipe bisnis reseller, dengan nilai penjualan dan margin kotornya.</span><em>Buka</em></a>
    </div>
  </section>

  <section class="pv-card pv-tips">
    <div class="pv-card-title">Cara pakai singkat</div>
    <ol>
      <li>Klik tanda <b>+</b> atau <b>&minus;</b> di judul baris atau kolom untuk drill down atau menutup kembali.</li>
      <li>Tombol <b>kubus</b> di toolbar membuka navigator: pindahkan dimensi ke baris, kolom, atau filter (mis. ganti tahun).</li>
      <li>Tombol <b>tukar sumbu</b> memutar tabel. Tombol <b>grafik</b> menampilkan chart dari tabel yang sama.</li>
      <li>Ikon <b>Excel</b> dan <b>PDF</b> mengekspor tampilan saat ini.</li>
    </ol>
  </section>
</main>
<footer class="pv-footer">Sumber: data warehouse Kelompok 7, schema <code>/WEB-INF/queries/schema-reseller.xml</code> (salinan <code>olap/schema.xml</code>). Mondrian dan JPivot.</footer>
</body>
</html>
