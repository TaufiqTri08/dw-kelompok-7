<%@ page session="true" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://www.tonbeller.com/jpivot" prefix="jp" %>
<%@ taglib uri="http://java.sun.com/jstl/core" prefix="c" %>
<%-- Dibuat oleh buat_query.py dari queries.json. Jangan diedit langsung; ubah queries.json lalu jalankan ulang. --%>

<jp:mondrianQuery id="query01" jdbcDriver="com.mysql.jdbc.Driver"
  jdbcUrl="jdbc:mysql://localhost:3306/dw_kelompok_7?user=dw_baca&password=GANTI_KATA_SANDI&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8"
  catalogUri="/WEB-INF/queries/schema-reseller.xml">
SELECT {[Measures].[Nilai Penjualan], [Measures].[Nilai Diskon], [Measures].[Total Biaya Produk], [Measures].[Margin Kotor], [Measures].[Persentase Margin], [Measures].[Jumlah Pesanan], [Measures].[Jumlah Unit], [Measures].[Jumlah Baris Pesanan]} ON COLUMNS,
       NON EMPTY {[Tanggal Pesan].DefaultMember, [Tanggal Pesan].[Tahun].Members} ON ROWS
FROM [Penjualan Reseller]
</jp:mondrianQuery>

<c:set var="title01" scope="session">Total dan per tahun</c:set>
<c:set var="desc01" scope="session">Semua measure dan calculated member sekaligus: total keseluruhan dan per tahun pesan. Dasar untuk mencocokkan angka KPI di Dashboard.</c:set>
<c:set var="banding01" scope="session">SQL pembanding: olap/query-sql.sql, bagian U1 (total) dan P5 bagian 1 (per tahun). Nilai Penjualan total 80.487.704,20; Jumlah Pesanan 3.806.</c:set>
<c:set var="kodeQuery01" scope="session">ringkasan</c:set>
<c:set var="namaKelompok01" scope="session">Ringkasan</c:set>
<c:set var="bagian01" scope="session">ringkasan</c:set>
<c:set var="halaman01" scope="session">analysis.html</c:set>
<c:set var="namaHalaman01" scope="session">Analysis</c:set>
