
<?php

require_once __DIR__ . "/../../config/helpers.php";

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    response(false, "Method tidak diizinkan.", [], 405);
}

try {
    require_once __DIR__ . "/../../config/database.php";

    $data = getInput();

    $identity = trim($data["identity"] ?? "");
    $password = $data["password"] ?? "";

    if ($identity === "" || $password === "") {
        response(false, "Lengkapi semua kolom.", [], 400);
    }

    // Mencari akun
    $stmt = $pdo->prepare(
        "SELECT id, password_hash, status_akun FROM users
         WHERE username = ? OR email = ?"
    );

    $stmt->execute([$identity, $identity]);

    $accounts = $stmt->fetchAll();

    if (count($accounts) !== 1) {
        response(false, "Email/username salah.", [], 401);
    }

    $user = $accounts[0];

    // Memeriksa password
    if (!verifyPassword($password, $user["password_hash"])) {
        response(false, "Password salah.", [], 401);
    }

    // Memeriksa status akun
    if ($user["status_akun"] === "pending") {
        response(
            false,
            "Akun Anda sedang menunggu persetujuan administrator.",
            [],
            403
        );
    }

    if ($user["status_akun"] === "rejected") {
        response(
            false,
            "Pendaftaran akun Anda ditolak oleh administrator.",
            [],
            403
        );
    }

    if ($user["status_akun"] !== "approved") {
        response(false, "Akun tidak aktif.", [], 403);
    }

    // Membuat token autentikasi
    $token = bin2hex(random_bytes(32));
    $tokenHash = hash("sha256", $token);

    $stmt = $pdo->prepare(
        "INSERT INTO auth_tokens
        (user_id, token_hash, expires_at)
        VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 7 DAY))"
    );

    $stmt->execute([
        $user["id"],
        $tokenHash
    ]);

    response(true, "Login berhasil.", [
        "token" => $token,
        "user_id" => (int) $user["id"]
    ]);

} catch (PDOException $e) {
    response(false, "Login gagal.", [], 500);
}
