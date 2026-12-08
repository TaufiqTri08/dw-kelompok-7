<?php
/*
 * fungsi.php  |  Kumpulan query untuk api.php (Dashboard dan Analysis), star schema dw_kelompok_7.
 * Kelompok 7 | Penjualan Reseller | Pertemuan 14
 *
 * Aturan yang dipegang di semua fungsi:
 *  - Browser tidak pernah mengirim SQL. Browser hanya memilih nama query (?q=) dan nilai filter.
 *  - Nilai filter selalu lewat parameter (prepared statement), tidak pernah disambung ke teks SQL.
 *  - Satu-satunya yang disambung ke SQL adalah angka yang sudah dipaksa menjadi integer (LIMIT, OFFSET).
 *  - Margin kotor dihitung (nilai_penjualan - total_biaya_produk), tidak ada kolomnya di fakta. Sama dengan cube.
 *  - Semua tanggal acuan memakai tanggal PESAN (tanggal_pesan_key), sama dengan dimensi "Tanggal Pesan" di cube.
 */

// Gabungan tabel yang dipakai hampir semua query. Alias: f fakta, t tanggal pesan, p produk, w wilayah.
const DARI = "FROM fact_penjualan_reseller f
JOIN dim_tanggal  t ON t.tanggal_key = f.tanggal_pesan_key
JOIN dim_produk   p ON p.produk_key  = f.produk_key
JOIN dim_wilayah  w ON w.wilayah_key = f.wilayah_key";

// Rumus margin kotor di tingkat baris fakta. Dipakai di dalam SUM(...).
const MARGIN = "f.nilai_penjualan - f.total_biaya_produk";

// Tahun contoh untuk perbandingan P2 (sama dengan olap/query.mdx P2 dan U3)
const TAHUN_CONTOH = 2012;

// ---------------------------------------------------------------------------------------------
//  Alat bantu
// ---------------------------------------------------------------------------------------------

/**
 * Menyusun klausa WHERE dari filter dashboard.
 * $rentang = [tanggal_awal, tanggal_akhir] dipakai untuk membandingkan periode yang sama.
 * Nama parameter sengaja unik (:tahun, :wilayah, :awal, :akhir): satu nama tidak dipakai dua kali,
 * karena PDO MySQL dengan emulate prepares mati menolak nama yang berulang.
 */
function saring(?int $tahun, ?string $wilayah, ?array $rentang = null): array {
    $where = ['1 = 1'];
    $param = [];
    if ($tahun !== null)   { $where[] = 't.tahun = :tahun';          $param[':tahun']   = $tahun; }
    if ($wilayah !== null) { $where[] = 'w.nama_wilayah = :wilayah'; $param[':wilayah'] = $wilayah; }
    if ($rentang !== null) { $where[] = 't.tanggal BETWEEN :awal AND :akhir'; $param[':awal'] = $rentang[0]; $param[':akhir'] = $rentang[1]; }
    return ['WHERE ' . implode(' AND ', $where), $param];
}

function ambil(PDO $db, string $sql, array $param = []): array {
    $st = $db->prepare($sql);
    $st->execute($param);
    return $st->fetchAll();
}

/**
 * DECIMAL dan COUNT dari MySQL datang sebagai teks. Ubah ke angka supaya Chart.js dan JSON benar.
 * $desimal = kolom uang atau rata-rata (float). $bulat = kolom hitungan (int).
 */
function angka(array $rows, array $desimal, array $bulat = []): array {
    foreach ($rows as &$r) {
        foreach ($desimal as $k) { $r[$k] = ($r[$k] ?? null) === null ? null : (float) $r[$k]; }
        foreach ($bulat as $k)   { $r[$k] = ($r[$k] ?? null) === null ? null : (int) $r[$k]; }
    }
    unset($r);
    return $rows;
}

// Pembagian aman: pembagi 0 atau kosong menghasilkan null (di layar tampil "–"), bukan error.
function bagi($a, $b) {
    return ($b === null || $a === null || (float) $b == 0.0) ? null : (float) $a / (float) $b;
}

// ---------------------------------------------------------------------------------------------
//  KPI
// ---------------------------------------------------------------------------------------------

function kpi(PDO $db, ?int $tahun, ?string $wilayah, ?array $rentang = null): array {
    [$w, $p] = saring($tahun, $wilayah, $rentang);
    $r = angka(ambil($db, "SELECT SUM(f.nilai_penjualan) AS nilai_penjualan, SUM(f.nilai_diskon) AS nilai_diskon,
                                  SUM(f.total_biaya_produk) AS total_biaya,
                                  COUNT(DISTINCT f.nomor_pesanan) AS jumlah_pesanan, SUM(f.jumlah_unit) AS jumlah_unit,
                                  COUNT(*) AS baris
                           " . DARI . " $w", $p),
               ['nilai_penjualan', 'nilai_diskon', 'total_biaya'], ['jumlah_pesanan', 'jumlah_unit', 'baris'])[0];
    $r['margin_kotor']    = $r['nilai_penjualan'] === null ? null : round($r['nilai_penjualan'] - $r['total_biaya'], 4);
    $r['persen_margin']   = bagi($r['margin_kotor'], $r['nilai_penjualan']);
    $r['diskon_persen']   = bagi($r['nilai_diskon'], $r['nilai_penjualan'] + $r['nilai_diskon']);
    $r['nilai_per_pesanan'] = bagi($r['nilai_penjualan'], $r['jumlah_pesanan']);
    return $r;
}

/**
 * Periode yang sama-sama ada datanya di tahun ini dan tahun lalu.
 * Data pesanan: 2011-05-31 sampai 2014-05-01. Contoh: 2012 dibanding 2011 hanya 31 Mei sampai 31 Desember,
 * dan 2014 dibanding 2013 hanya 1 Januari sampai 1 Mei. Dengan begitu perbandingan tidak menyesatkan.
 */
function periodeSama(PDO $db, int $tahun): ?array {
    $rentang = function (int $th) use ($db) {
        $r = ambil($db, "SELECT MIN(t.tanggal) AS a, MAX(t.tanggal) AS b " . DARI . " WHERE t.tahun = :th", [':th' => $th])[0];
        return $r['a'] ? [$r['a'], $r['b']] : null;
    };
    $ini = $rentang($tahun);
    $lalu = $rentang($tahun - 1);
    if (!$ini || !$lalu) return null;
    $geser = fn(string $d, string $n) => (new DateTime($d))->modify("$n year")->format('Y-m-d');
    $awal  = max($ini[0], $geser($lalu[0], '+1'));
    $akhir = min($ini[1], $geser($lalu[1], '+1'));
    if ($awal > $akhir) return null;
    return ['awal' => $awal, 'akhir' => $akhir, 'awal_lalu' => $geser($awal, '-1'), 'akhir_lalu' => $geser($akhir, '-1')];
}

// ---------------------------------------------------------------------------------------------
//  Panel Dashboard (satu fungsi satu panel, nomor P mengacu ke docs/pertanyaan-bisnis.md)
// ---------------------------------------------------------------------------------------------

// P5 bagian 1. Margin kotor per tahun. Tidak difilter tahun supaya semua tahun tetap terlihat dan bisa diklik.
function margin_tahun(PDO $db, ?string $wilayah): array {
    [$w, $p] = saring(null, $wilayah);
    $rows = angka(ambil($db, "SELECT t.tahun, SUM(f.nilai_penjualan) AS nilai, SUM(f.total_biaya_produk) AS biaya,
                                     SUM(" . MARGIN . ") AS margin, COUNT(DISTINCT f.nomor_pesanan) AS pesanan,
                                     MIN(t.tanggal) AS awal, MAX(t.tanggal) AS akhir
                              " . DARI . " $w GROUP BY t.tahun ORDER BY t.tahun", $p),
                  ['nilai', 'biaya', 'margin'], ['tahun', 'pesanan']);
    foreach ($rows as &$r) { $r['persen_margin'] = bagi($r['margin'], $r['nilai']); }
    unset($r);
    return $rows;
}

// P1. Nilai penjualan per kuartal per kategori.
function tren_kuartal(PDO $db, ?int $tahun, ?string $wilayah): array {
    [$w, $p] = saring($tahun, $wilayah);
    return angka(ambil($db, "SELECT t.tahun, t.kuartal, p.kategori, SUM(f.nilai_penjualan) AS nilai " . DARI . " $w
                             GROUP BY t.tahun, t.kuartal, p.kategori ORDER BY t.tahun, t.kuartal, p.kategori", $p),
                 ['nilai'], ['tahun', 'kuartal']);
}

// P5 bagian 2. Sepuluh produk dengan margin kotor paling negatif (dijual di bawah biaya standar).
// Dikelompokkan per produk_id: semua versi biaya satu produk (SCD tipe 2) dijumlahkan, sama dengan level Produk di cube.
function produk_bawah_biaya(PDO $db, ?int $tahun, ?string $wilayah): array {
    [$w, $p] = saring($tahun, $wilayah);
    return angka(ambil($db, "SELECT p.produk_id, p.nama_produk, p.kategori, SUM(f.nilai_penjualan) AS nilai,
                                    SUM(" . MARGIN . ") AS margin, COUNT(*) AS baris
                             " . DARI . " $w
                             GROUP BY p.produk_id, p.nama_produk, p.kategori
                             HAVING SUM(" . MARGIN . ") < 0
                             ORDER BY margin ASC LIMIT 10", $p),
                 ['nilai', 'margin'], ['produk_id', 'baris']);
}

/**
 * P2. Sepuluh sales person terbesar.
 * mode 'versi' (bawaan): satu baris per wilayah tugas + orang. Sama dengan level Sales Person di cube, yang ada di
 *   bawah Wilayah Tugas. Orang yang pindah wilayah dalam satu tahun muncul dua kali (lihat laporan pekan 14, kendala P2 2012).
 * mode 'orang': satu baris per orang (sales_person_id). Ini acuan kebenaran bisnis.
 */
function sales_person(PDO $db, ?int $tahun, ?string $wilayah, string $mode): array {
    [$w, $p] = saring($tahun, $wilayah);
    $dari = DARI . " JOIN dim_sales_person sp ON sp.sales_person_key = f.sales_person_key";
    if ($mode === 'orang') {
        $sql = "SELECT sp.sales_person_id, sp.nama_sales_person AS nama, '' AS wilayah_tugas,
                       SUM(f.nilai_penjualan) AS nilai, SUM(" . MARGIN . ") AS margin, COUNT(DISTINCT f.nomor_pesanan) AS pesanan
                $dari $w GROUP BY sp.sales_person_id, sp.nama_sales_person ORDER BY nilai DESC, sp.sales_person_id LIMIT 10";
    } else {
        $sql = "SELECT sp.sales_person_id, sp.nama_sales_person AS nama, sp.wilayah_tugas,
                       SUM(f.nilai_penjualan) AS nilai, SUM(" . MARGIN . ") AS margin, COUNT(DISTINCT f.nomor_pesanan) AS pesanan
                $dari $w GROUP BY sp.wilayah_tugas, sp.sales_person_id, sp.nama_sales_person ORDER BY nilai DESC, sp.sales_person_id LIMIT 10";
    }
    return angka(ambil($db, $sql, $p), ['nilai', 'margin'], ['sales_person_id', 'pesanan']);
}

// P3. Penjualan per wilayah. Tidak difilter wilayah supaya semua wilayah tetap terlihat dan bisa diklik.
function wilayah_nilai(PDO $db, ?int $tahun): array {
    [$w, $p] = saring($tahun, null);
    $rows = angka(ambil($db, "SELECT w.grup_wilayah, w.nama_wilayah, SUM(f.nilai_penjualan) AS nilai, SUM(f.jumlah_unit) AS unit,
                                     SUM(" . MARGIN . ") AS margin
                              " . DARI . " $w AND w.wilayah_key <> -1
                              GROUP BY w.grup_wilayah, w.nama_wilayah ORDER BY nilai DESC", $p),
                  ['nilai', 'margin'], ['unit']);
    foreach ($rows as &$r) { $r['persen_margin'] = bagi($r['margin'], $r['nilai']); }
    unset($r);
    return $rows;
}

// P3 (tren per tahun). Nilai penjualan per wilayah per tahun pesan, untuk garis tren kecil di samping tiap batang.
// Tidak difilter tahun atau wilayah supaya garisnya selalu utuh. Jumlah semua tahun = nilai P3 tanpa filter.
function wilayah_tren(PDO $db): array {
    [$w, $p] = saring(null, null);
    return angka(ambil($db, "SELECT w.nama_wilayah, t.tahun, SUM(f.nilai_penjualan) AS nilai
                             " . DARI . " $w AND w.wilayah_key <> -1
                             GROUP BY w.nama_wilayah, t.tahun ORDER BY w.nama_wilayah, t.tahun", $p),
                 ['nilai'], ['tahun']);
}

// P4. Nilai diskon per jenis promosi per kategori produk.
function promosi_diskon(PDO $db, ?int $tahun, ?string $wilayah): array {
    [$w, $p] = saring($tahun, $wilayah);
    return angka(ambil($db, "SELECT pr.jenis_promosi, p.kategori, SUM(f.nilai_diskon) AS diskon, SUM(f.jumlah_unit) AS unit
                             " . DARI . " JOIN dim_promosi pr ON pr.promosi_key = f.promosi_key $w
                             GROUP BY pr.jenis_promosi, p.kategori ORDER BY pr.jenis_promosi, p.kategori", $p),
                 ['diskon'], ['unit']);
}

// ---------------------------------------------------------------------------------------------
//  Penjelajah pesanan (degenerate dimension nomor_pesanan)
// ---------------------------------------------------------------------------------------------

function pesanan(PDO $db, ?int $tahun, ?string $wilayah, ?string $kategori, string $cari, bool $rugi, int $hal): array {
    [$w, $p] = saring($tahun, $wilayah);
    if ($kategori !== null) { $w .= ' AND p.kategori = :kategori'; $p[':kategori'] = $kategori; }
    if ($cari !== '') {
        $w .= ' AND (f.nomor_pesanan LIKE :c1 OR r.nama_reseller LIKE :c2 OR sp.nama_sales_person LIKE :c3)';
        $p[':c1'] = $p[':c2'] = $p[':c3'] = '%' . $cari . '%';
    }
    $dari = DARI . " JOIN dim_reseller r ON r.reseller_key = f.reseller_key
                     JOIN dim_sales_person sp ON sp.sales_person_key = f.sales_person_key";
    $having = $rugi ? ' HAVING SUM(' . MARGIN . ') < 0' : '';
    $per = 20;
    $hal = max(1, $hal);
    $off = ($hal - 1) * $per;   // sudah pasti integer, aman ditulis langsung di LIMIT/OFFSET

    $total = (int) ambil($db, "SELECT COUNT(*) AS n FROM (SELECT f.nomor_pesanan $dari $w GROUP BY f.nomor_pesanan $having) x", $p)[0]['n'];
    $rows = angka(ambil($db, "SELECT f.nomor_pesanan, MIN(t.tanggal) AS tanggal_pesan, MAX(r.nama_reseller) AS reseller,
                                     MAX(w.nama_wilayah) AS wilayah, MAX(sp.nama_sales_person) AS sales_person,
                                     COUNT(*) AS baris, SUM(f.jumlah_unit) AS unit,
                                     SUM(f.nilai_penjualan) AS nilai, SUM(" . MARGIN . ") AS margin
                              $dari $w GROUP BY f.nomor_pesanan $having
                              ORDER BY tanggal_pesan DESC, f.nomor_pesanan DESC LIMIT $per OFFSET $off", $p),
                  ['nilai', 'margin'], ['baris', 'unit']);
    return ['total' => $total, 'hal' => $hal, 'per_hal' => $per, 'rows' => $rows];
}

// Baris-baris satu pesanan, untuk diklik dari penjelajah.
function pesanan_detail(PDO $db, string $nomor): array {
    return angka(ambil($db, "SELECT f.nomor_baris_pesanan, p.nama_produk, p.kategori, pr.jenis_promosi, f.jumlah_unit,
                                    f.harga_satuan, f.nilai_penjualan AS nilai, f.nilai_diskon AS diskon,
                                    f.total_biaya_produk AS biaya, (" . MARGIN . ") AS margin
                             " . DARI . " JOIN dim_promosi pr ON pr.promosi_key = f.promosi_key
                             WHERE f.nomor_pesanan = :nomor ORDER BY f.nomor_baris_pesanan LIMIT 200", [':nomor' => $nomor]),
                 ['harga_satuan', 'nilai', 'diskon', 'biaya', 'margin'], ['nomor_baris_pesanan', 'jumlah_unit']);
}

// ---------------------------------------------------------------------------------------------
//  Laman Analysis. Bagiannya mengikuti dimensi di olap/schema.xml:
//  Tanggal, Produk, Sales Person, Wilayah, Promosi, Reseller, Mata Uang, Metode Kirim.
// ---------------------------------------------------------------------------------------------

function analisis(PDO $db): array {
    $q = fn(string $sql, array $des = [], array $bul = []) => angka(ambil($db, $sql), $des, $bul);
    $out = [];

    // ===== Ringkasan (cube: semua measure, tanpa dimensi) =====
    $r = kpi($db, null, null);
    $x = ambil($db, "SELECT MIN(t.tanggal) AS awal, MAX(t.tanggal) AS akhir, COUNT(DISTINCT p.produk_id) AS produk_terjual,
                            COUNT(DISTINCT f.reseller_key) AS reseller_aktif,
                            SUM(CASE WHEN f.nilai_penjualan < f.total_biaya_produk THEN 1 ELSE 0 END) AS baris_bawah_biaya
                     " . DARI)[0];
    $r['awal'] = $x['awal'];
    $r['akhir'] = $x['akhir'];
    $r['produk_terjual'] = (int) $x['produk_terjual'];
    $r['reseller_aktif'] = (int) $x['reseller_aktif'];
    $r['baris_bawah_biaya'] = (int) $x['baris_bawah_biaya'];
    $r['porsi_bawah_biaya'] = bagi($r['baris_bawah_biaya'], $r['baris']);
    $out['ringkasan'] = $r;
    $total = $r['nilai_penjualan'];
    $tahunAwal = (int) substr($r['awal'], 0, 4);
    $tahunAkhir = (int) substr($r['akhir'], 0, 4);

    // ===== Waktu =====
    // Per tahun. "penuh" = tahun yang seluruhnya berada di antara tahun pertama dan terakhir data.
    $out['per_tahun'] = margin_tahun($db, null);
    foreach ($out['per_tahun'] as &$t) { $t['penuh'] = $t['tahun'] > $tahunAwal && $t['tahun'] < $tahunAkhir; }
    unset($t);
    $tahunPenuh = array_values(array_map(fn($t) => $t['tahun'], array_filter($out['per_tahun'], fn($t) => $t['penuh'])));
    sort($tahunPenuh);
    $out['tahun_penuh'] = $tahunPenuh;

    // Pertumbuhan dengan periode yang sama
    $out['pertumbuhan'] = [];
    foreach ($out['per_tahun'] as $t) {
        $ps = periodeSama($db, $t['tahun']);
        if (!$ps) continue;
        $a = kpi($db, null, null, [$ps['awal'], $ps['akhir']]);
        $b = kpi($db, null, null, [$ps['awal_lalu'], $ps['akhir_lalu']]);
        $out['pertumbuhan'][] = $ps + ['tahun' => $t['tahun'],
            'nilai' => $a['nilai_penjualan'], 'nilai_lalu' => $b['nilai_penjualan'],
            'naik' => $b['nilai_penjualan'] ? ($a['nilai_penjualan'] - $b['nilai_penjualan']) / $b['nilai_penjualan'] : null,
            'margin' => $a['margin_kotor'], 'margin_lalu' => $b['margin_kotor'],
            'persen_margin' => $a['persen_margin'], 'persen_margin_lalu' => $b['persen_margin']];
    }

    // Per kuartal per kategori. Kuartal "penuh" jika seluruh tanggalnya berada di dalam rentang data.
    $kuartal = $q("SELECT t.tahun, t.kuartal, p.kategori, SUM(f.nilai_penjualan) AS nilai, SUM(" . MARGIN . ") AS margin
                   " . DARI . " GROUP BY t.tahun, t.kuartal, p.kategori ORDER BY t.tahun, t.kuartal, p.kategori",
                  ['nilai', 'margin'], ['tahun', 'kuartal']);
    foreach ($kuartal as &$k) {
        $mulai = sprintf('%04d-%02d-01', $k['tahun'], ($k['kuartal'] - 1) * 3 + 1);
        $akhirQ = date('Y-m-t', strtotime(sprintf('%04d-%02d-01', $k['tahun'], $k['kuartal'] * 3)));
        $k['penuh'] = $mulai >= $r['awal'] && $akhirQ <= $r['akhir'];
    }
    unset($k);
    $out['kuartal'] = $kuartal;

    // ===== Produk =====
    $kat = $q("SELECT p.kategori, SUM(f.nilai_penjualan) AS nilai, SUM(f.total_biaya_produk) AS biaya, SUM(" . MARGIN . ") AS margin,
                      SUM(f.nilai_diskon) AS diskon, SUM(f.jumlah_unit) AS unit, COUNT(*) AS baris,
                      SUM(CASE WHEN f.nilai_penjualan < f.total_biaya_produk THEN 1 ELSE 0 END) AS baris_bawah
               " . DARI . " GROUP BY p.kategori ORDER BY nilai DESC", ['nilai', 'biaya', 'margin', 'diskon'], ['unit', 'baris', 'baris_bawah']);
    $katTahun = $q("SELECT p.kategori, t.tahun, SUM(f.nilai_penjualan) AS nilai " . DARI . " GROUP BY p.kategori, t.tahun", ['nilai'], ['tahun']);
    $thB = count($tahunPenuh) >= 1 ? $tahunPenuh[count($tahunPenuh) - 1] : null;   // tahun penuh terakhir (2013)
    $thA = count($tahunPenuh) >= 2 ? $tahunPenuh[count($tahunPenuh) - 2] : null;   // tahun penuh sebelumnya (2012)
    $out['tahun_banding'] = ['a' => $thA, 'b' => $thB];
    foreach ($kat as &$k) {
        $k['porsi'] = bagi($k['nilai'], $total);
        $k['persen_margin'] = bagi($k['margin'], $k['nilai']);
        $k['porsi_bawah'] = bagi($k['baris_bawah'], $k['baris']);
        $va = $vb = null;
        foreach ($katTahun as $kt) {
            if ($kt['kategori'] !== $k['kategori']) continue;
            if ($kt['tahun'] === $thA) $va = $kt['nilai'];
            if ($kt['tahun'] === $thB) $vb = $kt['nilai'];
        }
        $k['nilai_a'] = $va; $k['nilai_b'] = $vb;
        $k['naik_tahunan'] = ($va && $vb !== null) ? $vb / $va - 1 : null;
        // Pertumbuhan kuartal ke kuartal: rata-rata perubahan antar kuartal PENUH yang berurutan
        $seri = array_values(array_filter($kuartal, fn($z) => $z['kategori'] === $k['kategori'] && $z['penuh']));
        $naik = [];
        for ($i = 1; $i < count($seri); $i++) { if ($seri[$i - 1]['nilai'] > 0) $naik[] = $seri[$i]['nilai'] / $seri[$i - 1]['nilai'] - 1; }
        $k['rata_qoq'] = $naik ? array_sum($naik) / count($naik) : null;
        $k['kuartal_penuh'] = count($seri);
    }
    unset($k);
    $out['kategori'] = $kat;

    $out['subkategori'] = $q("SELECT p.kategori, p.subkategori, SUM(f.nilai_penjualan) AS nilai, SUM(" . MARGIN . ") AS margin, COUNT(*) AS baris
                              " . DARI . " GROUP BY p.kategori, p.subkategori ORDER BY margin ASC", ['nilai', 'margin'], ['baris']);
    foreach ($out['subkategori'] as &$k) { $k['persen_margin'] = bagi($k['margin'], $k['nilai']); }
    unset($k);

    $out['produk_bawah_biaya'] = produk_bawah_biaya($db, null, null);
    $out['produk_dim'] = $q("SELECT COUNT(DISTINCT produk_id) AS produk, COUNT(*) AS versi FROM dim_produk WHERE produk_key <> -1", [], ['produk', 'versi'])[0];

    // ===== Sales Person =====
    $perOrang = $q("SELECT t.tahun, sp.sales_person_id, MAX(sp.nama_sales_person) AS nama, SUM(f.nilai_penjualan) AS nilai,
                           SUM(" . MARGIN . ") AS margin, COUNT(DISTINCT f.nomor_pesanan) AS pesanan
                    " . DARI . " JOIN dim_sales_person sp ON sp.sales_person_key = f.sales_person_key
                    GROUP BY t.tahun, sp.sales_person_id ORDER BY t.tahun, nilai DESC, sp.sales_person_id",
                   ['nilai', 'margin'], ['tahun', 'sales_person_id', 'pesanan']);
    $out['sales_tahun'] = [];
    foreach ($perOrang as $s) { if (!isset($out['sales_tahun'][$s['tahun']])) $out['sales_tahun'][$s['tahun']] = $s; }
    $out['sales_tahun'] = array_values($out['sales_tahun']);
    $out['sales_contoh_tahun'] = TAHUN_CONTOH;
    $out['sales_versi'] = sales_person($db, TAHUN_CONTOH, null, 'versi');
    $out['sales_orang'] = sales_person($db, TAHUN_CONTOH, null, 'orang');
    $out['sales_pindah'] = $q("SELECT t.tahun, sp.sales_person_id, MAX(sp.nama_sales_person) AS nama, COUNT(DISTINCT sp.wilayah_tugas) AS jumlah_wilayah
                               " . DARI . " JOIN dim_sales_person sp ON sp.sales_person_key = f.sales_person_key
                               GROUP BY t.tahun, sp.sales_person_id HAVING COUNT(DISTINCT sp.wilayah_tugas) > 1
                               ORDER BY t.tahun, nama", [], ['tahun', 'sales_person_id', 'jumlah_wilayah']);
    $out['sales_dim'] = $q("SELECT COUNT(DISTINCT sales_person_id) AS orang, COUNT(*) AS versi FROM dim_sales_person WHERE sales_person_key <> -1", [], ['orang', 'versi'])[0];

    // ===== Wilayah =====
    $out['wilayah'] = wilayah_nilai($db, null);
    foreach ($out['wilayah'] as &$k) { $k['porsi'] = bagi($k['nilai'], $total); }
    unset($k);
    $out['grup_wilayah'] = $q("SELECT w.grup_wilayah, SUM(f.nilai_penjualan) AS nilai, SUM(" . MARGIN . ") AS margin " . DARI . "
                               WHERE w.wilayah_key <> -1 GROUP BY w.grup_wilayah ORDER BY nilai DESC", ['nilai', 'margin']);
    foreach ($out['grup_wilayah'] as &$k) { $k['porsi'] = bagi($k['nilai'], $total); }
    unset($k);
    $out['wilayah_tahun'] = $q("SELECT w.nama_wilayah, t.tahun, SUM(f.nilai_penjualan) AS nilai " . DARI . "
                                WHERE w.wilayah_key <> -1 GROUP BY w.nama_wilayah, t.tahun ORDER BY w.nama_wilayah, t.tahun", ['nilai'], ['tahun']);
    foreach ($out['wilayah'] as &$k) {
        $va = $vb = null;
        foreach ($out['wilayah_tahun'] as $wt) {
            if ($wt['nama_wilayah'] !== $k['nama_wilayah']) continue;
            if ($wt['tahun'] === $thA) $va = $wt['nilai'];
            if ($wt['tahun'] === $thB) $vb = $wt['nilai'];
        }
        $k['naik_tahunan'] = ($va && $vb !== null) ? $vb / $va - 1 : null;
    }
    unset($k);

    // ===== Promosi =====
    $out['promosi'] = $q("SELECT pr.jenis_promosi, SUM(f.nilai_diskon) AS diskon, SUM(f.jumlah_unit) AS unit, SUM(f.nilai_penjualan) AS nilai,
                                 SUM(" . MARGIN . ") AS margin
                          " . DARI . " JOIN dim_promosi pr ON pr.promosi_key = f.promosi_key
                          GROUP BY pr.jenis_promosi ORDER BY diskon DESC", ['diskon', 'nilai', 'margin'], ['unit']);
    foreach ($out['promosi'] as &$k) {
        $k['porsi_diskon'] = bagi($k['diskon'], $r['nilai_diskon']);
        $k['persen_margin'] = bagi($k['margin'], $k['nilai']);
        $k['diskon_persen'] = bagi($k['diskon'], $k['nilai'] + $k['diskon']);
    }
    unset($k);
    $out['promosi_kategori'] = promosi_diskon($db, null, null);

    // ===== Reseller =====
    $out['reseller_tipe'] = $q("SELECT r.tipe_bisnis, COUNT(DISTINCT f.reseller_key) AS reseller, SUM(f.nilai_penjualan) AS nilai,
                                       SUM(" . MARGIN . ") AS margin, COUNT(DISTINCT f.nomor_pesanan) AS pesanan
                                " . DARI . " JOIN dim_reseller r ON r.reseller_key = f.reseller_key
                                GROUP BY r.tipe_bisnis ORDER BY nilai DESC", ['nilai', 'margin'], ['reseller', 'pesanan']);
    foreach ($out['reseller_tipe'] as &$k) { $k['porsi'] = bagi($k['nilai'], $total); $k['persen_margin'] = bagi($k['margin'], $k['nilai']); }
    unset($k);
    $out['reseller_negara'] = $q("SELECT r.negara, COUNT(DISTINCT f.reseller_key) AS reseller, SUM(f.nilai_penjualan) AS nilai, SUM(" . MARGIN . ") AS margin
                                  " . DARI . " JOIN dim_reseller r ON r.reseller_key = f.reseller_key
                                  GROUP BY r.negara ORDER BY nilai DESC", ['nilai', 'margin'], ['reseller']);
    foreach ($out['reseller_negara'] as &$k) { $k['porsi'] = bagi($k['nilai'], $total); }
    unset($k);
    $out['reseller_top'] = $q("SELECT r.reseller_id, r.nama_reseller, r.kota, r.negara, SUM(f.nilai_penjualan) AS nilai, SUM(" . MARGIN . ") AS margin
                               " . DARI . " JOIN dim_reseller r ON r.reseller_key = f.reseller_key
                               GROUP BY r.reseller_id, r.nama_reseller, r.kota, r.negara ORDER BY nilai DESC, r.reseller_id LIMIT 10",
                              ['nilai', 'margin'], ['reseller_id']);
    $out['konsentrasi'] = ['top10' => bagi(array_sum(array_column($out['reseller_top'], 'nilai')), $total)];

    // ===== Catatan data (mata uang, metode kirim, tanggal, SCD) =====
    $mu = $q("SELECT COUNT(DISTINCT f.mata_uang_key) AS dipakai, (SELECT COUNT(*) FROM dim_mata_uang WHERE mata_uang_key <> -1) AS total
              FROM fact_penjualan_reseller f", [], ['dipakai', 'total'])[0];
    $mk = $q("SELECT COUNT(DISTINCT f.metode_key) AS dipakai, (SELECT COUNT(*) FROM dim_metode_kirim WHERE metode_key <> -1) AS total
              FROM fact_penjualan_reseller f", [], ['dipakai', 'total'])[0];
    $usd = $q("SELECT SUM(CASE WHEN m.kode_mata_uang = 'USD' THEN f.nilai_penjualan ELSE 0 END) AS usd, SUM(f.nilai_penjualan) AS semua
              FROM fact_penjualan_reseller f JOIN dim_mata_uang m ON m.mata_uang_key = f.mata_uang_key", ['usd', 'semua'])[0];
    $akhir = end($out['per_tahun']);
    $out['kualitas'] = [
        'mata_uang_dipakai' => $mu['dipakai'], 'mata_uang_total' => $mu['total'], 'porsi_usd' => bagi($usd['usd'], $usd['semua']),
        'metode_dipakai' => $mk['dipakai'], 'metode_total' => $mk['total'],
        'tahun_akhir' => ['tahun' => $akhir['tahun'], 'akhir' => $akhir['akhir']],
    ];
    return $out;
}
