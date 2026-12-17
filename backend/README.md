# KostManager REST API

Backend aplikasi KostManager untuk mengelola kamar,
penyewa, tagihan, pembayaran, dan rekap pemasukan kost.

## Teknologi

- PHP Native 8.3
- MySQL 8.0
- PDO
- REST API
- JSON
- Bearer Token Authentication
- Laragon

## Persyaratan

- Laragon
- PHP
- MySQL
- Apache
- Git

## Instalasi Backend

1. Clone repository KostManager dari GitHub.
2. Salin folder backend ke C:\laragon\www.
3. Ubah nama folder backend menjadi kostmanager_api.
4. Jalankan Apache dan MySQL melalui Laragon.
5. Buat database bernama kostmanager_online.
6. Import file database/schema.sql ke database tersebut.
7. Salin config/database.example.php menjadi
   config/database.php.
8. Sesuaikan username dan password MySQL.

## Konfigurasi Database Lokal

Host: 127.0.0.1
Port: 3306
Database: kostmanager_online

Username dan password disesuaikan dengan
konfigurasi MySQL masing-masing.

## Base URL

http://localhost/kostmanager_api/api

## Modul REST API

- auth: Registrasi, login, dan logout.
- kamar: Manajemen kamar.
- penyewa: Manajemen penyewa dan checkout.
- pembayaran: Pencatatan dan pembatalan pembayaran.
- rekap: Rekap pemasukan bulanan dan tahunan.
- profil: Informasi profil dan perubahan password.

## Autentikasi

Endpoint yang membutuhkan autentikasi menggunakan:

Authorization: Bearer TOKEN

## Menjalankan Flutter Web

flutter pub get

flutter run -d chrome --web-port=8080

## Keamanan

- Jangan mengunggah config/database.php.
- Jangan mengunggah password atau token autentikasi.
- Jangan mengunggah backup database berisi data pengguna.
- Gunakan HTTPS pada server produksi.
- Sesuaikan konfigurasi CORS saat deployment.

## Tim Pengembang

- Jodim Robertus
- Akram
- Yufli Mentaruk