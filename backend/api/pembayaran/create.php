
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

    $penyewaId = filter_var(
        $data["penyewa_id"] ?? null,
        FILTER_VALIDATE_INT
    );

    $bulan = $data["bulan_tagihan"] ?? date("Y-m");
    $metode = $data["metode_bayar"] ?? "";

    if ($penyewaId <= 0) {
        response(false, "ID penyewa tidak valid.", [], 400);
    }

    if (!is_string($bulan) ||
        !preg_match('/^\d{4}-(0[1-9]|1[0-2])$/', $bulan)) {
        response(false, "Format bulan harus YYYY-MM.", [], 400);
    }

    if (!is_string($metode) ||
        trim($metode) === "" ||
        strlen($metode) > 50) {
        response(false, "Metode pembayaran tidak valid.", [], 400);
    }

    $metode = trim($metode);

    $pdo->beginTransaction();

    // Memeriksa penyewa dan kamar
    $stmt = $pdo->prepare(
        "SELECT kamar_id FROM penyewa
         WHERE id = ? AND user_id = ?"
    );

    $stmt->execute([$penyewaId, $userId]);

    $tenant = $stmt->fetch();

    if (!$tenant) {
        $pdo->rollBack();
        response(false, "Penyewa tidak ditemukan.", [], 404);
    }

    // Mengunci kamar dan mengambil harga sewa
    $stmt = $pdo->prepare(
        "SELECT harga_sewa FROM kamar
         WHERE id = ? AND user_id = ?
         FOR UPDATE"
    );

    $stmt->execute([
        $tenant["kamar_id"],
        $userId
    ]);

    $room = $stmt->fetch();

    if (!$room) {
        $pdo->rollBack();
        response(false, "Kamar tidak ditemukan.", [], 404);
    }

    // Memeriksa apakah penyewa masih aktif
    $stmt = $pdo->prepare(
        "SELECT tanggal_keluar FROM penyewa
         WHERE id = ? AND user_id = ?
         FOR UPDATE"
    );

    $stmt->execute([$penyewaId, $userId]);

    $tenant = $stmt->fetch();

    if (!$tenant || $tenant["tanggal_keluar"] !== null) {
        $pdo->rollBack();
        response(false, "Penyewa tidak aktif.", [], 409);
    }

    // Nominal diambil dari database
    $jumlah = $room["harga_sewa"];

    // Mencatat pembayaran
    $stmt = $pdo->prepare(
        "INSERT INTO pembayaran
         (
            user_id,
            penyewa_id,
            bulan_tagihan,
            jumlah,
            metode_bayar,
            tanggal_bayar
         )
         VALUES (?, ?, ?, ?, ?, ?)"
    );

    $stmt->execute([
        $userId,
        $penyewaId,
        $bulan,
        $jumlah,
        $metode,
        date("Y-m-d")
    ]);

    $pembayaranId = (int) $pdo->lastInsertId();

    $pdo->commit();

    response(true, "Pembayaran berhasil dicatat.", [
        "id" => $pembayaranId,
        "jumlah" => (float) $jumlah
    ], 201);

} catch (PDOException $e) {
    if (isset($pdo) && $pdo->inTransaction()) {
        $pdo->rollBack();
    }

    if (($e->errorInfo[1] ?? 0) == 1062) {
        response(
            false,
            "Tagihan bulan ini sudah dibayar.",
            [],
            409
        );
    }

    response(false, "Gagal mencatat pembayaran.", [], 500);
}
