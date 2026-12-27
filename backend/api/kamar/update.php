
<?php

require_once __DIR__ . "/../../config/auth.php";
require_once __DIR__ . "/../../config/catalog_fields.php";

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    response(false, "Method tidak diizinkan.", [], 405);
}

try {
    require_once __DIR__ . "/../../config/database.php";

    $userId = requireAuth($pdo);
    $data = getInput();
    [$foto, $fasilitas, $deskripsi] = catalogRoomFields($data);

    $id = filter_var($data["id"] ?? null, FILTER_VALIDATE_INT);
    $nomor = trim($data["nomor_kamar"] ?? "");
    $tipe = trim($data["tipe_kamar"] ?? "");
    $harga = $data["harga_sewa"] ?? 0;
    $status = $data["status"] ?? "";

    if ($id <= 0 || $nomor === "" || $tipe === "") {
        response(false, "Lengkapi semua kolom.", [], 400);
    }

    if (!is_numeric($harga) ||
        !is_finite((float) $harga) ||
        $harga <= 0 ||
        $harga > 9999999999999.99) {
        response(false, "Nominal harga sewa tidak valid.", [], 400);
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

    // Memperbarui data kamar
    $stmt = $pdo->prepare(
        "UPDATE kamar
         SET nomor_kamar = ?,
             tipe_kamar = ?,
             harga_sewa = ?,
             status = ?,
             foto_url = COALESCE(?, foto_url),
             fasilitas = COALESCE(?, fasilitas),
             deskripsi = COALESCE(?, deskripsi)
         WHERE id = ? AND user_id = ?"
    );

    $stmt->execute([
        $nomor,
        $tipe,
        $harga,
        $status,
        $foto,
        $fasilitas,
        $deskripsi,
        $id,
        $userId
    ]);

    $pdo->commit();

    response(true, "Data kamar berhasil diperbarui.");

} catch (PDOException $e) {
    if (isset($pdo) && $pdo->inTransaction()) {
        $pdo->rollBack();
    }

    if (($e->errorInfo[1] ?? 0) == 1062) {
        response(false, "Nomor kamar sudah terdaftar.", [], 409);
    }

    response(false, "Gagal memperbarui kamar.", [], 500);
}
