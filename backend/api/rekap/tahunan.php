
<?php

require_once __DIR__ . "/../../config/auth.php";

date_default_timezone_set("Asia/Makassar");

if ($_SERVER["REQUEST_METHOD"] !== "GET") {
    response(false, "Method tidak diizinkan.", [], 405);
}

try {
    require_once __DIR__ . "/../../config/database.php";

    $userId = requireAuth($pdo);

    $tahun = filter_var(
        $_GET["tahun"] ?? date("Y"),
        FILTER_VALIDATE_INT
    );

    if ($tahun < 1000 || $tahun > 9998) {
        response(false, "Tahun tidak valid.", [], 400);
    }

    $awal = $tahun . "-01-01";
    $akhir = ($tahun + 1) . "-01-01";

    // Menghitung pemasukan setiap bulan
    $stmt = $pdo->prepare(
        "SELECT
            MONTH(tanggal_bayar) AS bulan,
            COUNT(*) AS jumlah_transaksi,
            SUM(jumlah) AS total

         FROM pembayaran

         WHERE user_id = ?
         AND tanggal_bayar >= ?
         AND tanggal_bayar < ?

         GROUP BY MONTH(tanggal_bayar)

         ORDER BY bulan ASC"
    );

    $stmt->execute([
        $userId,
        $awal,
        $akhir
    ]);

    $rows = $stmt->fetchAll();

    $namaBulan = [
        "Januari",
        "Februari",
        "Maret",
        "April",
        "Mei",
        "Juni",
        "Juli",
        "Agustus",
        "September",
        "Oktober",
        "November",
        "Desember"
    ];

    $bulanan = [];

    // Menyiapkan seluruh bulan
    for ($i = 1; $i <= 12; $i++) {
        $bulanan[$i] = [
            "bulan" => $i,
            "nama_bulan" => $namaBulan[$i - 1],
            "jumlah_transaksi" => 0,
            "total" => 0
        ];
    }

    $totalTahunan = 0;
    $jumlahTransaksi = 0;

    foreach ($rows as $row) {
        $bulan = (int) $row["bulan"];

        $bulanan[$bulan]["total"] =
            (float) $row["total"];

        $bulanan[$bulan]["jumlah_transaksi"] =
            (int) $row["jumlah_transaksi"];

        $totalTahunan += (float) $row["total"];

        $jumlahTransaksi +=
            (int) $row["jumlah_transaksi"];
    }

    response(true, "Rekap tahunan berhasil diambil.", [
        "tahun" => $tahun,
        "total_pemasukan" => round($totalTahunan, 2),
        "jumlah_transaksi" => $jumlahTransaksi,
        "bulanan" => array_values($bulanan)
    ]);

} catch (PDOException $e) {
    response(false, "Gagal mengambil rekap tahunan.", [], 500);
}
