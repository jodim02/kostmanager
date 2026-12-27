
<?php

require_once __DIR__ . "/../../config/auth.php";

if ($_SERVER["REQUEST_METHOD"] !== "GET") {
    response(false, "Method tidak diizinkan.", [], 405);
}

try {
    require_once __DIR__ . "/../../config/database.php";

    $userId = requireAuth($pdo);

    $stmt = $pdo->prepare(
        "SELECT id, user_id, nomor_kamar,
                tipe_kamar, harga_sewa, status,
                foto_url, fasilitas, deskripsi
         FROM kamar
         WHERE user_id = ?
         ORDER BY nomor_kamar ASC"
    );

    $stmt->execute([$userId]);

    $rooms = $stmt->fetchAll();

    foreach ($rooms as &$room) {
        $room["id"] = (int) $room["id"];
        $room["user_id"] = (int) $room["user_id"];
        $room["harga_sewa"] = (float) $room["harga_sewa"];
    }
    unset($room);

    response(true, "Data kamar berhasil diambil.", [
        "rooms" => $rooms
    ]);

} catch (PDOException $e) {
    response(false, "Gagal mengambil data kamar.", [], 500);
}
