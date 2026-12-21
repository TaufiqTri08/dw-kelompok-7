<%@ page session="true" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://www.tonbeller.com/jpivot" prefix="jp" %>
<%@ taglib uri="http://java.sun.com/jstl/core" prefix="c" %>
<%-- Dibuat oleh buat_query.py dari queries.json. Jangan diedit langsung; ubah queries.json lalu jalankan ulang. --%>

<jp:mondrianQuery id="query01" jdbcDriver="com.mysql.jdbc.Driver"
  jdbcUrl="jdbc:mysql://localhost:3306/dw_kelompok_7?user=dw_baca&password=GANTI_KATA_SANDI&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8"
  catalogUri="/WEB-INF/queries/schema-reseller.xml">
SELECT {[Measures].[Jumlah Pesanan], [Measures].[Nilai Penjualan]} ON COLUMNS,
       NON EMPTY [Tanggal Kirim].[Tahun].Members ON ROWS
FROM [Penjualan Reseller]
</jp:mondrianQuery>

<c:set var="title01" scope="session">Pesanan per tahun kirim (tiga peran tanggal)</c:set>
<c:set var="desc01" scope="session">Dimensi Tanggal yang sama dipakai tiga kali: Tanggal Pesan, Tanggal Jatuh Tempo, Tanggal Kirim (role-playing). Di sini dipakai sebagai tahun kirim.</c:set>
<c:set var="banding01" scope="session">SQL pembanding: kelompokkan per tahun dari tanggal_kirim_key (lihat docs/cek-angka.md, bagian Catatan data). Total tetap 3.806 pesanan.</c:set>
<c:set var="kodeQuery01" scope="session">tanggal_kirim</c:set>
<c:set var="namaKelompok01" scope="session">Catatan data</c:set>
<c:set var="bagian01" scope="session">data</c:set>
<c:set var="halaman01" scope="session">analysis.html</c:set>
<c:set var="namaHalaman01" scope="session">Analysis</c:set>
