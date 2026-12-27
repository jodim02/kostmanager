<?php
require_once __DIR__ . "/../../config/helpers.php";
header("Cache-Control: no-store");
if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    response(false, "Method tidak diizinkan.", [], 405);
}
try {
    require_once __DIR__ . "/../../config/database.php";
    $data = getInput();
    $code = $data["code"] ?? "";
    $password = $data["password_baru"] ?? "";
    $confirm = $data["konfirmasi_sandi"] ?? "";
    if (!is_string($code) || !is_string($password) || !is_string($confirm)) {
        response(false, "Data reset tidak valid.", [], 400);
    }
    $code = strtoupper(trim($code));
    if (!preg_match('/^[A-F0-9]{32}$/D', $code)) {
        response(false, "Kode reset tidak valid atau sudah kedaluwarsa.", [], 400);
    }
    if (strlen($password) < 8 || strlen($password) > 128 || trim($password) === "") {
        response(false, "Kata sandi baru harus 8–128 karakter.", [], 400);
    }
    if ($password !== $confirm) {
        response(false, "Konfirmasi kata sandi tidak sama.", [], 400);
    }
    $codeHash = hash("sha256", $code);
    $stmt = $pdo->prepare("SELECT user_id FROM password_reset_requests WHERE code_hash = ?");
    $stmt->execute([$codeHash]);
    $id = $stmt->fetchColumn();
    if (!$id) response(false, "Kode reset tidak valid atau sudah kedaluwarsa.", [], 400);
    $pdo->beginTransaction();
    // Urutan penguncian sama seperti endpoint lain: users, kemudian reset.
    $stmt = $pdo->prepare("SELECT password_hash, status_akun FROM users WHERE id = ? FOR UPDATE");
    $stmt->execute([$id]);
    $user = $stmt->fetch();
    $stmt = $pdo->prepare(
        "SELECT credential_version FROM password_reset_requests
         WHERE user_id = ? AND code_hash = ? AND status = 'issued' AND expires_at > NOW()
         FOR UPDATE"
    );
    $stmt->execute([$id, $codeHash]);
    $request = $stmt->fetch();
    if (!$user || !$request || $user["status_akun"] !== "approved" ||
        !hash_equals($request["credential_version"], hash("sha256", $user["password_hash"]))) {
        $pdo->rollBack();
        response(false, "Kode reset tidak valid atau sudah kedaluwarsa.", [], 400);
    }
    if (verifyPassword($password, $user["password_hash"])) {
        $pdo->rollBack();
        response(false, "Gunakan kata sandi yang berbeda dari sebelumnya.", [], 400);
    }
    $stmt = $pdo->prepare("UPDATE users SET password_hash = ? WHERE id = ?");
    $stmt->execute([passwordHash($password), $id]);
    $stmt = $pdo->prepare(
        "UPDATE password_reset_requests SET status = 'used', code_hash = NULL,
         expires_at = NULL, used_at = NOW() WHERE user_id = ?"
    );
    $stmt->execute([$id]);
    $stmt = $pdo->prepare("DELETE FROM auth_tokens WHERE user_id = ?");
    $stmt->execute([$id]);
    $pdo->commit();
    response(true, "Kata sandi berhasil diperbarui. Silakan login kembali.");
} catch (Throwable $e) {
    if (isset($pdo) && $pdo->inTransaction()) $pdo->rollBack();
    response(false, "Gagal memperbarui kata sandi.", [], 500);
}
