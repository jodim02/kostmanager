<?php

require_once __DIR__ . "/../../config/helpers.php";

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    response(false, "Method tidak diizinkan.", [], 405);
}

try {
    require_once __DIR__ . "/../../config/database.php";

    $data = getInput();

    $identity = $data["identity"] ?? "";
    $password = $data["password"] ?? "";

    if (
        !is_string($identity) ||
        !is_string($password) ||
        trim($identity) === "" ||
        $password === ""
    ) {
        response(false, "Lengkapi semua kolom.", [], 400);
    }

    $identity = trim($identity);

    // Mencari akun administrator
    $stmt = $pdo->prepare(
        "SELECT id, nama_lengkap, username, email, password_hash
         FROM admins
         WHERE username = ? OR email = ?
         LIMIT 1"
    );

    $stmt->execute([
        $identity,
        $identity
    ]);

    $admin = $stmt->fetch(PDO::FETCH_ASSOC);

    // Memeriksa kredensial administrator
    if (!$admin || !password_verify(
        $password,
        $admin["password_hash"]
    )) {
        response(false, "Username, email, atau password salah.", [], 401);
    }

    // Membuat token khusus administrator
    $token = "adm_" . bin2hex(random_bytes(32));
    $tokenHash = hash("sha256", $token);

    $stmt = $pdo->prepare(
        "INSERT INTO admin_tokens
         (admin_id, token_hash, expires_at)
         VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 8 HOUR))"
    );

    $stmt->execute([
        $admin["id"],
        $tokenHash
    ]);

    unset($admin["password_hash"]);

    $admin["id"] = (int) $admin["id"];

    response(true, "Login admin berhasil.", [
        "token" => $token,
        "admin" => $admin
    ]);

} catch (Throwable $e) {
    response(false, "Terjadi kesalahan server.", [], 500);
}