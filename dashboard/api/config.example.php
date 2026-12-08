<?php
/*
 * config.example.php  |  Contoh pengaturan koneksi database untuk api.php
 *
 * Cara pakai: salin file ini menjadi config.php (di folder yang sama), lalu isi nilai yang sesuai.
 * config.php berisi kata sandi dan TIDAK boleh masuk Git (sudah ada di .gitignore).
 * File ini (config.example.php) aman di-commit karena hanya berisi contoh.
 *
 * Akun database harus akun BACA SAJA (hanya SELECT). Skrip pembuatnya: sql/baca-dashboard.sql
 */
return [
    'dsn'  => 'mysql:host=127.0.0.1;port=3306;dbname=dw_kelompok_7;charset=utf8mb4',
    'user' => 'dw_baca',
    'pass' => 'GANTI_KATA_SANDI',
];
