
<?php

require_once __DIR__ . "/helpers.php";

// Mengambil token dari header Authorization
function getToken()
{
    $headers = function_exists("getallheaders")
        ? array_change_key_case(getallheaders(), CASE_LOWER)
        : [];

    $header = $_SERVER["HTTP_AUTHORIZATION"]
        ?? $_SERVER["REDIRECT_HTTP_AUTHORIZATION"]
        ?? $headers["authorization"]
        ?? "";

    if (!preg_match('/^Bearer\s+([a-f0-9]{64})$/i', trim($header), $matches)) {
        response(false, "Silakan masuk kembali.", [], 401);
    }

    return $matches[1];
}

// Memeriksa token dan mendapatkan user ID
function requireAuth($pdo)
{
    $token = getToken();
    $tokenHash = hash("sha256", $token);

    $stmt = $pdo->prepare(
        "SELECT user_id FROM auth_tokens
         WHERE token_hash = ?
         AND expires_at > NOW()"
    );

    $stmt->execute([$tokenHash]);

    $session = $stmt->fetch();

    if (!$session) {
        response(false, "Sesi login tidak valid atau sudah berakhir.", [], 401);
    }

    return (int) $session["user_id"];
}
