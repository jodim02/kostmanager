
<?php

require_once __DIR__ . "/../../config/auth.php";

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    response(false, "Method tidak diizinkan.", [], 405);
}

try {
    require_once __DIR__ . "/../../config/database.php";

    $userId = requireAuth($pdo);
    $data = getInput();

    $kamarId = filter_var(
        $data["kamar_id"] ?? null,
        FILTER_VALIDATE_INT
    );

    $nama = trim($data["nama_penyewa"] ?? "");
    $noHp = trim($data["no_hp"] ?? "");
    $tanggalMasuk = trim($data["tanggal_masuk"] ?? "");

    // Validasi input
    if (
        $kamarId <= 0 ||
        $nama === "" ||
        $noHp === "" ||
        $tanggalMasuk === ""
    ) {
        response(false, "Lengkapi semua kolom.", [], 400);
    }

    // Validasi tanggal
    $date = DateTime::createFromFormat(
        "!Y-m-d",
        $tanggalMasuk
    );

    if (!$date ||
        $date->format("Y-m-d") !== $tanggalMasuk) {
        response(false, "Tanggal masuk tidak valid.", [], 400);
    }

    // Jatuh tempo berdasarkan tanggal masuk
    $jatuhTempo = (int) $date->format("j");

    $pdo->beginTransaction();

    // Memeriksa kepemilikan dan status kamar
    $stmt = $pdo->prepare(
        "SELECT id, status FROM kamar
         WHERE id = ? AND user_id = ?
         FOR UPDATE"
    );

    $stmt->execute([$kamarId, $userId]);

    $room = $stmt->fetch();

    if (!$room) {
        $pdo->rollBack();
        response(false, "Kamar tidak ditemukan.", [], 404);
    }

    if ($room["status"] !== "Kosong") {
        $pdo->rollBack();
        response(false, "Kamar sudah terisi.", [], 409);
    }

    // Menambahkan penyewa
    $stmt = $pdo->prepare(
        "INSERT INTO penyewa
         (
            user_id,
            kamar_id,
            nama_penyewa,
            no_hp,
            tanggal_masuk,
            tanggal_jatuh_tempo
         )
         VALUES (?, ?, ?, ?, ?, ?)"
    );

    $stmt->execute([
        $userId,
        $kamarId,
        $nama,
        $noHp,
        $tanggalMasuk,
        $jatuhTempo
    ]);

    $penyewaId = (int) $pdo->lastInsertId();

    // Mengubah status kamar
    $stmt = $pdo->prepare(
        "UPDATE kamar SET status = 'Terisi'
         WHERE id = ? AND user_id = ?"
    );

    $stmt->execute([$kamarId, $userId]);

    $pdo->commit();

    response(true, "Penyewa berhasil ditambahkan.", [
        "id" => $penyewaId
    ], 201);

} catch (PDOException $e) {
    if (isset($pdo) && $pdo->inTransaction()) {
        $pdo->rollBack();
    }

    if (($e->errorInfo[1] ?? 0) == 1062) {
        response(false, "Kamar sudah memiliki penyewa aktif.", [], 409);
    }

    response(false, "Gagal menambahkan penyewa.", [], 500);
}
