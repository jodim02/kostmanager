<?php
require_once __DIR__ . "/../../config/helpers.php";

if ($_SERVER["REQUEST_METHOD"] !== "GET") {
    response(false, "Method tidak diizinkan.", [], 405);
}

$id = filter_var($_GET["id"] ?? null, FILTER_VALIDATE_INT);
if (!$id || $id < 1) {
    response(false, "ID kamar tidak valid.", [], 400);
}

try {
    require_once __DIR__ . "/../../config/database.php";

    // Pemeriksaan status approved tetap dilakukan pada detail.
    $stmt = $pdo->prepare(
        "SELECT k.id, u.nama_kost, u.alamat_kost, u.kontak_kost,
                k.nomor_kamar, k.tipe_kamar, k.harga_sewa,
                k.status, k.foto_url, k.fasilitas, k.deskripsi
         FROM kamar k
         INNER JOIN users u ON u.id = k.user_id
         WHERE k.id = ? AND u.status_akun = 'approved'"
    );
    $stmt->execute([$id]);
    $room = $stmt->fetch(PDO::FETCH_ASSOC);
    if (!$room) {
        response(false, "Kamar tidak ditemukan.", [], 404);
    }
    $room["id"] = (int) $room["id"];
    $room["harga_sewa"] = (float) $room["harga_sewa"];
    response(true, "Detail kamar berhasil diambil.", ["room" => $room]);
} catch (PDOException $e) {
    response(false, "Gagal mengambil detail kamar.", [], 500);
}
