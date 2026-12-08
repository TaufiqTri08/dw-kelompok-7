<?php
/*
 * cek-angka.php  |  Bukti angka Dashboard, Analysis, dan Eksplorasi sama dengan SQL mandiri. Kelompok 7 | Pertemuan 14
 *
 * Dijalankan dari terminal (BUKAN lewat browser), di folder dashboard:
 *     php cek-angka.php
 *
 * Yang dibandingkan: angka yang dipakai Dashboard, Analysis, dan Eksplorasi (api/fungsi.php, api/fungsi_eksplorasi.php) melawan SQL mandiri
 * yang ditulis berbeda (tanpa gabungan tabel bersama, langsung dari tabel fakta). Kalau ada gabungan tabel yang
 * menghilangkan atau menggandakan baris, selisihnya langsung terlihat di sini.
 * Hasil tiap baris: OK atau BEDA. Kode keluar 0 kalau semua OK, 1 kalau ada yang BEDA.
 *
 * Sesudah itu bandingkan tabel "Per tahun" di akhir keluaran dengan hasil query ringkasan dan margin_tahun
 * di OLAP view (angka OLAP dibaca dari layar, lihat docs/cek-angka.md).
 */
if (PHP_SAPI !== 'cli') { http_response_code(403); exit("Jalankan dari terminal: php cek-angka.php\n"); }

require __DIR__ . '/api/fungsi.php';
require __DIR__ . '/api/fungsi_eksplorasi.php';
if (!is_file(__DIR__ . '/api/config.php')) { fwrite(STDERR, "api/config.php belum ada. Salin dari config.example.php lalu isi.\n"); exit(2); }
$cfg = require __DIR__ . '/api/config.php';
try {
    $db = new PDO($cfg['dsn'], $cfg['user'], $cfg['pass'], [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC]);
} catch (PDOException $e) { fwrite(STDERR, "Koneksi gagal: " . $e->getMessage() . "\n"); exit(2); }

$beda = 0; $total = 0;
function cek(string $nama, $dash, $sql, float $toleransi = 0.01): void {
    global $beda, $total;
    $total++;
    $selisih = abs((float) $dash - (float) $sql);
    $ok = $selisih <= $toleransi + 1e-9;
    if (!$ok) $beda++;
    printf("%-58s %18s %18s %12s  %s\n", $nama, number_format((float) $dash, 4, ',', '.'), number_format((float) $sql, 4, ',', '.'),
           number_format((float) $dash - (float) $sql, 4, ',', '.'), $ok ? 'OK' : 'BEDA');
}
function satu(PDO $db, string $sql, array $p = []) { return ambil($db, $sql, $p)[0]; }

printf("%-58s %18s %18s %12s  %s\n", 'Pemeriksaan', 'Dashboard/Analysis', 'SQL mandiri', 'Selisih', 'Hasil');
echo str_repeat('-', 122), "\n";

// ---- 1. Total keseluruhan: langsung dari tabel fakta, tanpa JOIN ----
$k = kpi($db, null, null);
$m = satu($db, "SELECT SUM(nilai_penjualan) AS n, SUM(nilai_diskon) AS d, SUM(total_biaya_produk) AS b, COUNT(DISTINCT nomor_pesanan) AS o,
                       SUM(jumlah_unit) AS u, COUNT(*) AS r FROM fact_penjualan_reseller");
cek('Total: nilai penjualan',   $k['nilai_penjualan'], $m['n']);
cek('Total: nilai diskon',      $k['nilai_diskon'],    $m['d']);
cek('Total: margin kotor',      $k['margin_kotor'],    (float) $m['n'] - (float) $m['b']);
cek('Total: jumlah pesanan',    $k['jumlah_pesanan'],  $m['o'], 0);
cek('Total: jumlah unit',       $k['jumlah_unit'],     $m['u'], 0);
cek('Total: baris fakta',       $k['baris'],           $m['r'], 0);

// ---- 2. Angka acuan rekonsiliasi (laporan/pekan-13.md bagian 2); selisih sampai 0,03 = pembulatan 4 desimal ----
cek('Acuan pekan 13: nilai penjualan 80.487.704,18', $k['nilai_penjualan'], 80487704.18, 0.03);
cek('Acuan pekan 13: nilai diskon 527.507,91',       $k['nilai_diskon'],    527507.91,   0.03);
cek('Acuan pekan 13: margin kotor 476.896,95',       $k['margin_kotor'],    476896.95,   0.03);
cek('Acuan pekan 13: pesanan 3.806',                 $k['jumlah_pesanan'],  3806, 0);
cek('Acuan pekan 13: unit 214.516',                  $k['jumlah_unit'],     214516, 0);
cek('Acuan pekan 13: baris fakta 60.919',            $k['baris'],           60919, 0);

// ---- 3. Per tahun pesan (cocok dengan query ringkasan dan margin_tahun di OLAP view) ----
$tahun = margin_tahun($db, null);
$sumN = 0; $sumM = 0; $sumO = 0;
foreach ($tahun as $t) {
    $s = satu($db, "SELECT SUM(nilai_penjualan) AS n, SUM(total_biaya_produk) AS b, COUNT(DISTINCT nomor_pesanan) AS o FROM fact_penjualan_reseller
                    WHERE tanggal_pesan_key IN (SELECT tanggal_key FROM dim_tanggal WHERE tahun = :th)", [':th' => $t['tahun']]);
    cek("Tahun {$t['tahun']}: nilai penjualan", $t['nilai'],  $s['n']);
    cek("Tahun {$t['tahun']}: margin kotor",    $t['margin'], (float) $s['n'] - (float) $s['b']);
    cek("Tahun {$t['tahun']}: jumlah pesanan",  $t['pesanan'], $s['o'], 0);
    $sumN += $t['nilai']; $sumM += $t['margin']; $sumO += $t['pesanan'];
}
cek('Jumlah semua tahun = total: nilai penjualan', $sumN, $k['nilai_penjualan'], 0.05);
cek('Jumlah semua tahun = total: margin kotor',    $sumM, $k['margin_kotor'],    0.05);
cek('Jumlah semua tahun = total: jumlah pesanan',  $sumO, $k['jumlah_pesanan'],  0);

// ---- 4. Per wilayah (P3), setiap tahun dan seluruh waktu ----
foreach (array_merge([null], array_column($tahun, 'tahun')) as $th) {
    $w = wilayah_nilai($db, $th);
    $sql = "SELECT SUM(f.nilai_penjualan) AS n FROM fact_penjualan_reseller f
            WHERE f.wilayah_key IN (SELECT wilayah_key FROM dim_wilayah WHERE wilayah_key <> -1)" .
           ($th === null ? '' : " AND f.tanggal_pesan_key IN (SELECT tanggal_key FROM dim_tanggal WHERE tahun = :th)");
    $s = satu($db, $sql, $th === null ? [] : [':th' => $th]);
    cek('Wilayah ' . ($th ?? 'semua tahun') . ': jumlah semua wilayah', array_sum(array_column($w, 'nilai')), $s['n']);
}

// ---- 4b. Garis tren per wilayah (P3): jumlah semua tahun dan semua wilayah = total, dan tiap wilayah sama dengan batangnya ----
$tren = wilayah_tren($db);
cek('Tren wilayah: jumlah semua tahun dan wilayah = total', array_sum(array_column($tren, 'nilai')), array_sum(array_column(wilayah_nilai($db, null), 'nilai')), 0.05);
foreach (wilayah_nilai($db, null) as $wr) {
    $jml = 0.0; foreach ($tren as $tr) { if ($tr['nama_wilayah'] === $wr['nama_wilayah']) $jml += $tr['nilai']; }
    cek('Tren wilayah ' . $wr['nama_wilayah'] . ': jumlah tahun = batang', $jml, $wr['nilai'], 0.05);
}

// ---- 5. Diskon per jenis promosi (P4): jumlah semua sel = total diskon ----
cek('Promosi: jumlah semua sel diskon = total diskon', array_sum(array_column(promosi_diskon($db, null, null), 'diskon')), $m['d'], 0.05);

// ---- 6. Produk di bawah biaya (P5): sepuluh margin paling negatif, SQL mandiri tanpa konstanta DARI ----
$dash = produk_bawah_biaya($db, null, null);
$mandiri = ambil($db, "SELECT p.produk_id, SUM(f.nilai_penjualan - f.total_biaya_produk) AS margin
                       FROM fact_penjualan_reseller f, dim_produk p WHERE p.produk_key = f.produk_key
                       GROUP BY p.produk_id HAVING SUM(f.nilai_penjualan - f.total_biaya_produk) < 0 ORDER BY margin ASC LIMIT 10");
cek('Produk di bawah biaya: banyak baris (maks 10)', count($dash), count($mandiri), 0);
foreach ($dash as $i => $r) {
    if (!isset($mandiri[$i])) break;
    cek('  peringkat ' . ($i + 1) . ' produk ' . $r['produk_id'] . ' vs ' . $mandiri[$i]['produk_id'], $r['margin'], $mandiri[$i]['margin']);
    cek('  peringkat ' . ($i + 1) . ' nomor produk sama', $r['produk_id'], $mandiri[$i]['produk_id'], 0);
}

// ---- 6b. P1 (nilai penjualan per kuartal per kategori): tiap sel dihitung ulang dengan SQL mandiri ----
$kuartal = tren_kuartal($db, null, null);
$jumlahK = 0.0; $selisihMaks = 0.0;
foreach ($kuartal as $r) {
    $s = satu($db, "SELECT SUM(nilai_penjualan) AS n FROM fact_penjualan_reseller
                    WHERE tanggal_pesan_key IN (SELECT tanggal_key FROM dim_tanggal WHERE tahun = :th AND kuartal = :q)
                      AND produk_key IN (SELECT produk_key FROM dim_produk WHERE kategori = :k)",
              [':th' => $r['tahun'], ':q' => $r['kuartal'], ':k' => $r['kategori']]);
    $jumlahK += $r['nilai'];
    $selisihMaks = max($selisihMaks, abs((float) $r['nilai'] - (float) $s['n']));
    if ((int) $r['tahun'] === 2011 && (int) $r['kuartal'] === 2) cek("Kuartal 2011 K2 {$r['kategori']}", $r['nilai'], $s['n']);
}
cek('Kuartal: jumlah semua sel = total nilai penjualan', $jumlahK, $k['nilai_penjualan'], 0.05);
cek('Kuartal: selisih terbesar satu sel melawan SQL mandiri (' . count($kuartal) . ' sel)', $selisihMaks, 0, 0.01);

// ---- 6c. P2 (sales person terbesar, tahun 2012): tiga teratas per versi (seperti cube) dan per orang (acuan bisnis) ----
foreach (['versi' => 'per versi', 'orang' => 'per orang'] as $mode => $ket) {
    $sp = sales_person($db, 2012, null, $mode);
    $grup = $mode === 'versi' ? 'sp.wilayah_tugas, sp.sales_person_id' : 'sp.sales_person_id';
    $mand = ambil($db, "SELECT sp.sales_person_id, SUM(f.nilai_penjualan) AS nilai
                        FROM fact_penjualan_reseller f, dim_sales_person sp
                        WHERE sp.sales_person_key = f.sales_person_key
                          AND f.tanggal_pesan_key IN (SELECT tanggal_key FROM dim_tanggal WHERE tahun = 2012)
                        GROUP BY $grup ORDER BY nilai DESC, sp.sales_person_id LIMIT 3");
    foreach (array_slice($sp, 0, 3) as $i => $r) {
        if (!isset($mand[$i])) break;
        cek("Sales person 2012 $ket: peringkat " . ($i + 1) . ' ' . $r['nama'], $r['nilai'], $mand[$i]['nilai']);
        cek("Sales person 2012 $ket: peringkat " . ($i + 1) . ' nomor orang sama', $r['sales_person_id'], $mand[$i]['sales_person_id'], 0);
    }
}

// ---- 7. Laman Eksplorasi (E1 sampai E4), tanpa filter ----
$par = eks_pareto($db, null, null);
$s7 = satu($db, "SELECT COUNT(DISTINCT reseller_key) AS n FROM fact_penjualan_reseller");
cek('Eksplorasi E1: jumlah semua reseller = total',      array_sum(array_column($par['reseller'], 'nilai')), $m['n'], 0.05);
cek('Eksplorasi E1: banyak reseller',                    $par['ringkasan']['reseller'], $s7['n'], 0);
$perR = array_map('floatval', array_column(ambil($db, "SELECT reseller_key, SUM(nilai_penjualan) AS n FROM fact_penjualan_reseller GROUP BY reseller_key ORDER BY n DESC"), 'n'));
$n20 = (int) ceil(count($perR) * 0.2);
cek('Eksplorasi E1: porsi 20% reseller teratas',         $par['ringkasan']['porsi20'], array_sum(array_slice($perR, 0, $n20)) / array_sum($perR), 0.000001);

$pr = eks_perubahan($db, null);
if ($pr['ada']) {
    $ps = $pr['periode'];
    $antara = fn($a, $b) => satu($db, "SELECT SUM(nilai_penjualan) AS n, SUM(total_biaya_produk) AS b FROM fact_penjualan_reseller
                                        WHERE tanggal_pesan_key IN (SELECT tanggal_key FROM dim_tanggal WHERE tanggal BETWEEN :a AND :b)", [':a' => $a, ':b' => $b]);
    $ini = $antara($ps['awal'], $ps['akhir']); $lalu = $antara($ps['awal_lalu'], $ps['akhir_lalu']);
    cek("Eksplorasi E2: nilai {$ps['awal']} s.d. {$ps['akhir']}",            $pr['total']['nilai_ini'],  $ini['n']);
    cek("Eksplorasi E2: nilai {$ps['awal_lalu']} s.d. {$ps['akhir_lalu']}",  $pr['total']['nilai_lalu'], $lalu['n']);
    cek('Eksplorasi E2: margin periode ini',               $pr['total']['margin_ini'],  (float) $ini['n'] - (float) $ini['b']);
    cek('Eksplorasi E2: margin periode lalu',              $pr['total']['margin_lalu'], (float) $lalu['n'] - (float) $lalu['b']);
}

$seb = eks_sebaran($db, null, null);
$semua = $seb['tipe'][0];
$s8 = satu($db, "SELECT COUNT(*) AS n FROM (SELECT nomor_pesanan FROM fact_penjualan_reseller GROUP BY nomor_pesanan HAVING SUM(nilai_penjualan) > 0) x");
cek('Eksplorasi E3: pesanan (Semua tipe)',               $semua['pesanan'], $s8['n'], 0);
cek('Eksplorasi E3: jumlah pesanan semua pita',          array_sum($semua['jumlah']), $semua['pesanan'], 0);
$s8b = satu($db, "SELECT COUNT(*) AS n FROM (SELECT nomor_pesanan FROM fact_penjualan_reseller GROUP BY nomor_pesanan
                  HAVING SUM(nilai_penjualan) > 0 AND SUM(nilai_penjualan - total_biaya_produk) < 0) x");
cek('Eksplorasi E3: pesanan rugi',                       $semua['porsi_rugi'] * $semua['pesanan'], $s8b['n'], 0.000001);

$arus = eks_arus($db, null, null);
cek('Eksplorasi E4: jumlah semua jalur = total nilai',   array_sum(array_column($arus, 'nilai')),  $m['n'], 0.05);
cek('Eksplorasi E4: jumlah semua jalur = total margin',  array_sum(array_column($arus, 'margin')), (float) $m['n'] - (float) $m['b'], 0.05);

echo str_repeat('-', 122), "\n";
printf("%d pemeriksaan, %d BEDA.\n\n", $total, $beda);

// ---- Tabel untuk dibandingkan dengan OLAP view (query ringkasan dan margin_tahun) ----
echo "Per tahun (bandingkan dengan OLAP view: ringkasan dan margin_tahun)\n";
printf("%-6s %18s %18s %18s %10s %10s\n", 'Tahun', 'Nilai penjualan', 'Total biaya', 'Margin kotor', '% margin', 'Pesanan');
foreach ($tahun as $t) {
    printf("%-6d %18s %18s %18s %9s%% %10s\n", $t['tahun'], number_format($t['nilai'], 2, ',', '.'), number_format($t['biaya'], 2, ',', '.'),
           number_format($t['margin'], 2, ',', '.'), $t['persen_margin'] === null ? '-' : number_format($t['persen_margin'] * 100, 2, ',', '.'),
           number_format($t['pesanan'], 0, ',', '.'));
}
printf("%-6s %18s %18s %18s %9s%% %10s\n", 'Total', number_format($k['nilai_penjualan'], 2, ',', '.'), number_format($k['total_biaya'], 2, ',', '.'),
       number_format($k['margin_kotor'], 2, ',', '.'), number_format($k['persen_margin'] * 100, 2, ',', '.'), number_format($k['jumlah_pesanan'], 0, ',', '.'));
exit($beda === 0 ? 0 : 1);
