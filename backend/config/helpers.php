
<?php
require_once __DIR__ . "/cors.php";
header("Content-Type: application/json; charset=utf-8");

// Respons API
function response($success, $message, $data = [], $status = 200)
{
    http_response_code($status);

    echo json_encode([
        "success" => $success,
        "message" => $message,
        "data" => $data
    ]);

    exit;
}

// Membaca input JSON dari Flutter
function getInput()
{
    $data = json_decode(
        file_get_contents("php://input"),
        true
    );

    if (!is_array($data)) {
        response(false, "Data JSON tidak valid.", [], 400);
    }

    return $data;
}

// Hashing password sesuai format Flutter
function passwordHash($password, $existing = null)
{
    $salt = $existing === null
        ? base64_encode(random_bytes(16))
        : explode(":", $existing)[0];

    $hash = hash_pbkdf2(
        "sha256",
        $password,
        base64_decode($salt),
        100000,
        32,
        true
    );

    return $salt . ":" . base64_encode($hash);
}

// Memeriksa password
function verifyPassword($password, $savedHash)
{
    return hash_equals(
        $savedHash,
        passwordHash($password, $savedHash)
    );
}
