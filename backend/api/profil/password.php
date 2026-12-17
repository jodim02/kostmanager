
<?php

require_once __DIR__ . "/../../config/auth.php";

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    response(false, "Method tidak diizinkan.", [], 405);
}

try {
    require_once __DIR__ . "/../../config/database.php";

    $userId = requireAuth($pdo);
    $data = getInput();

    $passwordLama = $data["password_lama"] ?? "";
    $passwordBaru = $data["password_baru"] ?? "";

    if (!is_string($passwordLama) ||
        !is_string($passwordBaru) ||
        $passwordLama === "" ||
        $passwordBaru === "") {
        response(false, "Lengkapi semua kolom.", [], 400);
    }

    if (strlen($passwordBaru) < 8 ||
        strlen($passwordBaru) > 128) {
        response(
            false,
            "Password baru harus 8–128 karakter.",
            [],
            400
        );
    }

    if ($passwordLama === $passwordBaru) {
        response(
            false,
            "Password baru harus berbeda.",
            [],
            400
        );
    }

    $pdo->beginTransaction();

    // Mengambil password pengguna
    $stmt = $pdo->prepare(
        "SELECT password_hash FROM users
         WHERE id = ?
         FOR UPDATE"
    );

    $stmt->execute([$userId]);

    $user = $stmt->fetch();

    if (!$user) {
        $pdo->rollBack();
        response(false, "Pengguna tidak ditemukan.", [], 404);
    }

    // Memeriksa password lama
    if (!verifyPassword(
        $passwordLama,
        $user["password_hash"]
    )) {
        $pdo->rollBack();
        response(false, "Password lama salah.", [], 400);
    }

    // Membuat hash password baru
    $hashBaru = passwordHash($passwordBaru);

    $stmt = $pdo->prepare(
        "UPDATE users
         SET password_hash = ?
         WHERE id = ?"
    );

    $stmt->execute([$hashBaru, $userId]);

    // Menghapus seluruh sesi login pengguna
    $stmt = $pdo->prepare(
        "DELETE FROM auth_tokens
         WHERE user_id = ?"
    );

    $stmt->execute([$userId]);

    $pdo->commit();

    response(
        true,
        "Password berhasil diubah. Silakan login kembali."
    );

} catch (PDOException $e) {
    if (isset($pdo) && $pdo->inTransaction()) {
        $pdo->rollBack();
    }

    response(false, "Gagal mengganti password.", [], 500);
}
