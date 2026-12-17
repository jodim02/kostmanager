
<?php

require_once __DIR__ . "/../../config/auth.php";

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    response(false, "Method tidak diizinkan.", [], 405);
}

try {
    require_once __DIR__ . "/../../config/database.php";

    $userId = requireAuth($pdo);

    $token = getToken();
    $tokenHash = hash("sha256", $token);

    $stmt = $pdo->prepare(
        "DELETE FROM auth_tokens
         WHERE token_hash = ? AND user_id = ?"
    );

    $stmt->execute([$tokenHash, $userId]);

    response(true, "Logout berhasil.");

} catch (PDOException $e) {
    response(false, "Logout gagal.", [], 500);
}
