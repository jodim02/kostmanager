<?php

$host = "127.0.0.1";
$port = "3306";
$dbname = "kostmanager_online";
$username = "YOUR_DB_USERNAME";
$password = "YOUR_DB_PASSWORD";

$pdo = new PDO(
    "mysql:host=$host;port=$port;dbname=$dbname;charset=utf8mb4",
    $username,
    $password,
    [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false
    ]
);