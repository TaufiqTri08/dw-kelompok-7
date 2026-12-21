<%@ page session="true" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://www.tonbeller.com/jpivot" prefix="jp" %>
<%@ taglib uri="http://java.sun.com/jstl/core" prefix="c" %>
<%-- Dibuat oleh buat_query.py dari queries.json. Jangan diedit langsung; ubah queries.json lalu jalankan ulang. --%>

<jp:mondrianQuery id="query01" jdbcDriver="com.mysql.jdbc.Driver"
  jdbcUrl="jdbc:mysql://localhost:3306/dw_kelompok_7?user=dw_baca&password=GANTI_KATA_SANDI&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8"
  catalogUri="/WEB-INF/queries/schema-reseller.xml">
SELECT {[Measures].[Nilai Penjualan], [Measures].[Margin Kotor], [Measures].[Persentase Margin], [Measures].[Jumlah Pesanan]} ON COLUMNS,
       TopCount([Reseller].[Reseller].Members, 20, [Measures].[Nilai Penjualan]) ON ROWS
FROM [Penjualan Reseller]
</jp:mondrianQuery>

<c:set var="title01" scope="session">20 reseller terbesar (E1)</c:set>
<c:set var="desc01" scope="session">Reseller dengan nilai penjualan terbesar beserta margin kotornya. Baris teratas sama dengan batang paling kiri di grafik Pareto. Pindahkan Tanggal Pesan ke filter untuk memilih tahun.</c:set>
<c:set var="banding01" scope="session">SQL pembanding: blok Cara cek angka ini di laman Eksplorasi, E1 (query pertama, 20 baris teratas).</c:set>
<c:set var="kodeQuery01" scope="session">reseller_pareto</c:set>
<c:set var="namaKelompok01" scope="session">Eksplorasi</c:set>
<c:set var="bagian01" scope="session">p6</c:set>
<c:set var="halaman01" scope="session">eksplorasi.html</c:set>
<c:set var="namaHalaman01" scope="session">Eksplorasi</c:set>
