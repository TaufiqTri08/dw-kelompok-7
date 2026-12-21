// config.js  |  Pengaturan bersama laman Dashboard, Analysis, dan Eksplorasi. Tidak berisi kata sandi, aman di-commit.
window.APP = {
  kelompok: 'Kelompok 7',
  judul: 'Penjualan Reseller',
  logo: 'K7',                      // teks di kotak logo pada pita atas (ganti dengan logo kelompok kalau ada)
  api: 'api/api.php',
  // Alamat OLAP view (aplikasi Tomcat bernama "olap"):
  // - di laptop (localhost atau 127.0.0.1, port berapa pun: php -S port 8000, atau Apache XAMPP port 80),
  //   Tomcat dibuka langsung di port 8080
  // - di server (Apache XAMPP + VirtualHost), /olap/ diteruskan Apache ke Tomcat di alamat yang sama
  olap: (location.hostname === 'localhost' || location.hostname === '127.0.0.1') ? 'http://localhost:8080/olap/' : '/olap/'
};
