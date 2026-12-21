<%@ page session="true" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jstl/core" prefix="c" %>
<%-- Dibuat oleh buat_query.py dari queries.json dan schema.xml. Jangan diedit langsung. --%>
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

<section class="pv-hero"><div class="wrap">
  <div class="pv-hero-isi">
    <div class="pv-hero-teks">
      <span class="pv-eyebrow">OLAP view · Mondrian dan JPivot · Kelompok 7</span>
      <h1 class="pv-title">Telusuri cube sendiri</h1>
      <p class="pv-sub">Setiap query membuka tabel pivot dari cube <b>Penjualan Reseller</b>. Tabel bisa di-drill, diputar, difilter, dan diekspor.
        Query mengikuti bagian di laman Analysis dan grafik di laman Eksplorasi, dan angkanya sama dengan Dashboard dan Analysis.</p>
    </div>
    <dl class="pv-angka" aria-label="Isi OLAP view">
      <div><dt>Query</dt><dd>15</dd></div>
      <div><dt>Kelompok</dt><dd>9</dd></div>
      <div><dt>Dimensi</dt><dd>10</dd></div>
      <div><dt>Ukuran</dt><dd>11</dd></div>
    </dl>
  </div>
</div></section>

<main class="wrap pv-lay pv-lay-home">
  <nav class="pv-isi" aria-label="Isi laman"><span class="pv-isi-judul">Isi laman</span>
    <a href="#struktur"><span class="n">&#9671;</span>Isi cube</a>
    <a href="#ringkasan"><span class="n">01</span>Ringkasan<small>1</small></a>
    <a href="#waktu"><span class="n">02</span>Waktu<small>2</small></a>
    <a href="#produk"><span class="n">03</span>Produk<small>2</small></a>
    <a href="#sales"><span class="n">04</span>Sales person<small>2</small></a>
    <a href="#wilayah"><span class="n">05</span>Wilayah<small>1</small></a>
    <a href="#promosi"><span class="n">06</span>Promosi<small>1</small></a>
    <a href="#reseller"><span class="n">07</span>Reseller<small>1</small></a>
    <a href="#data"><span class="n">08</span>Catatan data<small>2</small></a>
    <a href="#eksplorasi"><span class="n">09</span>Eksplorasi<small>3</small></a>
    <a href="#cara-pakai"><span class="n">?</span>Cara pakai</a>
  </nav>

  <div class="pv-konten">
  <section class="pv-lembar" id="struktur">
    <div class="pv-group-head"><span class="pv-no">Cube</span><h2>Isi cube Penjualan Reseller</h2></div>
    <p class="pv-ket">Dimensi dan ukuran yang bisa dipakai di semua query. Daftar ini dibaca langsung dari <code>olap/schema.xml</code>.</p>
    <div class="pv-cubegrid">
      <div>
        <h3>Dimensi <small>10</small></h3>
        <ul class="pv-dim">
          <li><b>Tanggal Pesan</b><span>Tahun › Kuartal › Bulan › Tanggal</span><small>peran dari dimensi Tanggal</small></li>
          <li><b>Tanggal Jatuh Tempo</b><span>Tahun › Kuartal › Bulan › Tanggal</span><small>peran dari dimensi Tanggal</small></li>
          <li><b>Tanggal Kirim</b><span>Tahun › Kuartal › Bulan › Tanggal</span><small>peran dari dimensi Tanggal</small></li>
          <li><b>Produk</b><span>Kategori › Subkategori › Produk · Warna: Warna › Produk</span></li>
          <li><b>Reseller</b><span>Negara › Provinsi › Kota › Reseller · Tipe Bisnis: Tipe Bisnis › Reseller</span></li>
          <li><b>Sales Person</b><span>Wilayah Tugas › Sales Person</span></li>
          <li><b>Promosi</b><span>Jenis Promosi › Promosi</span></li>
          <li><b>Wilayah</b><span>Grup Wilayah › Negara › Wilayah</span></li>
          <li><b>Mata Uang</b><span>Mata Uang</span></li>
          <li><b>Metode Kirim</b><span>Metode Kirim</span></li>
        </ul>
      </div>
      <div>
        <h3>Measure <small>7</small></h3>
        <ul class="pv-ukur">
          <li><b>Jumlah Unit</b><span>jumlah</span></li>
          <li><b>Nilai Penjualan</b><span>jumlah</span></li>
          <li><b>Nilai Diskon</b><span>jumlah</span></li>
          <li><b>Total Biaya Produk</b><span>jumlah</span></li>
          <li><b>Harga Satuan Rata-rata</b><span>rata-rata</span></li>
          <li><b>Jumlah Pesanan</b><span>hitung unik</span></li>
          <li><b>Jumlah Baris Pesanan</b><span>hitung baris</span></li>
        </ul>
        <h3>Calculated member <small>4</small></h3>
        <ul class="pv-ukur pv-hitung">
          <li><b>Margin Kotor</b><span>dihitung</span></li>
          <li><b>Persentase Margin</b><span>dihitung</span></li>
          <li><b>Persentase Diskon</b><span>dihitung</span></li>
          <li><b>Rata-rata Nilai per Pesanan</b><span>dihitung</span></li>
        </ul>
      </div>
    </div>
  </section>

  <section class="pv-lembar pv-group" id="ringkasan">
    <div class="pv-group-head"><span class="pv-no">01</span><h2>Ringkasan</h2><span class="pv-count">1 query</span></div>
    <ol class="pv-daftar">
        <li><a class="pv-baris" href="view.jsp?query=ringkasan"><b class="pv-q">01</b><span class="pv-teks"><strong>Total dan per tahun</strong><span>Semua measure dan calculated member sekaligus: total keseluruhan dan per tahun pesan. Dasar untuk mencocokkan angka KPI di Dashboard.</span></span><span class="pv-asal">Analysis</span><em>Buka</em></a></li>
    </ol>
  </section>
  <section class="pv-lembar pv-group" id="waktu">
    <div class="pv-group-head"><span class="pv-no">02</span><h2>Waktu</h2><span class="pv-count">2 query</span></div>
    <ol class="pv-daftar">
        <li><a class="pv-baris" href="view.jsp?query=waktu_kuartal"><b class="pv-q">02</b><span class="pv-teks"><strong>Nilai penjualan per kuartal per kategori (P1)</strong><span>Kategori produk apa yang tumbuh paling cepat dari kuartal ke kuartal? Baris: kuartal di bawah tahun. Kolom: kategori. Klik + pada tahun atau kategori untuk turun ke subkategori.</span></span><span class="pv-asal">Analysis</span><em>Buka</em></a></li>
        <li><a class="pv-baris" href="view.jsp?query=margin_tahun"><b class="pv-q">03</b><span class="pv-teks"><strong>Margin kotor per tahun (P5)</strong><span>Margin Kotor dan Persentase Margin adalah calculated member, tidak ada kolomnya di fakta. Tahun 2013 dan 2014 negatif.</span></span><span class="pv-asal">Analysis</span><em>Buka</em></a></li>
    </ol>
  </section>
  <section class="pv-lembar pv-group" id="produk">
    <div class="pv-group-head"><span class="pv-no">03</span><h2>Produk</h2><span class="pv-count">2 query</span></div>
    <ol class="pv-daftar">
        <li><a class="pv-baris" href="view.jsp?query=produk_kategori"><b class="pv-q">04</b><span class="pv-teks"><strong>Margin per kategori</strong><span>Nilai penjualan, biaya, margin kotor, persentase margin, dan diskon per kategori. Klik + untuk turun ke subkategori lalu ke produk.</span></span><span class="pv-asal">Analysis</span><em>Buka</em></a></li>
        <li><a class="pv-baris" href="view.jsp?query=produk_bawah_biaya"><b class="pv-q">05</b><span class="pv-teks"><strong>Sepuluh produk dengan margin paling negatif (P5)</strong><span>Produk yang dijual di bawah biaya standar. Jumlah Baris Pesanan = banyaknya baris pesanan produk itu.</span></span><span class="pv-asal">Analysis</span><em>Buka</em></a></li>
    </ol>
  </section>
  <section class="pv-lembar pv-group" id="sales">
    <div class="pv-group-head"><span class="pv-no">04</span><h2>Sales person</h2><span class="pv-count">2 query</span></div>
    <ol class="pv-daftar">
        <li><a class="pv-baris" href="view.jsp?query=sales_person"><b class="pv-q">06</b><span class="pv-teks"><strong>Sepuluh sales person terbesar pada 2012 (P2)</strong><span>Level Sales Person ada di bawah Wilayah Tugas, jadi orang yang pindah wilayah tampil dua kali. Ganti tahun lewat navigator (tombol kubus) atau editor MDX.</span></span><span class="pv-asal">Analysis</span><em>Buka</em></a></li>
        <li><a class="pv-baris" href="view.jsp?query=sales_pindah"><b class="pv-q">07</b><span class="pv-teks"><strong>Sales person pada 2012 menurut wilayah tugas</strong><span>Semua anggota level Sales Person pada 2012. Tiga orang muncul dua kali karena pindah wilayah: batasan hierarki yang dicatat sebagai kendala.</span></span><span class="pv-asal">Analysis</span><em>Buka</em></a></li>
    </ol>
  </section>
  <section class="pv-lembar pv-group" id="wilayah">
    <div class="pv-group-head"><span class="pv-no">05</span><h2>Wilayah</h2><span class="pv-count">1 query</span></div>
    <ol class="pv-daftar">
        <li><a class="pv-baris" href="view.jsp?query=wilayah"><b class="pv-q">08</b><span class="pv-teks"><strong>Penjualan per wilayah per tahun (P3)</strong><span>Wilayah mana yang terbesar dan bagaimana trennya per tahun? Baris diurutkan dari nilai terbesar. Tahun 2011 dan 2014 belum penuh.</span></span><span class="pv-asal">Analysis</span><em>Buka</em></a></li>
    </ol>
  </section>
  <section class="pv-lembar pv-group" id="promosi">
    <div class="pv-group-head"><span class="pv-no">06</span><h2>Promosi</h2><span class="pv-count">1 query</span></div>
    <ol class="pv-daftar">
        <li><a class="pv-baris" href="view.jsp?query=promosi"><b class="pv-q">09</b><span class="pv-teks"><strong>Nilai diskon per jenis promosi per kategori (P4)</strong><span>Jenis promosi mana yang memberi diskon terbesar, untuk kategori apa, dan berapa unit yang terjual. No Discount tampil dengan diskon 0.</span></span><span class="pv-asal">Analysis</span><em>Buka</em></a></li>
    </ol>
  </section>
  <section class="pv-lembar pv-group" id="reseller">
    <div class="pv-group-head"><span class="pv-no">07</span><h2>Reseller</h2><span class="pv-count">1 query</span></div>
    <ol class="pv-daftar">
        <li><a class="pv-baris" href="view.jsp?query=reseller_tipe"><b class="pv-q">10</b><span class="pv-teks"><strong>Penjualan dan margin per tipe bisnis</strong><span>Hierarki kedua dimensi Reseller (Tipe Bisnis). Hierarki utama Negara, Provinsi, Kota, Reseller bisa dipilih lewat navigator.</span></span><span class="pv-asal">Analysis</span><em>Buka</em></a></li>
    </ol>
  </section>
  <section class="pv-lembar pv-group" id="data">
    <div class="pv-group-head"><span class="pv-no">08</span><h2>Catatan data</h2><span class="pv-count">2 query</span></div>
    <ol class="pv-daftar">
        <li><a class="pv-baris" href="view.jsp?query=produk_707"><b class="pv-q">11</b><span class="pv-teks"><strong>Uji SCD tipe 2: produk 707</strong><span>Produk 707 punya tiga versi biaya di dim_produk, tetapi di cube tampil satu anggota dengan total semua versi (level Produk memakai produk_id).</span></span><span class="pv-asal">Analysis</span><em>Buka</em></a></li>
        <li><a class="pv-baris" href="view.jsp?query=tanggal_kirim"><b class="pv-q">12</b><span class="pv-teks"><strong>Pesanan per tahun kirim (tiga peran tanggal)</strong><span>Dimensi Tanggal yang sama dipakai tiga kali: Tanggal Pesan, Tanggal Jatuh Tempo, Tanggal Kirim (role-playing). Di sini dipakai sebagai tahun kirim.</span></span><span class="pv-asal">Analysis</span><em>Buka</em></a></li>
    </ol>
  </section>
  <section class="pv-lembar pv-group" id="eksplorasi">
    <div class="pv-group-head"><span class="pv-no">09</span><h2>Eksplorasi</h2><span class="pv-count">3 query</span></div>
    <ol class="pv-daftar">
        <li><a class="pv-baris" href="view.jsp?query=reseller_pareto"><b class="pv-q">13</b><span class="pv-teks"><strong>20 reseller terbesar (E1)</strong><span>Reseller dengan nilai penjualan terbesar beserta margin kotornya. Baris teratas sama dengan batang paling kiri di grafik Pareto. Pindahkan Tanggal Pesan ke filter untuk memilih tahun.</span></span><span class="pv-asal">Eksplorasi</span><em>Buka</em></a></li>
        <li><a class="pv-baris" href="view.jsp?query=perubahan_kategori"><b class="pv-q">14</b><span class="pv-teks"><strong>Kategori per tahun (E2)</strong><span>Nilai penjualan dan margin kotor tiap kategori per tahun pesan. Selisih dua kolom tahun = batang perubahan di waterfall bila periodenya setahun penuh. Klik + pada kategori untuk turun ke subkategori.</span></span><span class="pv-asal">Eksplorasi</span><em>Buka</em></a></li>
        <li><a class="pv-baris" href="view.jsp?query=arus"><b class="pv-q">15</b><span class="pv-teks"><strong>Kategori × negara × tipe reseller (E4)</strong><span>Satu baris per jalur utuh di Sankey: kategori produk, negara wilayah penjualan, dan tipe bisnis reseller, dengan nilai penjualan dan margin kotornya.</span></span><span class="pv-asal">Eksplorasi</span><em>Buka</em></a></li>
    </ol>
  </section>

  <section class="pv-lembar pv-tips" id="cara-pakai">
    <div class="pv-group-head"><span class="pv-no">?</span><h2>Cara pakai singkat</h2></div>
    <ol class="pv-langkah">
      <li>Klik tanda <b>+</b> atau <b>&minus;</b> di judul baris atau kolom untuk drill down atau menutup kembali.</li>
      <li>Tombol <b>kubus</b> di toolbar membuka navigator: pindahkan dimensi ke baris, kolom, atau filter (mis. ganti tahun).</li>
      <li>Tombol <b>tukar sumbu</b> memutar tabel. Tombol <b>grafik</b> menampilkan chart dari tabel yang sama.</li>
      <li>Ikon <b>Excel</b> dan <b>PDF</b> mengekspor tampilan saat ini.</li>
    </ol>
  </section>
  </div>
</main>
<footer class="pv-footer">Sumber: data warehouse Kelompok 7, schema <code>/WEB-INF/queries/schema-reseller.xml</code> (salinan <code>olap/schema.xml</code>). Mondrian dan JPivot.</footer>
</body>
</html>
