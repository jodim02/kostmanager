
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
    $status = $data["status"] ?? "";

    if ($id <= 0) {
        response(false, "ID kamar tidak valid.", [], 400);
    }

    if (!in_array($status, ["Kosong", "Terisi"], true)) {
        response(false, "Status kamar tidak valid.", [], 400);
    }

    $pdo->beginTransaction();

    // Memeriksa kepemilikan kamar
    $stmt = $pdo->prepare(
        "SELECT id FROM kamar
         WHERE id = ? AND user_id = ?
         FOR UPDATE"
    );

    $stmt->execute([$id, $userId]);

    if (!$stmt->fetch()) {
        $pdo->rollBack();
        response(false, "Kamar tidak ditemukan.", [], 404);
    }

    // Memeriksa penyewa aktif
    if ($status === "Kosong") {
        $stmt = $pdo->prepare(
            "SELECT id FROM penyewa
             WHERE kamar_id = ?
             AND user_id = ?
             AND tanggal_keluar IS NULL
             FOR UPDATE"
        );

        $stmt->execute([$id, $userId]);

        if ($stmt->fetch()) {
            $pdo->rollBack();
            response(false, "Checkout penyewa terlebih dahulu.", [], 409);
        }
    }

    $stmt = $pdo->prepare(
        "UPDATE kamar SET status = ?
         WHERE id = ? AND user_id = ?"
    );

    $stmt->execute([$status, $id, $userId]);

    $pdo->commit();

    response(true, "Status kamar berhasil diperbarui.");

} catch (PDOException $e) {
    if (isset($pdo) && $pdo->inTransaction()) {
        $pdo->rollBack();
    }

    response(false, "Gagal mengubah status kamar.", [], 500);
}
