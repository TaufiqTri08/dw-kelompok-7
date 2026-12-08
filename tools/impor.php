<?php
/*
 * impor.php  |  Mengimpor berkas hasil mysqldump TANPA mysql.exe, sambil menampilkan kemajuan.
 *
 * Pakai (dari cmd):
 *   C:\xampp\php\php.exe impor.php BERKAS.sql                 -> impor semua database di berkas
 *   C:\xampp\php\php.exe impor.php BERKAS.sql dw_kelompok_7   -> impor hanya database yang disebut
 *   tambahkan --kering di akhir untuk MEMBACA SAJA (tidak menyentuh MySQL), berguna untuk memeriksa isi berkas.
 *
 * Server: 127.0.0.1:3306, akun root tanpa kata sandi (bawaan XAMPP). Galat per pernyataan dicatat di
 * galat_impor_php.txt (di folder yang sama dengan berkas .sql) dan impor diteruskan, seperti mysql --force.
 */
if (PHP_SAPI !== 'cli') { exit("Jalankan dari cmd.\n"); }

$args   = array_slice($argv, 1);
$kering = in_array('--kering', $args, true);
$args   = array_values(array_filter($args, function ($a) { return $a !== '--kering'; }));
if (!$args) { exit("Pakai: php impor.php BERKAS.sql [nama_db ...] [--kering]\n"); }
$berkas = array_shift($args);
$pilih  = $args;                       // kosong = semua database
if (!is_file($berkas)) { exit("Berkas tidak ditemukan: $berkas\n"); }

function sambung()
{
    return new PDO('mysql:host=127.0.0.1;port=3306;charset=utf8mb4', 'root', '', [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
    ]);
}

$db = null;
if (!$kering) {
    $db = sambung();
    $db->exec('SET GLOBAL max_allowed_packet=268435456');   // supaya baris besar tidak ditolak
    $db = sambung();                                          // sesi baru memakai batas yang baru
}

$total   = filesize($berkas);
$fh      = fopen($berkas, 'rb');
$logGal  = fopen(dirname(realpath($berkas)) . DIRECTORY_SEPARATOR . 'galat_impor_php.txt', 'wb');
$delim   = ';';
$buf     = '';
$cur     = null;                       // database yang sedang dibaca
$lewati  = false;
$jumlah  = array();                    // pernyataan dijalankan per database
$galat   = 0;
$mulai   = microtime(true);
$pctLap  = -1;

function lapor($fh, $total, $teks)
{
    $pos = ftell($fh);
    printf("[%3d%%] %s\n", $total ? (int) (100 * $pos / $total) : 0, $teks);
}

while (($baris = fgets($fh)) !== false) {
    $t = rtrim($baris, "\r\n");

    if ($buf === '') {
        if ($t === '') { continue; }
        if (preg_match('/^-- Current Database: `(.+)`\s*$/', $t, $m)) {
            $cur    = $m[1];
            $lewati = $pilih && !in_array($cur, $pilih, true);
            if (!isset($jumlah[$cur])) { $jumlah[$cur] = 0; }
            lapor($fh, $total, ($lewati ? 'lewati ' : ($kering ? 'baca   ' : 'impor  ')) . $cur);
            continue;
        }
        if (strncmp($t, '--', 2) === 0) { continue; }
        if (preg_match('/^DELIMITER\s+(\S+)\s*$/i', $t, $m)) { $delim = $m[1]; continue; }
    }

    $buf .= $baris;
    $ujung = rtrim($buf);
    if (substr($ujung, -strlen($delim)) !== $delim) { continue; }   // pernyataan belum selesai

    $sql = trim(substr($ujung, 0, -strlen($delim)));
    $buf = '';
    if ($sql === '' || $lewati) { continue; }

    $nama = $cur === null ? '(awal)' : $cur;
    if (!isset($jumlah[$nama])) { $jumlah[$nama] = 0; }
    $jumlah[$nama]++;

    if (!$kering) {
        try {
            $db->exec($sql);
        } catch (Throwable $e) {
            $galat++;
            fwrite($logGal, "[$nama] " . $e->getMessage() . "\n    " . substr(preg_replace('/\s+/', ' ', $sql), 0, 200) . "\n");
            if ($galat <= 5) {
                echo "  GALAT di $nama: " . substr($e->getMessage(), 0, 150) . "\n";
            }
        }
    }

    $pct = $total ? (int) (100 * ftell($fh) / $total / 5) * 5 : 0;
    if ($pct !== $pctLap && $pct % 5 === 0) {
        $pctLap = $pct;
        lapor($fh, $total, '... ' . $nama . ' (' . array_sum($jumlah) . ' pernyataan)');
    }
}
fclose($fh);
fclose($logGal);

printf("\nSelesai dalam %.0f detik. Pernyataan %s: %d, galat: %d\n",
    microtime(true) - $mulai, $kering ? 'terbaca' : 'dijalankan', array_sum($jumlah), $galat);
echo "Per database:\n";
foreach ($jumlah as $nama => $n) {
    echo sprintf("  %-34s %6d%s\n", $nama, $n, ($pilih && $nama !== '(awal)' && !in_array($nama, $pilih, true)) ? '  (dilewati)' : '');
}

if (!$kering && $db) {
    echo "\nTabel per database di server sekarang:\n";
    $q = $db->query("SELECT table_schema, COUNT(*) FROM information_schema.tables
                     WHERE table_schema NOT IN ('information_schema','mysql','performance_schema','phpmyadmin','test','sys')
                     GROUP BY table_schema ORDER BY table_schema");
    foreach ($q as $r) { echo sprintf("  %-34s %4d tabel\n", $r[0], $r[1]); }
    if ($galat) { echo "\nAda $galat galat. Lihat galat_impor_php.txt di folder berkas .sql.\n"; }
}
