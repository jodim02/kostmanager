-- Jalankan pada database KostManager yang sudah digunakan, bukan impor schema.sql lama.
CREATE TABLE IF NOT EXISTS password_reset_requests (
    user_id INT NOT NULL,
    request_key CHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    status ENUM('pending','issued','rejected','used') NOT NULL DEFAULT 'pending',
    credential_version CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    requested_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    decided_at DATETIME NULL,
    decided_by INT NULL,
    code_hash CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL,
    expires_at DATETIME NULL,
    used_at DATETIME NULL,
    PRIMARY KEY (user_id),
    UNIQUE KEY uq_reset_request (request_key),
    UNIQUE KEY uq_reset_code (code_hash),
    KEY idx_reset_status (status, requested_at),
    CONSTRAINT fk_reset_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
