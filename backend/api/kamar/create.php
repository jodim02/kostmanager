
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

    $nomor = trim($data["nomor_kamar"] ?? "");
    $tipe = trim($data["tipe_kamar"] ?? "");
    $harga = $data["harga_sewa"] ?? 0;
    $status = $data["status"] ?? "Kosong";

    if ($nomor === "" || $tipe === "") {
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

    $stmt = $pdo->prepare(
        "INSERT INTO kamar
         (user_id, nomor_kamar, tipe_kamar, harga_sewa, status,
          foto_url, fasilitas, deskripsi)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?)"
    );

    $stmt->execute([
        $userId,
        $nomor,
        $tipe,
        $harga,
        $status,
        $foto,
        $fasilitas,
        $deskripsi
    ]);

    response(true, "Kamar berhasil ditambahkan.", [
        "id" => (int) $pdo->lastInsertId()
    ], 201);

} catch (PDOException $e) {
    if (($e->errorInfo[1] ?? 0) == 1062) {
        response(false, "Nomor kamar sudah terdaftar.", [], 409);
    }

    response(false, "Gagal menambahkan kamar.", [], 500);
}
