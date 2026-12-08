<?php
/*
 * fungsi_eksplorasi.php  |  Query laman Eksplorasi (E1 sampai E4). Kelompok 7 | Penjualan Reseller | Pertemuan 14
 *
 * Dimuat oleh api.php sesudah fungsi.php, jadi DARI, MARGIN, ambil(), angka(), bagi(), dan periodeSama() bisa dipakai.
 * Semua query hanya membaca. Nilai filter selalu lewat parameter.
 *
 *   E1  eks_pareto()     nilai penjualan per reseller, diurutkan, dengan porsi kumulatif
 *   E2  eks_perubahan()  perubahan nilai penjualan dan margin kotor per kategori dibanding periode yang sama tahun lalu
 *   E3  eks_sebaran()    sebaran persen margin per pesanan, per tipe bisnis reseller (plus pemeriksaan lama kirim)
 *   E4  eks_arus()       nilai penjualan per jalur kategori -> negara wilayah -> tipe bisnis reseller (untuk Sankey)
 */

// DARI ditambah dimensi reseller. Alias: f fakta, t tanggal pesan, p produk, w wilayah, r reseller.
const DARI_R = DARI . "
JOIN dim_reseller r ON r.reseller_key = f.reseller_key";

/**
 * Filter laman Eksplorasi: tahun pesan dan kategori produk. Nama parameter unik (lihat saring() di fungsi.php).
 */
function saring_eks(?int $tahun, ?string $kategori): array {
    $where = ['1 = 1'];
    $param = [];
    if ($tahun !== null)    { $where[] = 't.tahun = :tahun';       $param[':tahun']    = $tahun; }
    if ($kategori !== null) { $where[] = 'p.kategori = :kategori'; $param[':kategori'] = $kategori; }
    return ['WHERE ' . implode(' AND ', $where), $param];
}

// Persentil dengan interpolasi linear (sama dengan PERCENTILE.INC di Excel). $urut harus sudah diurutkan naik.
function persentil(array $urut, float $q): ?float {
    $n = count($urut);
    if ($n === 0) return null;
    $pos = ($n - 1) * $q;
    $i = (int) floor($pos);
    $sisa = $pos - $i;
    return $i + 1 < $n ? $urut[$i] + $sisa * ($urut[$i + 1] - $urut[$i]) : $urut[$i];
}

// ---------------------------------------------------------------------------------------------
//  E1. Konsentrasi reseller (Pareto)
// ---------------------------------------------------------------------------------------------

function eks_pareto(PDO $db, ?int $tahun, ?string $kategori): array {
    [$w, $p] = saring_eks($tahun, $kategori);
    $rows = angka(ambil($db, "SELECT r.reseller_id AS id, r.nama_reseller AS nama, r.tipe_bisnis AS tipe, r.negara,
                                     SUM(f.nilai_penjualan) AS nilai, SUM(" . MARGIN . ") AS margin
                              " . DARI_R . " $w
                              GROUP BY r.reseller_id, r.nama_reseller, r.tipe_bisnis, r.negara
                              ORDER BY nilai DESC, r.reseller_id", $p),
                  ['nilai', 'margin'], ['id']);
    $n = count($rows);
    $total = array_sum(array_column($rows, 'nilai'));
    $n20 = (int) ceil($n * 0.2);                  // 20% reseller teratas, dibulatkan ke atas
    $kum = 0.0; $nilai20 = 0.0; $n50 = null; $n80 = null; $rugiN = 0; $rugiNilai = 0.0;
    foreach ($rows as $i => &$r) {
        $kum += $r['nilai'];
        if ($i < $n20) $nilai20 += $r['nilai'];
        $r['kum'] = $total > 0 ? round($kum / $total, 6) : null;
        if ($n50 === null && $r['kum'] !== null && $r['kum'] >= 0.5) $n50 = $i + 1;
        if ($n80 === null && $r['kum'] !== null && $r['kum'] >= 0.8) $n80 = $i + 1;
        if ($r['margin'] < 0) { $rugiN++; $rugiNilai += $r['nilai']; }
        $r['nilai'] = round($r['nilai'], 4);
        $r['margin'] = round($r['margin'], 4);
    }
    unset($r);
    return [
        'ringkasan' => [
            'reseller' => $n, 'total' => round($total, 4),
            'n20' => $n20, 'porsi20' => bagi($nilai20, $total),
            'n50' => $n50, 'n80' => $n80,
            'rugi_n' => $rugiN, 'rugi_porsi' => bagi($rugiNilai, $total),
            'teratas' => $n ? ['nama' => $rows[0]['nama'], 'tipe' => $rows[0]['tipe'], 'porsi' => bagi($rows[0]['nilai'], $total)] : null,
        ],
        'reseller' => $rows,
    ];
}

// ---------------------------------------------------------------------------------------------
//  E2. Sumber perubahan (waterfall)
// ---------------------------------------------------------------------------------------------

// Tahun penuh terakhir: tahun pertama dan terakhir di data dianggap sebagian, sama dengan laman Analysis.
function tahun_penuh_terakhir(PDO $db): ?int {
    $th = array_map('intval', array_column(ambil($db, "SELECT DISTINCT t.tahun " . DARI . " ORDER BY t.tahun"), 'tahun'));
    if (!$th) return null;
    $tengah = array_slice($th, 1, -1);
    return $tengah ? end($tengah) : end($th);
}

/**
 * Perubahan per kategori dan subkategori: periode tahun $tahun dibanding periode yang sama tahun sebelumnya
 * (periodeSama() di fungsi.php). Tanpa tahun dipilih, dipakai tahun penuh terakhir.
 * Filter kategori sengaja tidak dipakai: grafik ini memang memecah per kategori.
 */
function eks_perubahan(PDO $db, ?int $tahun): array {
    $pakai = $tahun ?? tahun_penuh_terakhir($db);
    $out = ['tahun' => $pakai, 'dipilih' => $tahun !== null];
    $ps = $pakai === null ? null : periodeSama($db, $pakai);
    if (!$ps) { $out['ada'] = false; return $out; }
    $out['ada'] = true;
    $out['periode'] = $ps;
    $rows = angka(ambil($db, "SELECT p.kategori, p.subkategori,
                                     CASE WHEN t.tanggal BETWEEN :a1 AND :b1 THEN 'ini' ELSE 'lalu' END AS periode,
                                     SUM(f.nilai_penjualan) AS nilai, SUM(" . MARGIN . ") AS margin
                              " . DARI . "
                              WHERE t.tanggal BETWEEN :a2 AND :b2 OR t.tanggal BETWEEN :a3 AND :b3
                              GROUP BY p.kategori, p.subkategori, periode",
                             [':a1' => $ps['awal'], ':b1' => $ps['akhir'],
                              ':a2' => $ps['awal'], ':b2' => $ps['akhir'],
                              ':a3' => $ps['awal_lalu'], ':b3' => $ps['akhir_lalu']]),
                  ['nilai', 'margin']);
    $kat = []; $sub = [];
    $kosong = ['nilai_ini' => 0.0, 'nilai_lalu' => 0.0, 'margin_ini' => 0.0, 'margin_lalu' => 0.0];
    foreach ($rows as $r) {
        $k = $r['kategori']; $s = $k . '|' . $r['subkategori'];
        $kat[$k] = $kat[$k] ?? ['kategori' => $k] + $kosong;
        $sub[$s] = $sub[$s] ?? ['kategori' => $k, 'subkategori' => $r['subkategori']] + $kosong;
        foreach (['nilai', 'margin'] as $m) {
            $kat[$k][$m . '_' . $r['periode']] += $r[$m];
            $sub[$s][$m . '_' . $r['periode']] += $r[$m];
        }
    }
    $bulat = function (array $x) {
        foreach (['nilai_ini', 'nilai_lalu', 'margin_ini', 'margin_lalu'] as $c) $x[$c] = round($x[$c], 4);
        return $x;
    };
    ksort($kat);
    $out['kategori'] = array_values(array_map($bulat, $kat));
    $out['subkategori'] = array_values(array_map($bulat, $sub));
    $out['total'] = [];
    foreach (['nilai_ini', 'nilai_lalu', 'margin_ini', 'margin_lalu'] as $c) {
        $out['total'][$c] = round(array_sum(array_column($kat, $c)), 4);
    }
    return $out;
}

// ---------------------------------------------------------------------------------------------
//  E3. Sebaran margin per pesanan
// ---------------------------------------------------------------------------------------------

// Pita persen margin pesanan: [batas bawah, batas atas) dan labelnya. Urutan dari rugi besar ke untung besar.
function pita_margin(): array {
    return [
        [-INF,  -0.05, 'Rugi lebih dari 5%'],
        [-0.05,  0.0,  'Rugi 0–5%'],
        [ 0.0,   0.05, 'Untung 0–5%'],
        [ 0.05,  0.15, 'Untung 5–15%'],
        [ 0.15,  INF,  'Untung 15% atau lebih'],
    ];
}

/**
 * Satu baris per pesanan: persen margin = (nilai - biaya) / nilai. Dikelompokkan per tipe bisnis reseller.
 * Dengan filter kategori, margin pesanan dihitung hanya dari baris kategori itu.
 */
function eks_sebaran(PDO $db, ?int $tahun, ?string $kategori): array {
    [$w, $p] = saring_eks($tahun, $kategori);
    $rows = ambil($db, "SELECT f.nomor_pesanan, r.tipe_bisnis AS tipe,
                               SUM(f.nilai_penjualan) AS nilai, SUM(f.total_biaya_produk) AS biaya
                        " . DARI_R . " $w
                        GROUP BY f.nomor_pesanan, r.tipe_bisnis", $p);
    $pita = pita_margin();
    $grup = [];
    $tanpaNilai = 0;
    foreach ($rows as $r) {
        $nilai = (float) $r['nilai']; $biaya = (float) $r['biaya'];
        if ($nilai <= 0) { $tanpaNilai++; continue; }   // pesanan tanpa nilai tidak punya persen margin
        foreach ([$r['tipe'], 'Semua tipe'] as $g) {
            $grup[$g]['pm'][] = ($nilai - $biaya) / $nilai;
            $grup[$g]['nilai'] = ($grup[$g]['nilai'] ?? 0) + $nilai;
            $grup[$g]['biaya'] = ($grup[$g]['biaya'] ?? 0) + $biaya;
        }
    }
    $hasil = [];
    foreach ($grup as $nama => $g) {
        $pm = $g['pm'];
        sort($pm);
        $n = count($pm);
        $jumlah = array_fill(0, count($pita), 0);
        $rugi = 0;
        foreach ($pm as $x) {
            if ($x < 0) $rugi++;
            foreach ($pita as $i => [$bawah, $atas]) { if ($x >= $bawah && $x < $atas) { $jumlah[$i]++; break; } }
        }
        $hasil[] = [
            'tipe' => $nama, 'pesanan' => $n, 'jumlah' => $jumlah,
            'porsi' => array_map(fn($j) => $n ? $j / $n : null, $jumlah),
            'porsi_rugi' => $n ? $rugi / $n : null,
            'median' => persentil($pm, 0.5), 'p10' => persentil($pm, 0.1), 'p90' => persentil($pm, 0.9),
            'margin_tertimbang' => bagi($g['nilai'] - $g['biaya'], $g['nilai']),
        ];
    }
    // "Semua tipe" di atas, lalu tipe dengan pesanan terbanyak
    usort($hasil, fn($a, $b) => ($a['tipe'] === 'Semua tipe' ? -1 : ($b['tipe'] === 'Semua tipe' ? 1 : $b['pesanan'] <=> $a['pesanan'])));
    return [
        'pita' => array_column($pita, 2),
        'tipe' => $hasil,
        'tanpa_nilai' => $tanpaNilai,
        'kirim' => lama_kirim($db, $tahun),
    ];
}

/**
 * Pemeriksaan lama kirim (tanggal kirim - tanggal pesan) per pesanan. Dipakai untuk menjelaskan kenapa E3 memakai
 * margin, bukan lama kirim seperti contoh Northwind. Tanggal kirim -1 = belum dikirim.
 * Selisih hari dihitung di PHP supaya query sama di MySQL dan MariaDB.
 */
function lama_kirim(PDO $db, ?int $tahun): array {
    [$w, $p] = saring_eks($tahun, null);
    $rows = ambil($db, "SELECT DISTINCT f.nomor_pesanan, f.tanggal_kirim_key AS kunci_kirim,
                               t.tanggal AS pesan, tk.tanggal AS kirim, tj.tanggal AS jatuh_tempo
                        FROM fact_penjualan_reseller f
                        JOIN dim_tanggal t  ON t.tanggal_key  = f.tanggal_pesan_key
                        JOIN dim_tanggal tk ON tk.tanggal_key = f.tanggal_kirim_key
                        JOIN dim_tanggal tj ON tj.tanggal_key = f.tanggal_jatuh_tempo_key
                        $w", $p);
    $hari = []; $belum = 0; $lewat = 0;
    foreach ($rows as $r) {
        if ((int) $r['kunci_kirim'] === -1) { $belum++; continue; }
        $pesan = new DateTime($r['pesan']);
        $kirim = new DateTime($r['kirim']);
        $d = (int) $pesan->diff($kirim)->format('%r%a');
        $hari[] = $d;
        if ($kirim > new DateTime($r['jatuh_tempo'])) $lewat++;
    }
    $sebaran = array_count_values($hari);
    ksort($sebaran);
    return [
        'pesanan' => count($rows), 'dikirim' => count($hari), 'belum' => $belum,
        'min' => $hari ? min($hari) : null, 'maks' => $hari ? max($hari) : null,
        'rata' => $hari ? array_sum($hari) / count($hari) : null,
        'lewat_jatuh_tempo' => $lewat,
        'sebaran' => $sebaran,
    ];
}

// ---------------------------------------------------------------------------------------------
//  E4. Arus penjualan (Sankey): kategori -> negara wilayah -> tipe bisnis reseller
// ---------------------------------------------------------------------------------------------

// Satu baris per jalur utuh. Laman menjumlahkan baris ini per pasangan kolom untuk menggambar arus.
function eks_arus(PDO $db, ?int $tahun, ?string $kategori): array {
    [$w, $p] = saring_eks($tahun, $kategori);
    return angka(ambil($db, "SELECT p.kategori, w.nama_negara AS negara, r.tipe_bisnis AS tipe,
                                    SUM(f.nilai_penjualan) AS nilai, SUM(" . MARGIN . ") AS margin,
                                    COUNT(DISTINCT f.nomor_pesanan) AS pesanan
                             " . DARI_R . " $w
                             GROUP BY p.kategori, w.nama_negara, r.tipe_bisnis
                             ORDER BY nilai DESC", $p),
                 ['nilai', 'margin'], ['pesanan']);
}
