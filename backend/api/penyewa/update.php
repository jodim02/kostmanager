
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

    $nama = trim($data["nama_penyewa"] ?? "");
    $noHp = trim($data["no_hp"] ?? "");

    $jatuhTempo = filter_var(
        $data["tanggal_jatuh_tempo"] ?? null,
        FILTER_VALIDATE_INT
    );

    if ($id <= 0 || $nama === "" || $noHp === "") {
        response(false, "Lengkapi semua kolom.", [], 400);
    }

    if ($jatuhTempo < 1 || $jatuhTempo > 31) {
        response(
            false,
            "Tanggal jatuh tempo harus 1–31.",
            [],
            400
        );
    }

    $pdo->beginTransaction();

    // Memeriksa penyewa aktif milik pengguna
    $stmt = $pdo->prepare(
        "SELECT id FROM penyewa
         WHERE id = ?
         AND user_id = ?
         AND tanggal_keluar IS NULL
         FOR UPDATE"
    );

    $stmt->execute([$id, $userId]);

    if (!$stmt->fetch()) {
        $pdo->rollBack();
        response(false, "Penyewa tidak ditemukan.", [], 404);
    }

    // Memperbarui data penyewa
    $stmt = $pdo->prepare(
        "UPDATE penyewa
         SET nama_penyewa = ?,
             no_hp = ?,
             tanggal_jatuh_tempo = ?
         WHERE id = ?
         AND user_id = ?
         AND tanggal_keluar IS NULL"
    );

    $stmt->execute([
        $nama,
        $noHp,
        $jatuhTempo,
        $id,
        $userId
    ]);

    $pdo->commit();

    response(true, "Data penyewa berhasil diperbarui.");

} catch (PDOException $e) {
    if (isset($pdo) && $pdo->inTransaction()) {
        $pdo->rollBack();
    }

    response(false, "Gagal memperbarui penyewa.", [], 500);
}
