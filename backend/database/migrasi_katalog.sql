-- Jalankan SEKALI setelah backup database aktif.
-- Contoh MySQL 8.0; pastikan users sudah mempunyai alamat_kost dan status_akun.
USE kostmanager_online;

ALTER TABLE kamar
  ADD COLUMN foto_url VARCHAR(1000) NULL,
  ADD COLUMN fasilitas VARCHAR(500) NULL,
  ADD COLUMN deskripsi TEXT NULL;

ALTER TABLE users
  ADD COLUMN kontak_kost VARCHAR(25) NULL;

-- Data lama tidak dihapus atau diganti.
