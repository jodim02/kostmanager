
<?php

$allowedOrigins = [
    "http://localhost:8080",
    "http://127.0.0.1:8080"
];

$origin = $_SERVER["HTTP_ORIGIN"] ?? "";

if (in_array($origin, $allowedOrigins, true)) {
    header("Access-Control-Allow-Origin: " . $origin);
    header("Vary: Origin");
}

header("Access-Control-Allow-Methods: GET, POST, OPTIONS");

header(
    "Access-Control-Allow-Headers: Content-Type, Authorization, Accept"
);

// Menangani preflight request
if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") {
    if (!in_array($origin, $allowedOrigins, true)) {
        http_response_code(403);
        exit;
    }

    http_response_code(204);
    exit;
}
