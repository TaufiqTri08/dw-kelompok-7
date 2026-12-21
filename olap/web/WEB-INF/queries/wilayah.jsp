<%@ page session="true" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://www.tonbeller.com/jpivot" prefix="jp" %>
<%@ taglib uri="http://java.sun.com/jstl/core" prefix="c" %>
<%-- Dibuat oleh buat_query.py dari queries.json. Jangan diedit langsung; ubah queries.json lalu jalankan ulang. --%>

<jp:mondrianQuery id="query01" jdbcDriver="com.mysql.jdbc.Driver"
  jdbcUrl="jdbc:mysql://localhost:3306/dw_kelompok_7?user=dw_baca&password=GANTI_KATA_SANDI&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8"
  catalogUri="/WEB-INF/queries/schema-reseller.xml">
SELECT NON EMPTY CrossJoin([Tanggal Pesan].[Tahun].Members, {[Measures].[Nilai Penjualan], [Measures].[Jumlah Unit]}) ON COLUMNS,
       NON EMPTY Order([Wilayah].[Wilayah].Members, [Measures].[Nilai Penjualan], BDESC) ON ROWS
FROM [Penjualan Reseller]
</jp:mondrianQuery>

<c:set var="title01" scope="session">Penjualan per wilayah per tahun (P3)</c:set>
<c:set var="desc01" scope="session">Wilayah mana yang terbesar dan bagaimana trennya per tahun? Baris diurutkan dari nilai terbesar. Tahun 2011 dan 2014 belum penuh.</c:set>
<c:set var="banding01" scope="session">SQL pembanding: olap/query-sql.sql, bagian P3. Sama dengan batang di panel Penjualan per wilayah di Dashboard (filter Tahun = Semua).</c:set>
<c:set var="kodeQuery01" scope="session">wilayah</c:set>
<c:set var="namaKelompok01" scope="session">Wilayah</c:set>
<c:set var="bagian01" scope="session">wilayah</c:set>
<c:set var="halaman01" scope="session">analysis.html</c:set>
<c:set var="namaHalaman01" scope="session">Analysis</c:set>
