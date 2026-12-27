<?php
require_once __DIR__ . "/../../config/admin_auth.php";
header("Cache-Control: no-store");
if ($_SERVER["REQUEST_METHOD"] !== "GET") {
    response(false, "Method tidak diizinkan.", [], 405);
}
try {
    require_once __DIR__ . "/../../config/database.php";
    requireAdminAuth($pdo);
    $stmt = $pdo->query(
        "SELECT r.user_id, r.request_key, r.status, r.requested_at, r.expires_at,
                u.nama_lengkap, u.nama_kost, u.username, u.email, u.alamat_kost
         FROM password_reset_requests r
         INNER JOIN users u ON u.id = r.user_id
         WHERE u.status_akun = 'approved'
         AND r.credential_version = SHA2(u.password_hash, 256)
         AND ((r.status = 'pending' AND r.requested_at > DATE_SUB(NOW(), INTERVAL 24 HOUR))
           OR (r.status = 'issued' AND r.expires_at > NOW()))
         ORDER BY r.requested_at DESC"
    );
    response(true, "Daftar permintaan berhasil diambil.", ["requests" => $stmt->fetchAll()]);
} catch (Throwable $e) {
    response(false, "Gagal mengambil permintaan reset.", [], 500);
}
