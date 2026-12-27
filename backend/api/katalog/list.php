<?php
require_once __DIR__ . "/../../config/helpers.php";

if ($_SERVER["REQUEST_METHOD"] !== "GET") {
    response(false, "Method tidak diizinkan.", [], 405);
}

try {
    require_once __DIR__ . "/../../config/database.php";

    // Katalog publik. Hanya kamar dari mitra yang disetujui.
    // Jangan mengirim email, nama pemilik, hash, token, atau data penyewa.
    $stmt = $pdo->query(
        "SELECT k.id, u.nama_kost, u.alamat_kost,
                k.nomor_kamar, k.tipe_kamar, k.harga_sewa,
                k.status, k.foto_url
         FROM kamar k
         INNER JOIN users u ON u.id = k.user_id
         WHERE u.status_akun = 'approved'
         ORDER BY CASE WHEN k.status = 'Kosong' THEN 0 ELSE 1 END,
                  u.nama_kost ASC, k.nomor_kamar ASC, k.id ASC"
    );

    $rooms = $stmt->fetchAll(PDO::FETCH_ASSOC);
    foreach ($rooms as &$room) {
        $room["id"] = (int) $room["id"];
        $room["harga_sewa"] = (float) $room["harga_sewa"];
    }
    unset($room);

    response(true, "Daftar kamar berhasil diambil.", ["rooms" => $rooms]);
} catch (PDOException $e) {
    response(false, "Gagal mengambil katalog kost.", [], 500);
}
