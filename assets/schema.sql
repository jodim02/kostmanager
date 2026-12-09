CREATE TABLE users (
  id INTEGER PRIMARY KEY,
  nama_lengkap TEXT NOT NULL,
  nama_kost TEXT NOT NULL,
  username TEXT NOT NULL COLLATE NOCASE UNIQUE,
  email TEXT NOT NULL COLLATE NOCASE UNIQUE,
  password_hash TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE kamar (
  id INTEGER PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id),
  nomor_kamar TEXT NOT NULL COLLATE NOCASE,
  tipe_kamar TEXT NOT NULL,
  harga_sewa REAL NOT NULL CHECK(harga_sewa > 0),
  status TEXT NOT NULL CHECK(status IN ('Kosong','Terisi')),
  UNIQUE(user_id, nomor_kamar),
  UNIQUE(user_id, id)
);
CREATE TABLE penyewa (
  id INTEGER PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id),
  kamar_id INTEGER NOT NULL,
  nama_penyewa TEXT NOT NULL,
  no_hp TEXT NOT NULL,
  tanggal_masuk TEXT NOT NULL,
  tanggal_jatuh_tempo INTEGER NOT NULL CHECK(tanggal_jatuh_tempo BETWEEN 1 AND 31),
  tanggal_keluar TEXT,
  UNIQUE(user_id, id),
  FOREIGN KEY(user_id,kamar_id) REFERENCES kamar(user_id,id)
);
CREATE UNIQUE INDEX satu_penghuni_aktif ON penyewa(kamar_id) WHERE tanggal_keluar IS NULL;
CREATE TABLE pembayaran (
  id INTEGER PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id),
  penyewa_id INTEGER NOT NULL,
  bulan_tagihan TEXT NOT NULL,
  jumlah REAL NOT NULL CHECK(jumlah > 0),
  metode_bayar TEXT NOT NULL,
  tanggal_bayar TEXT NOT NULL,
  FOREIGN KEY(user_id,penyewa_id) REFERENCES penyewa(user_id,id),
  UNIQUE(penyewa_id,bulan_tagihan)
);
