-- Jalankan setelah USE kostmanager_online dan backup database terbaru.
-- Menambahkan status suspended tanpa mengganti nilai lama atau default kolom.
-- Guard sengaja berhenti pada struktur yang tidak dikenal.
SET @km_type = NULL, @km_nullable = NULL, @km_default = NULL,
    @km_charset = NULL, @km_collation = NULL, @km_extra = NULL,
    @km_comment = NULL;
SELECT COLUMN_TYPE, IS_NULLABLE, COLUMN_DEFAULT, CHARACTER_SET_NAME,
       COLLATION_NAME, EXTRA, COLUMN_COMMENT
INTO @km_type, @km_nullable, @km_default, @km_charset,
     @km_collation, @km_extra, @km_comment
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'users' AND COLUMN_NAME = 'status_akun';

SET @km_sql = CASE
    WHEN @km_type LIKE 'enum(%' AND LOCATE('''suspended''', @km_type) > 0
      THEN 'SELECT ''OK: suspended sudah tersedia.'' AS hasil'
    WHEN @km_type IN (
        'enum(''pending'',''approved'',''rejected'')',
        'enum(''pending'',''rejected'',''approved'')',
        'enum(''approved'',''pending'',''rejected'')',
        'enum(''approved'',''rejected'',''pending'')',
        'enum(''rejected'',''pending'',''approved'')',
        'enum(''rejected'',''approved'',''pending'')'
      )
      AND @km_extra = '' AND @km_comment = ''
      AND @km_charset IS NOT NULL AND @km_collation IS NOT NULL
      AND (@km_default IS NULL OR @km_default IN ('pending','approved','rejected'))
      THEN CONCAT(
        'ALTER TABLE users MODIFY COLUMN status_akun ', LEFT(@km_type, CHAR_LENGTH(@km_type) - 1), ',''suspended'')',
        ' CHARACTER SET ', @km_charset, ' COLLATE ', @km_collation,
        IF(@km_nullable = 'YES',' NULL',' NOT NULL'),
        CASE WHEN @km_default IS NOT NULL THEN CONCAT(' DEFAULT ', QUOTE(@km_default))
             WHEN @km_nullable = 'YES' THEN ' DEFAULT NULL'
             ELSE '' END
      )
    ELSE 'SELECT ''STOP: tipe status_akun berbeda. Periksa SHOW CREATE TABLE users; jangan ubah paksa.'' AS hasil'
END;
PREPARE km_stmt FROM @km_sql;
EXECUTE km_stmt;
DEALLOCATE PREPARE km_stmt;
SHOW COLUMNS FROM users LIKE 'status_akun';
