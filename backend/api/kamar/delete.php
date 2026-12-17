
<?php

require_once __DIR__ . "/../../config/auth.php";

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    response(false, "Method tidak diizinkan.", [], 405);
}

try {
    require_once __DIR__ . "/../../config/database.php";

    $userId = requireAuth($pdo);
    $data = getInput();

    $id = filter_var($data["id"] ?? null, FILTER_VALIDATE_INT);

    if ($id <= 0) {
        response(false, "ID kamar tidak valid.", [], 400);
    }

    $stmt = $pdo->prepare(
        "DELETE FROM kamar
         WHERE id = ? AND user_id = ?"
    );

    $stmt->execute([$id, $userId]);

    if ($stmt->rowCount() === 0) {
        response(false, "Kamar tidak ditemukan.", [], 404);
    }

    response(true, "Kamar berhasil dihapus.");

} catch (PDOException $e) {
    if (($e->errorInfo[1] ?? 0) == 1451) {
        response(
            false,
            "Kamar memiliki riwayat penyewa sehingga tidak dapat dihapus.",
            [],
            409
        );
    }

    response(false, "Gagal menghapus kamar.", [], 500);
}
