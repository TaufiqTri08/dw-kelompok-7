<%@ page session="true" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://www.tonbeller.com/jpivot" prefix="jp" %>
<%@ taglib uri="http://java.sun.com/jstl/core" prefix="c" %>
<%-- Dibuat oleh buat_query.py dari queries.json. Jangan diedit langsung; ubah queries.json lalu jalankan ulang. --%>

<jp:mondrianQuery id="query01" jdbcDriver="com.mysql.jdbc.Driver"
  jdbcUrl="jdbc:mysql://localhost:3306/dw_kelompok_7?user=dw_baca&password=GANTI_KATA_SANDI&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8"
  catalogUri="/WEB-INF/queries/schema-reseller.xml">
SELECT {[Measures].[Nilai Penjualan], [Measures].[Total Biaya Produk], [Measures].[Margin Kotor], [Measures].[Persentase Margin], [Measures].[Nilai Diskon], [Measures].[Jumlah Baris Pesanan]} ON COLUMNS,
       NON EMPTY [Produk].[Kategori].Members ON ROWS
FROM [Penjualan Reseller]
</jp:mondrianQuery>

<c:set var="title01" scope="session">Margin per kategori</c:set>
<c:set var="desc01" scope="session">Nilai penjualan, biaya, margin kotor, persentase margin, dan diskon per kategori. Klik + untuk turun ke subkategori lalu ke produk.</c:set>
<c:set var="banding01" scope="session">SQL pembanding: jumlahkan per kategori dari tabel fakta (lihat docs/cek-angka.md, bagian Produk). Sama dengan tabel Per kategori di Analysis.</c:set>
<c:set var="kodeQuery01" scope="session">produk_kategori</c:set>
<c:set var="namaKelompok01" scope="session">Produk</c:set>
<c:set var="bagian01" scope="session">produk</c:set>
<c:set var="halaman01" scope="session">analysis.html</c:set>
<c:set var="namaHalaman01" scope="session">Analysis</c:set>
