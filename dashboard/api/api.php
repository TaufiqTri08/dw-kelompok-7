<?php
/*
 * api.php  |  Backend laman Dashboard, Analysis, dan Eksplorasi, star schema dw_kelompok_7 (MySQL/MariaDB).
 * Kelompok 7 | Penjualan Reseller | Pertemuan 14
 *
 * Browser hanya memilih nama query lewat ?q=. Nilai filter selalu lewat parameter. Tidak ada SQL dari browser.
 *
 *   api.php?q=tahun                          daftar tahun pesanan
 *   api.php?q=rentang                        tanggal pesanan pertama dan terakhir di data
 *   api.php?q=wilayah_list                   daftar wilayah penjualan
 *   api.php?q=kpi&tahun=2013&wilayah=Canada  KPI + perbandingan dengan periode yang sama tahun lalu
 *   api.php?q=margin_tahun                   P5  margin kotor per tahun (tidak difilter tahun)
 *   api.php?q=tren_kuartal                   P1  nilai penjualan per kuartal per kategori
 *   api.php?q=produk_bawah_biaya             P5  10 produk dengan margin paling negatif
 *   api.php?q=sales_person&per=orang         P2  10 sales person terbesar (per=versi: sama dengan cube)
 *   api.php?q=wilayah                        P3  penjualan per wilayah (tidak difilter wilayah)
 *   api.php?q=wilayah_tren                   P3  nilai penjualan per wilayah per tahun (garis tren, tanpa filter)
 *   api.php?q=promosi                        P4  nilai diskon per jenis promosi per kategori
 *   api.php?q=analisis                       semua angka laman Analysis
 *   api.php?q=pesanan&hal=1&cari=SO43        penjelajah pesanan, 20 per halaman
 *   api.php?q=pesanan_detail&nomor=SO43659   baris-baris satu pesanan
 *
 * Laman Eksplorasi (filter: tahun dan kategori):
 *   api.php?q=pareto&tahun=2013&kategori=Bikes  E1  nilai penjualan per reseller, diurutkan, dengan porsi kumulatif
 *   api.php?q=perubahan&tahun=2013              E2  perubahan per kategori dibanding periode yang sama tahun lalu
 *   api.php?q=sebaran_margin                    E3  sebaran persen margin per pesanan per tipe bisnis reseller
 *   api.php?q=arus                              E4  nilai penjualan per jalur kategori -> negara -> tipe reseller
 *
 * Filter tahun dan wilayah berlaku untuk semua endpoint dashboard, kecuali: margin_tahun mengabaikan tahun,
 * dan wilayah mengabaikan wilayah. Alasannya sama: supaya semua tahun/wilayah tetap terlihat dan bisa diklik.
 *
 * Coba dari terminal (folder dashboard):  php -S localhost:8000
 */
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');

if (!is_file(__DIR__ . '/config.php')) {
    http_response_code(500);
    echo json_encode(['error' => 'config.php belum ada. Salin config.example.php menjadi config.php lalu isi.']);
    exit;
}
$cfg = require __DIR__ . '/config.php';
require __DIR__ . '/fungsi.php';
require __DIR__ . '/fungsi_eksplorasi.php';

try {
    $db = new PDO($cfg['dsn'], $cfg['user'], $cfg['pass'], [
        PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]);
} catch (PDOException $e) {
    error_log('api.php koneksi: ' . $e->getMessage());          // detail hanya di jendela php -S / log server
    http_response_code(500);
    echo json_encode(['error' => 'Koneksi database gagal']);   // detail tidak dikirim ke browser
    exit;
}

// ---------- filter dari URL (selalu divalidasi, lalu dikirim sebagai parameter) ----------
$tahun    = isset($_GET['tahun']) && ctype_digit($_GET['tahun']) ? (int) $_GET['tahun'] : null;
$wilayah  = isset($_GET['wilayah']) && $_GET['wilayah'] !== '' ? substr($_GET['wilayah'], 0, 50) : null;
$kategori = isset($_GET['kategori']) && $_GET['kategori'] !== '' ? substr($_GET['kategori'], 0, 50) : null;

$q = $_GET['q'] ?? '';
try {
    switch ($q) {
        case 'tahun':
            $out = array_map(fn($r) => (int) $r['tahun'], ambil($db, "SELECT DISTINCT t.tahun " . DARI . " ORDER BY t.tahun"));
            break;

        case 'rentang':
            $out = ambil($db, "SELECT MIN(t.tanggal) AS awal, MAX(t.tanggal) AS akhir " . DARI)[0];
            break;

        case 'wilayah_list':
            $out = ambil($db, "SELECT nama_wilayah, grup_wilayah FROM dim_wilayah WHERE wilayah_key <> -1 ORDER BY grup_wilayah, nama_wilayah");
            break;

        case 'kategori_list':
            $out = array_column(ambil($db, "SELECT DISTINCT kategori FROM dim_produk WHERE produk_key <> -1 ORDER BY kategori"), 'kategori');
            break;

        case 'kpi':
            $out = ['sekarang' => kpi($db, $tahun, $wilayah)];
            if ($tahun !== null && ($ps = periodeSama($db, $tahun))) {
                $out['banding'] = ['periode' => $ps,
                                   'ini'  => kpi($db, null, $wilayah, [$ps['awal'], $ps['akhir']]),
                                   'lalu' => kpi($db, null, $wilayah, [$ps['awal_lalu'], $ps['akhir_lalu']])];
            }
            break;

        case 'margin_tahun':        // P5 (bagian 1)
            $out = margin_tahun($db, $wilayah);
            break;

        case 'tren_kuartal':        // P1
            $out = tren_kuartal($db, $tahun, $wilayah);
            break;

        case 'produk_bawah_biaya':  // P5 (bagian 2)
            $out = produk_bawah_biaya($db, $tahun, $wilayah);
            break;

        case 'sales_person':        // P2
            $out = sales_person($db, $tahun, $wilayah, ($_GET['per'] ?? '') === 'orang' ? 'orang' : 'versi');
            break;

        case 'wilayah':             // P3 (sengaja tanpa filter wilayah)
            $out = wilayah_nilai($db, $tahun);
            break;

        case 'wilayah_tren':        // P3 (garis tren per tahun, tanpa filter)
            $out = wilayah_tren($db);
            break;

        case 'promosi':             // P4
            $out = promosi_diskon($db, $tahun, $wilayah);
            break;

        case 'analisis':
            $out = analisis($db);
            break;

        case 'pesanan':
            $out = pesanan($db, $tahun, $wilayah, $kategori, trim(substr($_GET['cari'] ?? '', 0, 60)),
                           ($_GET['rugi'] ?? '') === '1',
                           isset($_GET['hal']) && ctype_digit($_GET['hal']) ? (int) $_GET['hal'] : 1);
            break;

        case 'pesanan_detail':
            $nomor = $_GET['nomor'] ?? '';
            if (!preg_match('/^[A-Za-z0-9]{1,25}$/', $nomor)) {
                http_response_code(400);
                $out = ['error' => 'Nomor pesanan tidak valid'];
            } else {
                $out = pesanan_detail($db, $nomor);
            }
            break;

        // ---------- laman Eksplorasi ----------
        case 'pareto':              // E1
            $out = eks_pareto($db, $tahun, $kategori);
            break;

        case 'perubahan':           // E2 (sengaja tanpa filter kategori)
            $out = eks_perubahan($db, $tahun);
            break;

        case 'sebaran_margin':      // E3
            $out = eks_sebaran($db, $tahun, $kategori);
            break;

        case 'arus':                // E4
            $out = eks_arus($db, $tahun, $kategori);
            break;

        default:
            http_response_code(400);
            $out = ['error' => 'Parameter q tidak dikenal'];
    }
} catch (PDOException $e) {
    http_response_code(500);
    error_log('api.php: ' . $e->getMessage());       // detail hanya di log server, tidak ke browser
    $out = ['error' => 'Query gagal dijalankan'];
}

echo json_encode($out);
