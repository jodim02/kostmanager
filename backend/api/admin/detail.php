<?php

require_once __DIR__ . "/../../config/admin_auth.php";

if ($_SERVER["REQUEST_METHOD"] !== "GET") {
    response(false, "Method tidak diizinkan.", [], 405);
}

try {
    require_once __DIR__ . "/../../config/database.php";

    $adminId = requireAdminAuth($pdo);

    $stmt = $pdo->prepare(
        "SELECT id, nama_lengkap, username, email, created_at
         FROM admins
         WHERE id = ?"
    );

    $stmt->execute([$adminId]);

    $admin = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$admin) {
        response(false, "Administrator tidak ditemukan.", [], 404);
    }

    response(true, "Data admin berhasil diambil.", [
        "admin" => $admin
    ]);

} catch (Throwable $e) {
    response(false, "Gagal mengambil data admin.", [], 500);
}