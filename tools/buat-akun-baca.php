<?php
/*
 * buat-akun-baca.php  |  Membuat ulang akun database khusus baca (dw_baca) sesudah MySQL dibangun ulang.
 *
 * Pakai (dari cmd, di folder repo):
 *   C:\xampp\php\php.exe tools\buat-akun-baca.php
 *
 * Yang dilakukan:
 *   1. Membaca nama akun dan kata sandi dari dashboard\api\config.php (berkas itu tidak ikut Git, jadi
 *      kata sandi tidak pernah tertulis di skrip ini).
 *   2. Login sebagai root (tanpa kata sandi, bawaan XAMPP), membuat akun untuk localhost dan 127.0.0.1,
 *      memberi SELECT saja pada dw_kelompok_7.
 *   3. Login sebagai akun itu, menghitung baris fakta (harus 60919), lalu mencoba DELETE pada baris yang
 *      tidak ada. DELETE harus ditolak (galat 1142). Itu bukti akun benar-benar hanya baca.
 *
 * Skrip ini setara dengan sql/baca-dashboard.sql, hanya kata sandinya diambil dari config.php.
 * Kata sandi tidak dicetak.
 */
if (PHP_SAPI !== 'cli') { exit("Jalankan dari cmd.\n"); }

$cfgFile = __DIR__ . DIRECTORY_SEPARATOR . '..' . DIRECTORY_SEPARATOR . 'dashboard' . DIRECTORY_SEPARATOR . 'api' . DIRECTORY_SEPARATOR . 'config.php';
if (!is_file($cfgFile)) { exit("config.php tidak ditemukan: $cfgFile\nSalin config.example.php menjadi config.php dan isi kata sandinya dulu.\n"); }
$cfg  = require $cfgFile;
$user = (string) ($cfg['user'] ?? '');
$pass = (string) ($cfg['pass'] ?? '');
if ($user === '' || $pass === '' || $pass === 'GANTI_KATA_SANDI') {
    exit("Kata sandi di config.php masih kosong atau masih GANTI_KATA_SANDI. Isi dulu, lalu jalankan lagi.\n");
}

$opsi = [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION];
$root = new PDO('mysql:host=127.0.0.1;port=3306;charset=utf8mb4', 'root', '', $opsi);

foreach (['localhost', '127.0.0.1'] as $host) {
    $akun = $root->quote($user) . '@' . $root->quote($host);
    $root->exec("CREATE USER IF NOT EXISTS $akun IDENTIFIED BY " . $root->quote($pass));
    $root->exec("ALTER USER $akun IDENTIFIED BY " . $root->quote($pass));       // samakan dengan config.php
    $root->exec("GRANT SELECT ON dw_kelompok_7.* TO $akun");
    echo "Akun $user@$host: dibuat, hanya SELECT pada dw_kelompok_7.\n";
}
$root->exec('FLUSH PRIVILEGES');

// Pemeriksaan sebagai akun itu sendiri (lewat dsn di config.php, seperti yang dipakai api.php).
$baca = new PDO($cfg['dsn'], $user, $pass, $opsi);
$n = (int) $baca->query('SELECT COUNT(*) FROM fact_penjualan_reseller')->fetchColumn();
echo 'Baris fakta terbaca: ' . number_format($n, 0, ',', '.') . ($n === 60919 ? "  OK (harus 60.919)\n" : "  TIDAK SAMA dengan 60.919, periksa impor.\n");

try {
    $baca->exec('DELETE FROM dim_wilayah WHERE wilayah_key = -999999');         // baris ini memang tidak ada
    echo "DELETE DITERIMA. Akun bukan baca saja, periksa GRANT-nya.\n";
} catch (PDOException $e) {
    $kode = (int) ($e->errorInfo[1] ?? 0);
    echo 'DELETE ditolak, galat ' . $kode . ($kode === 1142 ? "  OK (akun hanya baca)\n" : "  (bukan 1142, baca pesannya)\n");
    echo '  ' . $e->getMessage() . "\n";
}
