<%@ page session="true" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://www.tonbeller.com/jpivot" prefix="jp" %>
<%@ taglib uri="http://java.sun.com/jstl/core" prefix="c" %>
<%-- Dibuat oleh buat_query.py dari queries.json. Jangan diedit langsung; ubah queries.json lalu jalankan ulang. --%>

<jp:mondrianQuery id="query01" jdbcDriver="com.mysql.jdbc.Driver"
  jdbcUrl="jdbc:mysql://localhost:3306/dw_kelompok_7?user=dw_baca&password=GANTI_KATA_SANDI&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8"
  catalogUri="/WEB-INF/queries/schema-reseller.xml">
SELECT {[Measures].[Nilai Penjualan], [Measures].[Margin Kotor], [Measures].[Jumlah Pesanan]} ON COLUMNS,
       NON EMPTY TopCount([Sales Person].[Sales Person].Members, 10, [Measures].[Nilai Penjualan]) ON ROWS
FROM [Penjualan Reseller]
WHERE ([Tanggal Pesan].[2012])
</jp:mondrianQuery>

<c:set var="title01" scope="session">Sepuluh sales person terbesar pada 2012 (P2)</c:set>
<c:set var="desc01" scope="session">Level Sales Person ada di bawah Wilayah Tugas, jadi orang yang pindah wilayah tampil dua kali. Ganti tahun lewat navigator (tombol kubus) atau editor MDX.</c:set>
<c:set var="banding01" scope="session">SQL pembanding: olap/query-sql.sql, bagian P2 (per wilayah tugas, sama dengan tabel ini) dan P2-orang (per orang).</c:set>
<c:set var="kodeQuery01" scope="session">sales_person</c:set>
<c:set var="namaKelompok01" scope="session">Sales person</c:set>
<c:set var="bagian01" scope="session">sales</c:set>
<c:set var="halaman01" scope="session">analysis.html</c:set>
<c:set var="namaHalaman01" scope="session">Analysis</c:set>
