<%@ page session="true" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://www.tonbeller.com/jpivot" prefix="jp" %>
<%@ taglib uri="http://java.sun.com/jstl/core" prefix="c" %>
<%-- Dibuat oleh buat_query.py dari queries.json. Jangan diedit langsung; ubah queries.json lalu jalankan ulang. --%>

<jp:mondrianQuery id="query01" jdbcDriver="com.mysql.jdbc.Driver"
  jdbcUrl="jdbc:mysql://localhost:3306/dw_kelompok_7?user=dw_baca&password=GANTI_KATA_SANDI&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8"
  catalogUri="/WEB-INF/queries/schema-reseller.xml">
SELECT {[Measures].[Nilai Penjualan], [Measures].[Jumlah Unit], [Measures].[Jumlah Baris Pesanan]} ON COLUMNS,
       {[Produk].[Accessories].[Helmets].[Sport-100 Helmet, Red]} ON ROWS
FROM [Penjualan Reseller]
</jp:mondrianQuery>

<c:set var="title01" scope="session">Uji SCD tipe 2: produk 707</c:set>
<c:set var="desc01" scope="session">Produk 707 punya tiga versi biaya di dim_produk, tetapi di cube tampil satu anggota dengan total semua versi (level Produk memakai produk_id).</c:set>
<c:set var="banding01" scope="session">SQL pembanding: olap/query-sql.sql, bagian U2. Jumlah Baris Pesanan harus 853.</c:set>
<c:set var="kodeQuery01" scope="session">produk_707</c:set>
<c:set var="namaKelompok01" scope="session">Catatan data</c:set>
<c:set var="bagian01" scope="session">data</c:set>
<c:set var="halaman01" scope="session">analysis.html</c:set>
<c:set var="namaHalaman01" scope="session">Analysis</c:set>
