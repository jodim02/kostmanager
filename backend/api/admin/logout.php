<?php

require_once __DIR__ . "/../../config/admin_auth.php";

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    response(false, "Method tidak diizinkan.", [], 405);
}

try {
    require_once __DIR__ . "/../../config/database.php";

    $adminId = requireAdminAuth($pdo);
    $tokenHash = hash("sha256", getAdminToken());

    $stmt = $pdo->prepare(
        "DELETE FROM admin_tokens
         WHERE admin_id = ? AND token_hash = ?"
    );

    $stmt->execute([
        $adminId,
        $tokenHash
    ]);

    response(true, "Logout admin berhasil.");

} catch (Throwable $e) {
    response(false, "Logout admin gagal.", [], 500);
}