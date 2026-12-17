
<?php

require_once __DIR__ . "/../../config/auth.php";

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    response(false, "Method tidak diizinkan.", [], 405);
}

try {
    require_once __DIR__ . "/../../config/database.php";

    $userId = requireAuth($pdo);
    $data = getInput();

    $id = filter_var(
        $data["id"] ?? null,
        FILTER_VALIDATE_INT
    );

    if ($id <= 0) {
        response(false, "ID pembayaran tidak valid.", [], 400);
    }

    // Menghapus pembayaran milik pengguna
    $stmt = $pdo->prepare(
        "DELETE FROM pembayaran
         WHERE id = ? AND user_id = ?"
    );

    $stmt->execute([$id, $userId]);

    if ($stmt->rowCount() === 0) {
        response(
            false,
            "Pembayaran tidak ditemukan.",
            [],
            404
        );
    }

    response(true, "Pembayaran berhasil dibatalkan.");

} catch (PDOException $e) {
    response(
        false,
        "Gagal membatalkan pembayaran.",
        [],
        500
    );
}
