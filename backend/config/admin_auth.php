<?php

require_once __DIR__ . "/helpers.php";

function getAdminToken(): string {
    $header = $_SERVER["HTTP_AUTHORIZATION"]
        ?? $_SERVER["REDIRECT_HTTP_AUTHORIZATION"]
        ?? "";

    if (trim($header) === "" && function_exists("getallheaders")) {
        foreach (getallheaders() as $name => $value) {
            if (strtolower($name) === "authorization") {
                $header = $value;
                break;
            }
        }
    }

    if (!preg_match(
        '/^Bearer\s+(adm_[a-f0-9]{64})$/i',
        trim($header),
        $matches
    )) {
        response(false, "Akses admin tidak diizinkan.", [], 401);
    }

    return $matches[1];
}
function requireAdminAuth(PDO $pdo): int {
    $token = getAdminToken();
    $tokenHash = hash("sha256", $token);

    $stmt = $pdo->prepare(
        "SELECT admin_id
         FROM admin_tokens
         WHERE token_hash = ?
         AND expires_at > NOW()"
    );

    $stmt->execute([$tokenHash]);

    $session = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$session) {
        response(false, "Sesi admin tidak valid atau kedaluwarsa.", [], 401);
    }

    return (int) $session["admin_id"];
}