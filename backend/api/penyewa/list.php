
<?php

require_once __DIR__ . "/../../config/auth.php";

if ($_SERVER["REQUEST_METHOD"] !== "GET") {
    response(false, "Method tidak diizinkan.", [], 405);
}

try {
    require_once __DIR__ . "/../../config/database.php";

    $userId = requireAuth($pdo);

    $stmt = $pdo->prepare(
        "SELECT
            p.id,
            p.nama_penyewa,
            p.no_hp,
            p.tanggal_masuk,
            p.tanggal_jatuh_tempo,
            k.id AS kamar_id,
            k.nomor_kamar,
            k.harga_sewa
         FROM penyewa p
         JOIN kamar k
            ON k.id = p.kamar_id
            AND k.user_id = p.user_id
         WHERE p.user_id = ?
         AND p.tanggal_keluar IS NULL
         ORDER BY k.nomor_kamar ASC"
    );

    $stmt->execute([$userId]);

    $tenants = $stmt->fetchAll();

    foreach ($tenants as &$tenant) {
        $tenant["id"] = (int) $tenant["id"];
        $tenant["kamar_id"] = (int) $tenant["kamar_id"];
        $tenant["tanggal_jatuh_tempo"] =
            (int) $tenant["tanggal_jatuh_tempo"];
        $tenant["harga_sewa"] =
            (float) $tenant["harga_sewa"];
    }

    unset($tenant);

    response(true, "Data penyewa berhasil diambil.", [
        "tenants" => $tenants
    ]);

} catch (PDOException $e) {
    response(false, "Gagal mengambil data penyewa.", [], 500);
}
