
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
            id,
            nama_lengkap,
            nama_kost,
            alamat_kost,
            kontak_kost,
            username,
            email,
            created_at
         FROM users
         WHERE id = ?"
    );

    $stmt->execute([$userId]);

    $user = $stmt->fetch();

    if (!$user) {
        response(false, "Pengguna tidak ditemukan.", [], 404);
    }

    $user["id"] = (int) $user["id"];

    response(true, "Profil berhasil diambil.", [
        "user" => $user
    ]);

} catch (PDOException $e) {
    response(false, "Gagal mengambil profil.", [], 500);
}
