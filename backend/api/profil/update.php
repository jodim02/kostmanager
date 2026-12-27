
<?php

require_once __DIR__ . "/../../config/auth.php";
require_once __DIR__ . "/../../config/catalog_fields.php";

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    response(false, "Method tidak diizinkan.", [], 405);
}

try {
    require_once __DIR__ . "/../../config/database.php";

    $userId = requireAuth($pdo);
    $data = getInput();
    $kontak = catalogContact($data);

    $fields = [
        "nama_lengkap" => 150,
        "nama_kost" => 150,
        "alamat_kost" => 500,
        "username" => 100,
        "email" => 255
    ];

    foreach ($fields as $field => $max) {
        if (!isset($data[$field]) ||
            !is_string($data[$field]) ||
            trim($data[$field]) === "" ||
            strlen(trim($data[$field])) > $max) {
            response(false, "Data profil tidak valid.", [], 400);
        }
    }

    $nama = trim($data["nama_lengkap"]);
    $kost = trim($data["nama_kost"]);
    $alamat_kost = trim($data["alamat_kost"] ?? "");
    $username = trim($data["username"]);
    $email = trim($data["email"]);

    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        response(false, "Format email tidak valid.", [], 400);
    }

    // Mencegah benturan identitas login
    $stmt = $pdo->prepare(
        "SELECT id FROM users
         WHERE (
            username = ? OR email = ?
            OR username = ? OR email = ?
         )
         AND id != ?"
    );

    $stmt->execute([
        $username,
        $username,
        $email,
        $email,
        $userId
    ]);

    if ($stmt->fetch()) {
        response(
            false,
            "Username atau email sudah digunakan.",
            [],
            409
        );
    }

    // Memperbarui profil pengguna
    $stmt = $pdo->prepare(
        "UPDATE users
         SET nama_lengkap = ?,
             nama_kost = ?,
             alamat_kost = ?,
             kontak_kost = COALESCE(?, kontak_kost),
             username = ?,
             email = ?
         WHERE id = ?"
    );

    $stmt->execute([
        $nama,
        $kost,
        $alamat_kost,
        $kontak,
        $username,
        $email,
        $userId
    ]);

    response(true, "Profil berhasil diperbarui.");

} catch (PDOException $e) {
    if (($e->errorInfo[1] ?? 0) == 1062) {
        response(
            false,
            "Username atau email sudah digunakan.",
            [],
            409
        );
    }

    response(false, "Gagal memperbarui profil.", [], 500);
}
