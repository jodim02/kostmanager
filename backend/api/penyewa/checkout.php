
<?php

require_once __DIR__ . "/../../config/auth.php";

date_default_timezone_set("Asia/Makassar");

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
        response(false, "ID penyewa tidak valid.", [], 400);
    }

    $pdo->beginTransaction();

    // Mencari kamar milik penyewa
    $stmt = $pdo->prepare(
        "SELECT kamar_id FROM penyewa
         WHERE id = ? AND user_id = ?"
    );

    $stmt->execute([$id, $userId]);

    $tenant = $stmt->fetch();

    if (!$tenant) {
        $pdo->rollBack();
        response(false, "Penyewa tidak ditemukan.", [], 404);
    }

    $kamarId = $tenant["kamar_id"];

    // Mengunci kamar terlebih dahulu
    $stmt = $pdo->prepare(
        "SELECT id FROM kamar
         WHERE id = ? AND user_id = ?
         FOR UPDATE"
    );

    $stmt->execute([$kamarId, $userId]);

    if (!$stmt->fetch()) {
        $pdo->rollBack();
        response(false, "Kamar tidak ditemukan.", [], 404);
    }

    // Memeriksa kembali status penyewa
    $stmt = $pdo->prepare(
        "SELECT tanggal_keluar FROM penyewa
         WHERE id = ? AND user_id = ?
         FOR UPDATE"
    );

    $stmt->execute([$id, $userId]);

    $tenant = $stmt->fetch();

    if (!$tenant) {
        $pdo->rollBack();
        response(false, "Penyewa tidak ditemukan.", [], 404);
    }

    if ($tenant["tanggal_keluar"] !== null) {
        $pdo->rollBack();
        response(false, "Penyewa sudah checkout.", [], 409);
    }

    // Mengisi tanggal keluar
    $stmt = $pdo->prepare(
        "UPDATE penyewa
         SET tanggal_keluar = ?
         WHERE id = ? AND user_id = ?"
    );

    $stmt->execute([
        date("Y-m-d"),
        $id,
        $userId
    ]);

    // Mengubah status kamar menjadi Kosong
    $stmt = $pdo->prepare(
        "UPDATE kamar
         SET status = 'Kosong'
         WHERE id = ? AND user_id = ?"
    );

    $stmt->execute([$kamarId, $userId]);

    $pdo->commit();

    response(true, "Checkout penyewa berhasil.");

} catch (PDOException $e) {
    if (isset($pdo) && $pdo->inTransaction()) {
        $pdo->rollBack();
    }

    response(false, "Checkout penyewa gagal.", [], 500);
}
