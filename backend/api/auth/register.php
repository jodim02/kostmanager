
<?php

require_once __DIR__ . "/../../config/helpers.php";

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    response(false, "Method tidak diizinkan.", [], 405);
}

try {
    require_once __DIR__ . "/../../config/database.php";

    $data = getInput();

    $nama_lengkap = trim($data["nama_lengkap"] ?? "");
    $nama_kost = trim($data["nama_kost"] ?? "");
    $alamat_kost = trim($data["alamat_kost"] ?? "");
    $username = trim($data["username"] ?? "");
    $email = trim($data["email"] ?? "");
    $password = $data["password"] ?? "";

    // Validasi input
    if (
        $nama_lengkap === "" ||
        $nama_kost === "" ||
        $alamat_kost === "" ||
        $username === "" ||
        $email === "" ||
        $password === ""
    ) {
        response(false, "Lengkapi semua kolom.", [], 400);
    }

    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        response(false, "Alamat email tidak valid.", [], 400);
    }

    if (strlen($password) < 6) {
        response(false, "Password minimal 6 karakter.", [], 400);
    }

    // Memeriksa username dan email
    $stmt = $pdo->prepare(
        "SELECT id FROM users
         WHERE username = ? OR email = ?"
    );

    $stmt->execute([$username, $email]);

    if ($stmt->fetch()) {
        response(false, "Username atau email sudah dipakai.", [], 409);
    }

    // Hashing password
    $hash = passwordHash($password);

    // Menyimpan akun
    $stmt = $pdo->prepare(
        "INSERT INTO users
        (
            nama_lengkap,
            nama_kost,
            alamat_kost,
            username,
            email,
            password_hash,
            status_akun
        )
        VALUES (?, ?, ?, ?, ?, ?, 'pending')"
    );

    $stmt->execute([
        $nama_lengkap,
        $nama_kost,
        $alamat_kost,
        $username,
        $email,
        $hash
    ]);

    response(
        true,
        "Registrasi berhasil. Menunggu persetujuan administrator.",
        [],
        201
    );

} catch (PDOException $e) {
    if (($e->errorInfo[1] ?? 0) == 1062) {
        response(false, "Username atau email sudah dipakai.", [], 409);
    }

    response(false, "Registrasi gagal.", [], 500);
}
