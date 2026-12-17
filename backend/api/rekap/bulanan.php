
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

    if (!is_string($bulan) ||
        !preg_match('/^\d{4}-(0[1-9]|1[0-2])$/', $bulan) ||
        (int) substr($bulan, 0, 4) < 1000 ||
        (int) substr($bulan, 0, 4) > 9998) {
        response(false, "Format bulan tidak valid.", [], 400);
    }

    $awal = $bulan . "-01";

    $akhir = (new DateTime($awal))
        ->modify("+1 month")
        ->format("Y-m-d");

    // Mengambil seluruh transaksi pembayaran
    $stmt = $pdo->prepare(
        "SELECT
            b.id,
            b.penyewa_id,
            p.nama_penyewa,
            k.nomor_kamar,
            b.bulan_tagihan,
            b.jumlah,
            b.metode_bayar,
            b.tanggal_bayar

         FROM pembayaran b

         JOIN penyewa p
            ON p.id = b.penyewa_id
            AND p.user_id = b.user_id

         JOIN kamar k
            ON k.id = p.kamar_id
            AND k.user_id = p.user_id

         WHERE b.user_id = ?
         AND b.tanggal_bayar >= ?
         AND b.tanggal_bayar < ?

         ORDER BY b.tanggal_bayar DESC, b.id DESC"
    );

    $stmt->execute([
        $userId,
        $awal,
        $akhir
    ]);

    $transaksi = $stmt->fetchAll();

    $total = 0;
    $metode = [];

    foreach ($transaksi as &$item) {
        $item["id"] = (int) $item["id"];

        $item["penyewa_id"] =
            (int) $item["penyewa_id"];

        $item["jumlah"] =
            (float) $item["jumlah"];

        $total += $item["jumlah"];

        $namaMetode = $item["metode_bayar"];

        if (!isset($metode[$namaMetode])) {
            $metode[$namaMetode] = [
                "metode_bayar" => $namaMetode,
                "jumlah_transaksi" => 0,
                "total" => 0
            ];
        }

        $metode[$namaMetode]["jumlah_transaksi"]++;

        $metode[$namaMetode]["total"] +=
            $item["jumlah"];
    }

    unset($item);

    response(true, "Rekap bulanan berhasil diambil.", [
        "bulan" => $bulan,
        "total_pemasukan" => round($total, 2),
        "jumlah_transaksi" => count($transaksi),
        "metode_pembayaran" => array_values($metode),
        "transaksi" => $transaksi
    ]);

} catch (PDOException $e) {
    response(false, "Gagal mengambil rekap bulanan.", [], 500);
}
