import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'password.dart';

typedef RowData = Map<String, dynamic>;

class DataError implements Exception {
  final String message;
  final int status;
  DataError(this.message, [this.status = 0]);
  @override
  String toString() => message;
}

class KostDatabase {
  int? _userId;
  Future<Database>? _opening;
  Future<Database> get database => _opening ??= _open();
  Future<Database> _open() async {
    try {
      if (kIsWeb) databaseFactory = databaseFactoryFfiWeb;
      return await openDatabase(
        kIsWeb
            ? 'kostmanager.db'
            : '${await getDatabasesPath()}/kostmanager.db',
        version: 1,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) async {
          final schema = await rootBundle.loadString('assets/schema.sql');
          for (final sql
              in schema
                  .split(';')
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty)) {
            await db.execute(sql);
          }
        },
      );
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  Future<RowData> call(String action, [RowData args = const {}]) async {
    final db = await database;
    String value(String key) {
      final s = args[key]?.toString() ?? '';
      if (s.trim().isEmpty) throw DataError('Lengkapi kolom $key.');
      return s.trim();
    }

    RowData fields(List<String> names) => {for (final k in names) k: value(k)};
    RowData identity() {
      final account = fields([
        'nama_lengkap',
        'nama_kost',
        'alamat_kost',
        'username',
        'email',
      ]);
      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(account['email']))
        throw DataError('Alamat email tidak valid.');
      return account;
    }

    double amount(String k) {
      final n = double.tryParse(value(k));
      if (n == null || !n.isFinite || n <= 0)
        throw DataError('Nominal harus lebih dari nol.');
      return n;
    }

    try {
      if (action == 'register') {
        final data = identity();
        data['password_hash'] = await passwordHash(args['password'] as String);
        await db.insert('users', data);
        return {};
      }
      if (action == 'login') {
        final identity = value('identity');

        final rows = await db.query(
          'users',
          columns: ['id', 'password_hash'],
          where: 'username = ? OR email = ?',
          whereArgs: [identity, identity],
        );

        if (rows.length != 1) {
          throw DataError('Email/username salah.');
        }

        final account = rows.single;
        final savedHash = account['password_hash'] as String;
        final inputHash = await passwordHash(
          args['password'] as String,
          savedHash,
        );

        if (inputHash != savedHash) {
          throw DataError('Password salah.');
        }

        _userId = account['id'] as int;
        return {};
      }
      if (action == 'logout') {
        _userId = null;
        return {};
      }
      final uid = _userId;
      if (uid == null) throw DataError('Silakan masuk kembali.', 401);
      final id = args['id'];
      final month =
          args['month'] ?? DateTime.now().toIso8601String().substring(0, 7);
      return await db.transaction<RowData>((tx) async {
        const own = 'user_id=? AND id=?';
        final key = [uid, id];
        Future<RowData> owned(String table, Object? recordId) async {
          final rows = await tx.query(
            table,
            where: own,
            whereArgs: [uid, recordId],
          );
          if (rows.isEmpty) throw DataError('Data tidak ditemukan.');
          return rows.single;
        }

        switch (action) {
          case 'rekap_pemasukan':
            final dari = value('dari');
            final sampai = value('sampai');
            final formatBulan = RegExp(r'^\d{4}-(0[1-9]|1[0-2])$');

            if (!formatBulan.hasMatch(dari) || !formatBulan.hasMatch(sampai)) {
              throw DataError('Pilih bulan dan tahun yang valid.');
            }

            if (dari.compareTo(sampai) > 0) {
              throw DataError(
                'Bulan akhir harus sama atau setelah bulan awal.',
              );
            }

            final hasil = await tx.rawQuery(
              '''
    SELECT
      substr(tanggal_bayar, 1, 7) AS bulan,
      COUNT(*) AS jumlah_transaksi,
      SUM(jumlah) AS pemasukan
    FROM pembayaran
    WHERE user_id = ?
      AND tanggal_bayar >= ?
      AND tanggal_bayar < date(?, '+1 month')
    GROUP BY substr(tanggal_bayar, 1, 7)
    ORDER BY bulan
    ''',
              [uid, '$dari-01', '$sampai-01'],
            );

            return {'rekap': hasil};
          case 'state':
            return {
              'user': (await tx.query(
                'users',
                columns: [
                  'id',
                  'nama_lengkap',
                  'nama_kost',
                  'username',
                  'email',
                  'created_at',
                ],
                where: 'id=?',
                whereArgs: [uid],
              )).single,
              'rooms': await tx.query(
                'kamar',
                where: 'user_id=?',
                whereArgs: [uid],
                orderBy: 'nomor_kamar',
              ),
              'tenants': await tx.rawQuery(
                '''
                SELECT p.id,p.nama_penyewa,p.no_hp,p.tanggal_masuk,p.tanggal_jatuh_tempo,
                       k.id AS kamar_id,k.nomor_kamar,k.harga_sewa,
                       b.id AS pembayaran_id,b.jumlah,b.tanggal_bayar,b.metode_bayar
                FROM penyewa p JOIN kamar k ON k.id=p.kamar_id
                LEFT JOIN pembayaran b ON b.penyewa_id=p.id AND b.bulan_tagihan=?
                WHERE p.user_id=? AND p.tanggal_keluar IS NULL ORDER BY k.nomor_kamar
              ''',
                [month, uid],
              ),
            };
          case 'room':
          case 'status':
            final data = fields(['status']);
            if (action == 'room')
              data.addAll({
                ...fields(['nomor_kamar', 'tipe_kamar']),
                'harga_sewa': amount('harga_sewa'),
              });
            if (id == null) {
              await tx.insert('kamar', {'user_id': uid, ...data});
            } else {
              await owned('kamar', id);
              final active = await tx.query(
                'penyewa',
                columns: ['id'],
                where: 'user_id=? AND kamar_id=? AND tanggal_keluar IS NULL',
                whereArgs: key,
              );
              if (data['status'] == 'Kosong' && active.isNotEmpty)
                throw DataError('Checkout penyewa terlebih dahulu.');
              await tx.update('kamar', data, where: own, whereArgs: key);
            }
            break;
          case 'delete_room':
            await tx.delete('kamar', where: own, whereArgs: key);
            break;
          case 'tenant':
            final data = fields(['nama_penyewa', 'no_hp']);
            if (id == null) {
              final room = await owned('kamar', value('kamar_id'));
              if (room['status'] != 'Kosong')
                throw DataError('Kamar sudah terisi.');
              final date = value('tanggal_masuk');
              await tx.insert('penyewa', {
                ...data,
                'user_id': uid,
                'kamar_id': room['id'],
                'tanggal_masuk': date,
                'tanggal_jatuh_tempo': DateTime.parse(date).day,
              });
              await tx.update(
                'kamar',
                {'status': 'Terisi'},
                where: own,
                whereArgs: [uid, room['id']],
              );
            } else {
              final day = int.tryParse(value('tanggal_jatuh_tempo')) ?? 0;
              if (day < 1 || day > 31)
                throw DataError('Tanggal jatuh tempo harus 1–31.');
              await tx.update(
                'penyewa',
                {...data, 'tanggal_jatuh_tempo': day},
                where: '$own AND tanggal_keluar IS NULL',
                whereArgs: key,
              );
            }
            break;
          case 'checkout':
          case 'pay':
            final tenant = await owned('penyewa', id);
            if (tenant['tanggal_keluar'] != null)
              throw DataError('Penyewa sudah checkout.');
            if (action == 'checkout') {
              await tx.update(
                'penyewa',
                {
                  'tanggal_keluar': DateTime.now().toIso8601String().substring(
                    0,
                    10,
                  ),
                },
                where: own,
                whereArgs: key,
              );
              await tx.update(
                'kamar',
                {'status': 'Kosong'},
                where: own,
                whereArgs: [uid, tenant['kamar_id']],
              );
            } else {
              await tx.insert('pembayaran', {
                'user_id': uid,
                'penyewa_id': id,
                'bulan_tagihan': month,
                'jumlah': amount('jumlah'),
                ...fields(['tanggal_bayar', 'metode_bayar']),
              });
            }
            break;
          case 'cancel':
            await tx.delete('pembayaran', where: own, whereArgs: key);
            break;
          case 'profile':
            await tx.update(
              'users',
              identity(),
              where: 'id=?',
              whereArgs: [uid],
            );
            break;
          case 'password':
            final record = (await tx.query(
              'users',
              columns: ['password_hash'],
              where: 'id=?',
              whereArgs: [uid],
            )).single;
            final old = record['password_hash'] as String;
            if (await passwordHash(args['sandi_lama'] as String, old) != old)
              throw DataError('Kata sandi lama salah.');
            final next = args['sandi_baru'] as String;
            if (next.length < 6 || next != args['konfirmasi_sandi'])
              throw DataError(
                'Gunakan minimal 6 karakter dan ulangi kata sandi yang sama.',
              );
            await tx.update(
              'users',
              {'password_hash': await passwordHash(next)},
              where: 'id=?',
              whereArgs: [uid],
            );
            break;
          default:
            throw DataError('Operasi tidak tersedia.');
        }
        return {};
      });
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw DataError(switch (action) {
          'register' || 'profile' => 'Username atau email sudah dipakai.',
          'pay' => 'Tagihan bulan ini sudah lunas.',
          'room' => 'Nomor kamar sudah terdaftar.',
          _ => 'Data sudah terdaftar.',
        });
      }
      if (action == 'delete_room' && e.toString().contains('FOREIGN KEY'))
        throw DataError(
          'Kamar memiliki riwayat penyewa sehingga tidak dapat dihapus.',
        );
      throw DataError(
        'Operasi database gagal. Periksa kembali data yang diisi.',
      );
    }
  }
}
