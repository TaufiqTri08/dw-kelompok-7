<%@ page session="true" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://www.tonbeller.com/jpivot" prefix="jp" %>
<%@ taglib uri="http://java.sun.com/jstl/core" prefix="c" %>
<%-- Dibuat oleh buat_query.py dari queries.json. Jangan diedit langsung; ubah queries.json lalu jalankan ulang. --%>

<jp:mondrianQuery id="query01" jdbcDriver="com.mysql.jdbc.Driver"
  jdbcUrl="jdbc:mysql://localhost:3306/dw_kelompok_7?user=dw_baca&password=GANTI_KATA_SANDI&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8"
  catalogUri="/WEB-INF/queries/schema-reseller.xml">
SELECT {[Measures].[Margin Kotor], [Measures].[Jumlah Baris Pesanan]} ON COLUMNS,
       BottomCount(Filter([Produk].[Produk].Members, [Measures].[Margin Kotor] < 0), 10, [Measures].[Margin Kotor]) ON ROWS
FROM [Penjualan Reseller]
</jp:mondrianQuery>

<c:set var="title01" scope="session">Sepuluh produk dengan margin paling negatif (P5)</c:set>
<c:set var="desc01" scope="session">Produk yang dijual di bawah biaya standar. Jumlah Baris Pesanan = banyaknya baris pesanan produk itu.</c:set>
<c:set var="banding01" scope="session">SQL pembanding: olap/query-sql.sql, bagian P5 bagian 2. Sama dengan tabel Produk yang dijual di bawah biaya di Dashboard.</c:set>
<c:set var="kodeQuery01" scope="session">produk_bawah_biaya</c:set>
<c:set var="namaKelompok01" scope="session">Produk</c:set>
<c:set var="bagian01" scope="session">produk</c:set>
<c:set var="halaman01" scope="session">analysis.html</c:set>
<c:set var="namaHalaman01" scope="session">Analysis</c:set>
