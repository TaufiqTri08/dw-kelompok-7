<%@ page session="true" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://www.tonbeller.com/jpivot" prefix="jp" %>
<%@ taglib uri="http://java.sun.com/jstl/core" prefix="c" %>
<%-- Dibuat oleh buat_query.py dari queries.json. Jangan diedit langsung; ubah queries.json lalu jalankan ulang. --%>

<jp:mondrianQuery id="query01" jdbcDriver="com.mysql.jdbc.Driver"
  jdbcUrl="jdbc:mysql://localhost:3306/dw_kelompok_7?user=dw_baca&password=GANTI_KATA_SANDI&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8"
  catalogUri="/WEB-INF/queries/schema-reseller.xml">
SELECT NON EMPTY CrossJoin([Tanggal Pesan].[Tahun].Members, {[Measures].[Nilai Penjualan], [Measures].[Margin Kotor]}) ON COLUMNS,
       NON EMPTY [Produk].[Kategori].Members ON ROWS
FROM [Penjualan Reseller]
</jp:mondrianQuery>

<c:set var="title01" scope="session">Kategori per tahun (E2)</c:set>
<c:set var="desc01" scope="session">Nilai penjualan dan margin kotor tiap kategori per tahun pesan. Selisih dua kolom tahun = batang perubahan di waterfall bila periodenya setahun penuh. Klik + pada kategori untuk turun ke subkategori.</c:set>
<c:set var="banding01" scope="session">SQL pembanding: blok Cara cek angka ini di laman Eksplorasi, E2. Tahun pertama dan terakhir di data belum penuh, jadi waterfall memakai periode yang sama.</c:set>
<c:set var="kodeQuery01" scope="session">perubahan_kategori</c:set>
<c:set var="namaKelompok01" scope="session">Eksplorasi</c:set>
<c:set var="bagian01" scope="session">p7</c:set>
<c:set var="halaman01" scope="session">eksplorasi.html</c:set>
<c:set var="namaHalaman01" scope="session">Eksplorasi</c:set>
