
<?php

require_once __DIR__ . "/../../config/auth.php";

date_default_timezone_set("Asia/Makassar");

if ($_SERVER["REQUEST_METHOD"] !== "GET") {
    response(false, "Method tidak diizinkan.", [], 405);
}

try {
    require_once __DIR__ . "/../../config/database.php";

    $userId = requireAuth($pdo);

    $bulan = $_GET["bulan"] ?? date("Y-m");

    // Validasi format bulan
    if (!is_string($bulan) ||
        !preg_match('/^\d{4}-(0[1-9]|1[0-2])$/', $bulan)) {
        response(false, "Format bulan harus YYYY-MM.", [], 400);
    }

    $stmt = $pdo->prepare(
        "SELECT
            p.id AS penyewa_id,
            p.nama_penyewa,
            p.no_hp,
            p.tanggal_masuk,
            p.tanggal_jatuh_tempo,
            k.id AS kamar_id,
            k.nomor_kamar,
            k.harga_sewa,
            b.id AS pembayaran_id,
            b.jumlah,
            b.metode_bayar,
            b.tanggal_bayar,
            CASE
                WHEN b.id IS NULL THEN 'Belum Lunas'
                ELSE 'Lunas'
            END AS status_pembayaran

         FROM penyewa p

         JOIN kamar k
            ON k.id = p.kamar_id
            AND k.user_id = p.user_id

         LEFT JOIN pembayaran b
            ON b.penyewa_id = p.id
            AND b.user_id = p.user_id
            AND b.bulan_tagihan = ?

         WHERE p.user_id = ?
         AND p.tanggal_keluar IS NULL

         ORDER BY k.nomor_kamar ASC"
    );

    $stmt->execute([$bulan, $userId]);

    $bills = $stmt->fetchAll();

    foreach ($bills as &$bill) {
        $bill["penyewa_id"] = (int) $bill["penyewa_id"];
        $bill["kamar_id"] = (int) $bill["kamar_id"];

        $bill["tanggal_jatuh_tempo"] =
            (int) $bill["tanggal_jatuh_tempo"];

        $bill["harga_sewa"] =
            (float) $bill["harga_sewa"];

        $bill["pembayaran_id"] =
            $bill["pembayaran_id"] !== null
            ? (int) $bill["pembayaran_id"]
            : null;

        $bill["jumlah"] =
            $bill["jumlah"] !== null
            ? (float) $bill["jumlah"]
            : null;
    }

    unset($bill);

    response(true, "Data tagihan berhasil diambil.", [
        "bulan" => $bulan,
        "bills" => $bills
    ]);

} catch (PDOException $e) {
    response(false, "Gagal mengambil data tagihan.", [], 500);
}
