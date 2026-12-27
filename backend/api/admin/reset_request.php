<?php
require_once __DIR__ . "/../../config/helpers.php";
header("Cache-Control: no-store");
if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    response(false, "Method tidak diizinkan.", [], 405);
}
try {
    require_once __DIR__ . "/../../config/database.php";
    $data = getInput();
    $identity = $data["identity"] ?? "";
    if (!is_string($identity) || trim($identity) === "" || strlen(trim($identity)) > 255) {
        response(false, "Masukkan username atau email yang valid.", [], 400);
    }
    $identity = trim($identity);
    $pdo->beginTransaction();
    // Kunci akun terlebih dahulu agar permintaan bersamaan tidak menduplikasi data.
    $stmt = $pdo->prepare(
        "SELECT id, password_hash FROM users
         WHERE (username = ? OR email = ?) AND status_akun = 'approved'
         FOR UPDATE"
    );
    $stmt->execute([$identity, $identity]);
    $accounts = $stmt->fetchAll();
    if (count($accounts) === 1) {
        $user = $accounts[0];
        $version = hash("sha256", $user["password_hash"]);
        $stmt = $pdo->prepare(
            "SELECT status, credential_version,
               requested_at > DATE_SUB(NOW(), INTERVAL 5 MINUTE) AS recent,
               requested_at > DATE_SUB(NOW(), INTERVAL 24 HOUR) AS pending_valid,
               expires_at > NOW() AS code_valid
             FROM password_reset_requests WHERE user_id = ? FOR UPDATE"
        );
        $stmt->execute([$user["id"]]);
        $old = $stmt->fetch();
        // Jangan menimpa permintaan aktif atau kode yang sudah diberikan admin.
        $keep = $old && hash_equals($old["credential_version"], $version) &&
            ((int)$old["recent"] === 1 ||
            ($old["status"] === "pending" && (int)$old["pending_valid"] === 1) ||
            ($old["status"] === "issued" && (int)$old["code_valid"] === 1));
        if (!$keep) {
            if ($old) {
                $stmt = $pdo->prepare(
                    "UPDATE password_reset_requests SET request_key = ?, status = 'pending',
                        credential_version = ?, requested_at = NOW(), decided_at = NULL,
                        decided_by = NULL, code_hash = NULL, expires_at = NULL, used_at = NULL
                     WHERE user_id = ?"
                );
                $stmt->execute([bin2hex(random_bytes(16)), $version, $user["id"]]);
            } else {
                $stmt = $pdo->prepare(
                    "INSERT INTO password_reset_requests (user_id, request_key, credential_version)
                     VALUES (?, ?, ?)"
                );
                $stmt->execute([$user["id"], bin2hex(random_bytes(16)), $version]);
            }
        }
    }
    $pdo->commit();
    // Respons identik untuk akun ada/tidak ada, pending, rejected, maupun permintaan berulang.
    response(true, "Jika akun terdaftar dan aktif, permintaan reset akan diterima. Hubungi administrator melalui jalur komunikasi yang telah dikenal.");
} catch (Throwable $e) {
    if (isset($pdo) && $pdo->inTransaction()) $pdo->rollBack();
    response(false, "Permintaan reset belum dapat diproses.", [], 500);
}
