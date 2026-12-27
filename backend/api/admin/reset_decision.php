<?php
require_once __DIR__ . "/../../config/admin_auth.php";
header("Cache-Control: no-store");
if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    response(false, "Method tidak diizinkan.", [], 405);
}
try {
    require_once __DIR__ . "/../../config/database.php";
    $adminId = requireAdminAuth($pdo);
    $data = getInput();
    $id = filter_var($data["user_id"] ?? null, FILTER_VALIDATE_INT);
    $key = $data["request_key"] ?? "";
    $action = $data["action"] ?? "";
    if (!$id || $id < 1 || !is_string($key) || !preg_match('/^[a-f0-9]{32}$/D', $key)
        || !in_array($action, ["approve", "reject"], true)) {
        response(false, "Permintaan tidak valid.", [], 400);
    }
    if ($action === "approve" && ($data["identity_verified"] ?? false) !== true) {
        response(false, "Verifikasi identitas pemilik terlebih dahulu.", [], 400);
    }
    $pdo->beginTransaction();
    $stmt = $pdo->prepare("SELECT password_hash, status_akun FROM users WHERE id = ? FOR UPDATE");
    $stmt->execute([$id]);
    $user = $stmt->fetch();
    $stmt = $pdo->prepare(
        "SELECT status, credential_version,
            requested_at > DATE_SUB(NOW(), INTERVAL 24 HOUR) AS pending_valid,
            expires_at > NOW() AS code_valid
         FROM password_reset_requests WHERE user_id = ? AND request_key = ? FOR UPDATE"
    );
    $stmt->execute([$id, $key]);
    $request = $stmt->fetch();
    if (!$user || !$request || $user["status_akun"] !== "approved" ||
        !hash_equals($request["credential_version"], hash("sha256", $user["password_hash"])) ||
        !(($request["status"] === "pending" && (int)$request["pending_valid"] === 1) ||
          ($action === "reject" && $request["status"] === "issued" && (int)$request["code_valid"] === 1))) {
        $pdo->rollBack();
        response(false, "Permintaan sudah berubah atau kedaluwarsa. Muat ulang daftar.", [], 409);
    }
    if ($action === "reject") {
        $stmt = $pdo->prepare(
            "UPDATE password_reset_requests
             SET status = 'rejected', decided_at = NOW(), decided_by = ?, code_hash = NULL, expires_at = NULL
             WHERE user_id = ? AND request_key = ?"
        );
        $stmt->execute([$adminId, $id, $key]);
        $pdo->commit();
        response(true, "Permintaan ditolak atau kode dibatalkan.");
    }
    // Kode acak 128-bit; hanya hash yang disimpan, kode asli dikembalikan sekali.
    $code = strtoupper(bin2hex(random_bytes(16)));
    $stmt = $pdo->prepare(
        "UPDATE password_reset_requests SET status = 'issued', decided_at = NOW(), decided_by = ?,
              code_hash = ?, expires_at = DATE_ADD(NOW(), INTERVAL 15 MINUTE)
         WHERE user_id = ? AND request_key = ?"
    );
    $stmt->execute([$adminId, hash("sha256", $code), $id, $key]);
    $pdo->commit();
    response(true, "Kode reset berhasil dibuat.", ["code" => $code, "expires_in_minutes" => 15]);
} catch (Throwable $e) {
    if (isset($pdo) && $pdo->inTransaction()) $pdo->rollBack();
    response(false, "Gagal memproses keputusan reset.", [], 500);
}
