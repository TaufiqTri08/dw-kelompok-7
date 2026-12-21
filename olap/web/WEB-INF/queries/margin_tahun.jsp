<%@ page session="true" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://www.tonbeller.com/jpivot" prefix="jp" %>
<%@ taglib uri="http://java.sun.com/jstl/core" prefix="c" %>
<%-- Dibuat oleh buat_query.py dari queries.json. Jangan diedit langsung; ubah queries.json lalu jalankan ulang. --%>

<jp:mondrianQuery id="query01" jdbcDriver="com.mysql.jdbc.Driver"
  jdbcUrl="jdbc:mysql://localhost:3306/dw_kelompok_7?user=dw_baca&password=GANTI_KATA_SANDI&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8"
  catalogUri="/WEB-INF/queries/schema-reseller.xml">
SELECT {[Measures].[Nilai Penjualan], [Measures].[Total Biaya Produk], [Measures].[Margin Kotor], [Measures].[Persentase Margin]} ON COLUMNS,
       NON EMPTY [Tanggal Pesan].[Tahun].Members ON ROWS
FROM [Penjualan Reseller]
</jp:mondrianQuery>

<c:set var="title01" scope="session">Margin kotor per tahun (P5)</c:set>
<c:set var="desc01" scope="session">Margin Kotor dan Persentase Margin adalah calculated member, tidak ada kolomnya di fakta. Tahun 2013 dan 2014 negatif.</c:set>
<c:set var="banding01" scope="session">SQL pembanding: olap/query-sql.sql, bagian P5 bagian 1. Sama dengan batang di panel Margin per tahun di Dashboard.</c:set>
<c:set var="kodeQuery01" scope="session">margin_tahun</c:set>
<c:set var="namaKelompok01" scope="session">Waktu</c:set>
<c:set var="bagian01" scope="session">waktu</c:set>
<c:set var="halaman01" scope="session">analysis.html</c:set>
<c:set var="namaHalaman01" scope="session">Analysis</c:set>
