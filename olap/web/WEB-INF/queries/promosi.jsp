<%@ page session="true" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://www.tonbeller.com/jpivot" prefix="jp" %>
<%@ taglib uri="http://java.sun.com/jstl/core" prefix="c" %>
<%-- Dibuat oleh buat_query.py dari queries.json. Jangan diedit langsung; ubah queries.json lalu jalankan ulang. --%>

<jp:mondrianQuery id="query01" jdbcDriver="com.mysql.jdbc.Driver"
  jdbcUrl="jdbc:mysql://localhost:3306/dw_kelompok_7?user=dw_baca&password=GANTI_KATA_SANDI&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8"
  catalogUri="/WEB-INF/queries/schema-reseller.xml">
SELECT NON EMPTY CrossJoin([Produk].[Kategori].Members, {[Measures].[Nilai Diskon], [Measures].[Jumlah Unit]}) ON COLUMNS,
       NON EMPTY [Promosi].[Jenis Promosi].Members ON ROWS
FROM [Penjualan Reseller]
</jp:mondrianQuery>

<c:set var="title01" scope="session">Nilai diskon per jenis promosi per kategori (P4)</c:set>
<c:set var="desc01" scope="session">Jenis promosi mana yang memberi diskon terbesar, untuk kategori apa, dan berapa unit yang terjual. No Discount tampil dengan diskon 0.</c:set>
<c:set var="banding01" scope="session">SQL pembanding: olap/query-sql.sql, bagian P4. Sama dengan batang bertumpuk di panel Diskon per promosi di Dashboard.</c:set>
<c:set var="kodeQuery01" scope="session">promosi</c:set>
<c:set var="namaKelompok01" scope="session">Promosi</c:set>
<c:set var="bagian01" scope="session">promosi</c:set>
<c:set var="halaman01" scope="session">analysis.html</c:set>
<c:set var="namaHalaman01" scope="session">Analysis</c:set>
