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
    $action = $data["action"] ?? "";
    if (!$id || $id < 1 || !in_array($action, ["disable", "enable"], true)) {
        response(false, "Data perubahan status tidak valid.", [], 400);
    }
    // Pending/rejected tetap ditangani fitur konfirmasi pendaftar yang sudah ada.
    $old = $action === "disable" ? "approved" : "suspended";
    $new = $action === "disable" ? "suspended" : "approved";

    $pdo->beginTransaction();
    $stmt = $pdo->prepare("SELECT status_akun FROM users WHERE id = ? FOR UPDATE");
    $stmt->execute([$id]);
    $status = $stmt->fetchColumn();
    if ($status !== $old) {
        $pdo->rollBack();
        response(false, "Status mitra sudah berubah atau tindakan tidak diizinkan. Muat ulang.", [], 409);
    }
    $stmt = $pdo->prepare("UPDATE users SET status_akun = ? WHERE id = ? AND status_akun = ?");
    $stmt->execute([$new, $id, $old]);
    // Baca kembali status: jangan lanjut jika konfigurasi MySQL tidak menerima suspended.
    $stmt = $pdo->prepare("SELECT status_akun FROM users WHERE id = ?");
    $stmt->execute([$id]);
    if ($stmt->fetchColumn() !== $new) {
        $pdo->rollBack();
        response(false, "Migrasi status akun belum sesuai.", [], 409);
    }
    // Cabut sesi lama pada kedua transisi; reaktivasi memerlukan login baru.
    $stmt = $pdo->prepare("DELETE FROM auth_tokens WHERE user_id = ?");
    $stmt->execute([$id]);

    // Fitur reset sandi dari tahap sebelumnya: kode atau pengajuan lama tidak boleh hidup kembali.
    $stmt = $pdo->prepare(
        "UPDATE password_reset_requests
         SET status = 'rejected', decided_at = NOW(), decided_by = ?, code_hash = NULL, expires_at = NULL
         WHERE user_id = ? AND status IN ('pending','issued')"
    );
    $stmt->execute([$adminId, $id]);
    $pdo->commit();
    response(true, $action === "disable"
        ? "Akun mitra dinonaktifkan. Data tetap tersimpan."
        : "Akun mitra diaktifkan kembali.", ["status_akun" => $new]);
} catch (Throwable $e) {
    if (isset($pdo) && $pdo->inTransaction()) $pdo->rollBack();
    response(false, "Gagal memperbarui status mitra. Periksa migrasi database.", [], 500);
}
