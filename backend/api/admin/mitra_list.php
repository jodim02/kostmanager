<?php
require_once __DIR__ . "/../../config/admin_auth.php";
header("Cache-Control: no-store");

if ($_SERVER["REQUEST_METHOD"] !== "GET") {
    response(false, "Method tidak diizinkan.", [], 405);
}
try {
    require_once __DIR__ . "/../../config/database.php";
    requireAdminAuth($pdo);
    // Hanya data yang diperlukan administrator; tanpa hash, token, atau data penyewa.
    $stmt = $pdo->query(
        "SELECT id, nama_lengkap, nama_kost, alamat_kost, username, status_akun, created_at
         FROM users
         ORDER BY nama_kost ASC, nama_lengkap ASC, id ASC"
    );
    response(true, "Daftar mitra berhasil diambil.", ["mitra" => $stmt->fetchAll()]);
} catch (Throwable $e) {
    response(false, "Gagal mengambil daftar mitra.", [], 500);
}
