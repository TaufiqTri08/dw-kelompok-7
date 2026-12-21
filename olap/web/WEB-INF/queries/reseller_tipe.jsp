<%@ page session="true" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://www.tonbeller.com/jpivot" prefix="jp" %>
<%@ taglib uri="http://java.sun.com/jstl/core" prefix="c" %>
<%-- Dibuat oleh buat_query.py dari queries.json. Jangan diedit langsung; ubah queries.json lalu jalankan ulang. --%>

<jp:mondrianQuery id="query01" jdbcDriver="com.mysql.jdbc.Driver"
  jdbcUrl="jdbc:mysql://localhost:3306/dw_kelompok_7?user=dw_baca&password=GANTI_KATA_SANDI&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8"
  catalogUri="/WEB-INF/queries/schema-reseller.xml">
SELECT {[Measures].[Nilai Penjualan], [Measures].[Margin Kotor], [Measures].[Persentase Margin], [Measures].[Jumlah Pesanan]} ON COLUMNS,
       NON EMPTY [Reseller.Tipe Bisnis].[Tipe Bisnis].Members ON ROWS
FROM [Penjualan Reseller]
</jp:mondrianQuery>

<c:set var="title01" scope="session">Penjualan dan margin per tipe bisnis</c:set>
<c:set var="desc01" scope="session">Hierarki kedua dimensi Reseller (Tipe Bisnis). Hierarki utama Negara, Provinsi, Kota, Reseller bisa dipilih lewat navigator.</c:set>
<c:set var="banding01" scope="session">SQL pembanding: jumlahkan per tipe_bisnis dari dim_reseller (lihat docs/cek-angka.md, bagian Reseller). Sama dengan tabel Per tipe bisnis di Analysis.</c:set>
<c:set var="kodeQuery01" scope="session">reseller_tipe</c:set>
<c:set var="namaKelompok01" scope="session">Reseller</c:set>
<c:set var="bagian01" scope="session">reseller</c:set>
<c:set var="halaman01" scope="session">analysis.html</c:set>
<c:set var="namaHalaman01" scope="session">Analysis</c:set>
