<%@ page session="true" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://www.tonbeller.com/jpivot" prefix="jp" %>
<%@ taglib uri="http://java.sun.com/jstl/core" prefix="c" %>
<%-- Dibuat oleh buat_query.py dari queries.json. Jangan diedit langsung; ubah queries.json lalu jalankan ulang. --%>

<jp:mondrianQuery id="query01" jdbcDriver="com.mysql.jdbc.Driver"
  jdbcUrl="jdbc:mysql://localhost:3306/dw_kelompok_7?user=dw_baca&password=GANTI_KATA_SANDI&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8"
  catalogUri="/WEB-INF/queries/schema-reseller.xml">
SELECT {[Measures].[Nilai Penjualan], [Measures].[Margin Kotor], [Measures].[Persentase Margin]} ON COLUMNS,
       NON EMPTY CrossJoin(CrossJoin([Produk].[Kategori].Members, [Wilayah].[Negara].Members), [Reseller.Tipe Bisnis].[Tipe Bisnis].Members) ON ROWS
FROM [Penjualan Reseller]
</jp:mondrianQuery>

<c:set var="title01" scope="session">Kategori × negara × tipe reseller (E4)</c:set>
<c:set var="desc01" scope="session">Satu baris per jalur utuh di Sankey: kategori produk, negara wilayah penjualan, dan tipe bisnis reseller, dengan nilai penjualan dan margin kotornya.</c:set>
<c:set var="banding01" scope="session">SQL pembanding: blok Cara cek angka ini di laman Eksplorasi, E4. Sama dengan tabel Lihat sebagai tabel di bawah Sankey.</c:set>
<c:set var="kodeQuery01" scope="session">arus</c:set>
<c:set var="namaKelompok01" scope="session">Eksplorasi</c:set>
<c:set var="bagian01" scope="session">p9</c:set>
<c:set var="halaman01" scope="session">eksplorasi.html</c:set>
<c:set var="namaHalaman01" scope="session">Eksplorasi</c:set>
