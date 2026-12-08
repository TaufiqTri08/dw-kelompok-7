<?php
/*
 * pasang-olap.php  |  Memasang berkas OLAP view dari repo ke Tomcat, sekaligus mengisi kata sandi akun dw_baca.
 *
 * Pakai (dari cmd, di folder repo):
 *   C:\xampp\php\php.exe tools\pasang-olap.php
 *   C:\xampp\php\php.exe tools\pasang-olap.php "D:\tomcat\webapps\olap"      -> kalau folder aplikasi olap di tempat lain
 *
 * Yang dilakukan: menyalin seluruh isi olap\web\ ke folder aplikasi olap di Tomcat (bawaan
 * C:\xampp\tomcat\webapps\olap), dan di setiap berkas yang memuat GANTI_KATA_SANDI mengganti tulisan itu
 * dengan kata sandi dari dashboard\api\config.php. Kata sandi tidak dicetak dan tidak ditulis ke folder repo.
 * Ini sama dengan langkah 6 butir 5 dan 7 di dashboard\README.md, hanya tanpa penggantian manual.
 *
 * Aman diulang. Tidak menyentuh WEB-INF\web.xml, datasources.xml, atau berkas Tomcat lain.
 * Sesudahnya matikan lalu nyalakan Tomcat (XAMPP Control Panel).
 */
if (PHP_SAPI !== 'cli') { exit("Jalankan dari cmd.\n"); }

$sep    = DIRECTORY_SEPARATOR;
$repo   = realpath(__DIR__ . $sep . '..');
$sumber = $repo . $sep . 'olap' . $sep . 'web';
$tujuan = rtrim($argv[1] ?? 'C:\\xampp\\tomcat\\webapps\\olap', '\\/');

if (!is_dir($sumber)) { exit("Folder sumber tidak ada: $sumber\n"); }
if (!is_file($tujuan . $sep . 'WEB-INF' . $sep . 'web.xml') || !is_dir($tujuan . $sep . 'WEB-INF' . $sep . 'queries')) {
    exit("Bukan folder aplikasi olap di Tomcat (WEB-INF\\web.xml atau WEB-INF\\queries tidak ada): $tujuan\n"
       . "Sebutkan folder yang benar sebagai argumen, atau ikuti langkah 6 di dashboard\\README.md.\n");
}

$cfgFile = $repo . $sep . 'dashboard' . $sep . 'api' . $sep . 'config.php';
if (!is_file($cfgFile)) { exit("config.php tidak ditemukan: $cfgFile\n"); }
$cfg  = require $cfgFile;
$pass = (string) ($cfg['pass'] ?? '');
if ($pass === '' || $pass === 'GANTI_KATA_SANDI') { exit("Kata sandi di config.php masih kosong atau GANTI_KATA_SANDI.\n"); }

$salin = 0; $isi = 0; $baru = 0;
$it = new RecursiveIteratorIterator(new RecursiveDirectoryIterator($sumber, FilesystemIterator::SKIP_DOTS));
foreach ($it as $f) {
    if (!$f->isFile()) { continue; }
    $rel   = substr($f->getPathname(), strlen($sumber) + 1);
    $isiB  = file_get_contents($f->getPathname());
    $pakai = strpos($isiB, 'GANTI_KATA_SANDI') !== false;
    if ($pakai) { $isiB = str_replace('GANTI_KATA_SANDI', $pass, $isiB); $isi++; }

    $tuj = $tujuan . $sep . $rel;
    if (!is_dir(dirname($tuj))) { mkdir(dirname($tuj), 0777, true); }
    if (!is_file($tuj)) { $baru++; }
    if (file_put_contents($tuj, $isiB) === false) { exit("Gagal menulis: $tuj\n"); }
    $salin++;
}
echo "Selesai. $salin berkas disalin ke $tujuan ($isi memuat kata sandi dan sudah diisi, $baru berkas baru).\n";
echo "Sekarang matikan lalu nyalakan Tomcat di XAMPP Control Panel, lalu buka http://localhost:8080/olap/\n";
