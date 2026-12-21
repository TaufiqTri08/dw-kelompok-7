<%@ page session="true" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://www.tonbeller.com/jpivot" prefix="jp" %>
<%@ taglib uri="http://java.sun.com/jstl/core" prefix="c" %>
<%-- Dibuat oleh buat_query.py dari queries.json. Jangan diedit langsung; ubah queries.json lalu jalankan ulang. --%>

<jp:mondrianQuery id="query01" jdbcDriver="com.mysql.jdbc.Driver"
  jdbcUrl="jdbc:mysql://localhost:3306/dw_kelompok_7?user=dw_baca&password=GANTI_KATA_SANDI&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8"
  catalogUri="/WEB-INF/queries/schema-reseller.xml">
SELECT NON EMPTY [Produk].[Kategori].Members ON COLUMNS,
       NON EMPTY [Tanggal Pesan].[Kuartal].Members ON ROWS
FROM [Penjualan Reseller]
WHERE ([Measures].[Nilai Penjualan])
</jp:mondrianQuery>

<c:set var="title01" scope="session">Nilai penjualan per kuartal per kategori (P1)</c:set>
<c:set var="desc01" scope="session">Kategori produk apa yang tumbuh paling cepat dari kuartal ke kuartal? Baris: kuartal di bawah tahun. Kolom: kategori. Klik + pada tahun atau kategori untuk turun ke subkategori.</c:set>
<c:set var="banding01" scope="session">SQL pembanding: olap/query-sql.sql, bagian P1. Kuartal 2011 K2 dan 2014 K2 belum penuh.</c:set>
<c:set var="kodeQuery01" scope="session">waktu_kuartal</c:set>
<c:set var="namaKelompok01" scope="session">Waktu</c:set>
<c:set var="bagian01" scope="session">waktu</c:set>
<c:set var="halaman01" scope="session">analysis.html</c:set>
<c:set var="namaHalaman01" scope="session">Analysis</c:set>
