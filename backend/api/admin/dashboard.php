<?php

require_once __DIR__ . "/../../config/admin_auth.php";

if ($_SERVER["REQUEST_METHOD"] !== "GET") {
    response(false, "Method tidak diizinkan.", [], 405);
}

try {
    require_once __DIR__ . "/../../config/database.php";

    requireAdminAuth($pdo);

    // Menghitung mitra yang telah disetujui
    $stmt = $pdo->query(
        "SELECT
            (SELECT COUNT(*) FROM users
             WHERE status_akun = 'approved')
                AS total_mitra,

            (SELECT COUNT(*) FROM users
             WHERE status_akun = 'pending')
                AS total_pending"
    );

    $statistik = $stmt->fetch(PDO::FETCH_ASSOC);

    // Mengambil daftar pendaftar baru
    $stmt = $pdo->query(
        "SELECT
            id,
            nama_lengkap,
            nama_kost,
            alamat_kost,
            username,
            email,
            created_at,
            status_akun
         FROM users
         WHERE status_akun = 'pending'
         ORDER BY created_at DESC"
    );

    $pendaftar = $stmt->fetchAll(PDO::FETCH_ASSOC);

    response(true, "Dashboard admin berhasil diambil.", [
        "statistik" => $statistik,
        "pendaftar" => $pendaftar
    ]);

} catch (Throwable $e) {
    response(false, "Gagal mengambil dashboard admin.", [], 500);
}