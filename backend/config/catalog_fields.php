<?php
require_once __DIR__ . "/helpers.php";

// NULL berarti client lama tidak mengirim kolom; string kosong berarti hapus nilai.
function catalogOptionalText(array $data, string $key, int $max): ?string
{
    if (!array_key_exists($key, $data)) {
        return null;
    }
    if (!is_string($data[$key])) {
        response(false, "Data katalog tidak valid.", [], 400);
    }
    $value = trim($data[$key]);
    $length = function_exists("mb_strlen") ? mb_strlen($value, "UTF-8") : strlen($value);
    if ($length > $max) {
        response(false, "Kolom katalog melebihi batas karakter.", [], 400);
    }
    return $value;
}

function catalogRoomFields(array $data): array
{
    $foto = catalogOptionalText($data, "foto_url", 1000);
    $fasilitas = catalogOptionalText($data, "fasilitas", 500);
    $deskripsi = catalogOptionalText($data, "deskripsi", 2000);
    if ($foto !== null && $foto !== "") {
        $url = parse_url($foto);
        if (!filter_var($foto, FILTER_VALIDATE_URL) ||
            !$url || strtolower($url["scheme"] ?? "") !== "https" ||
            empty($url["host"]) || isset($url["user"]) || isset($url["pass"])) {
            response(false, "Gunakan URL foto HTTPS yang valid.", [], 400);
        }
    }
    return [$foto, $fasilitas, $deskripsi];
}

function catalogContact(array $data): ?string
{
    $nomor = catalogOptionalText($data, "kontak_kost", 25);
    if ($nomor === null || $nomor === "") {
        return $nomor;
    }
    if (!preg_match('/^\+?[0-9][0-9 ()-]*$/', $nomor)) {
        response(false, "Nomor WhatsApp kost tidak valid.", [], 400);
    }
    $nomor = preg_replace('/\D/', '', $nomor);
    if (substr($nomor, 0, 1) === "0") {
        $nomor = "62" . substr($nomor, 1);
    }
    if (!preg_match('/^[1-9][0-9]{7,14}$/', $nomor)) {
        response(false, "Nomor WhatsApp kost tidak valid.", [], 400);
    }
    return $nomor;
}
