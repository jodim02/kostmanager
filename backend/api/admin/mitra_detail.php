<?php
require_once __DIR__ . "/../../config/admin_auth.php";
header("Cache-Control: no-store");

if ($_SERVER["REQUEST_METHOD"] !== "GET") {
    response(false, "Method tidak diizinkan.", [], 405);
}
try {
    require_once __DIR__ . "/../../config/database.php";
    requireAdminAuth($pdo);
    $id = filter_var($_GET["id"] ?? null, FILTER_VALIDATE_INT);
    if (!$id || $id < 1) {
        response(false, "ID mitra tidak valid.", [], 400);
    }
    $stmt = $pdo->prepare(
        "SELECT id, nama_lengkap, nama_kost, alamat_kost, kontak_kost,
                username, email, status_akun, created_at
         FROM users WHERE id = ?"
    );
    $stmt->execute([$id]);
    $mitra = $stmt->fetch();
    if (!$mitra) {
        response(false, "Mitra tidak ditemukan.", [], 404);
    }
    response(true, "Detail mitra berhasil diambil.", ["mitra" => $mitra]);
} catch (Throwable $e) {
    response(false, "Gagal mengambil detail mitra.", [], 500);
}
