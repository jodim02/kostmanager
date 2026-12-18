<?php

require_once __DIR__ . "/../../config/admin_auth.php";

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    response(false, "Method tidak diizinkan.", [], 405);
}

try {
    require_once __DIR__ . "/../../config/database.php";

    requireAdminAuth($pdo);

    $data = getInput();

    $userId = filter_var(
        $data["user_id"] ?? null,
        FILTER_VALIDATE_INT
    );

    $status = $data["status"] ?? "";

    if (
        $userId === false ||
        $userId < 1 ||
        !in_array($status, ["approved", "rejected"], true)
    ) {
        response(false, "Data konfirmasi tidak valid.", [], 400);
    }

    $stmt = $pdo->prepare(
        "UPDATE users
         SET status_akun = ?
         WHERE id = ?
         AND status_akun = 'pending'"
    );

    $stmt->execute([
        $status,
        $userId
    ]);

    if ($stmt->rowCount() !== 1) {
        response(
            false,
            "Pendaftar tidak ditemukan atau sudah dikonfirmasi.",
            [],
            409
        );
    }

    $message = $status === "approved"
        ? "Pendaftaran mitra berhasil disetujui."
        : "Pendaftaran mitra berhasil ditolak.";

    response(true, $message);

} catch (Throwable $e) {
    response(false, "Gagal mengonfirmasi pendaftaran.", [], 500);
}
