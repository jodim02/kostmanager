import '../database.dart' show RowData, DataError;
import 'api_service.dart';
import 'auth_service.dart';

class KostApiDatabase {
  Future<RowData> call(
    String action, [
    RowData args = const {},
  ]) async {
    String value(String key) {
      final text = args[key]?.toString() ?? '';

      if (text.trim().isEmpty) {
        throw DataError('Lengkapi kolom $key.');
      }

      return text.trim();
    }

    try {
      switch (action) {
        // Registrasi akun
        case 'register':
          await AuthService.register(
            namaLengkap: value('nama_lengkap'),
            namaKost: value('nama_kost'),
            alamatKost: value('alamat_kost'),
            username: value('username'),
            email: value('email'),
            password: args['password'] as String,
          );

          return {};

        // Login akun
        case 'login':
          ApiService.clearToken();

          await AuthService.login(
            identity: value('identity'),
            password: args['password'] as String,
          );

          return {};

        // Logout akun
        case 'logout':
          await AuthService.logout();

          return {};

        // Mengambil data dashboard
        case 'state':
          final month = args['month']?.toString() ??
              DateTime.now()
                  .toIso8601String()
                  .substring(0, 7);

          if (!RegExp(r'^\d{4}-(0[1-9]|1[0-2])$')
              .hasMatch(month)) {
            throw DataError('Format bulan tidak valid.');
          }

          // Mengambil profil pengguna
          final user = await AuthService.getProfile();

          // Mengambil data kamar
          final roomResult = await ApiService.get(
            'kamar/list.php',
          );

          // Mengambil penyewa dan pembayaran
          final billResult = await ApiService.get(
            'pembayaran/list.php?bulan=$month',
          );

          final rooms = List<RowData>.from(
            roomResult['data']['rooms'],
          );

          final bills = List<RowData>.from(
            billResult['data']['bills'],
          );

          // Menyesuaikan format database lama
          final tenants = bills.map((item) {
            return <String, dynamic>{
              ...item,
              'id': item['penyewa_id'],
            };
          }).toList();

          return {
            'user': user,
            'rooms': rooms,
            'tenants': tenants,
          };
            // Tambah dan edit kamar
            case 'room':
              final id = args['id'];

              final harga = double.tryParse(
                value('harga_sewa'),
              );

              if (harga == null ||
                  !harga.isFinite ||
                  harga <= 0) {
                throw DataError(
                  'Harga sewa harus lebih dari nol.',
                );
              }

              final data = <String, dynamic>{
                'nomor_kamar': value('nomor_kamar'),
                'tipe_kamar': value('tipe_kamar'),
                'harga_sewa': harga,
                'status': value('status'),
                for (final key in ['foto_url', 'fasilitas', 'deskripsi'])
                  if (args.containsKey(key)) key: args[key]?.toString().trim() ?? '',
              };

              if (id == null) {
                await ApiService.post(
                  'kamar/create.php',
                  data,
                );
              } else {
                data['id'] = id;

                await ApiService.post(
                  'kamar/update.php',
                  data,
                );
              }

              return {};

            // Mengubah status kamar
            case 'status':
              await ApiService.post(
                'kamar/status.php',
                {
                  'id': value('id'),
                  'status': value('status'),
                },
              );

              return {};

            // Menghapus kamar
            case 'delete_room':
              await ApiService.post(
                'kamar/delete.php',
                {
                  'id': value('id'),
                },
              );

              return {};
              // Tambah dan edit penyewa
              case 'tenant':
                final id = args['id'];

                final data = <String, dynamic>{
                  'nama_penyewa': value('nama_penyewa'),
                  'no_hp': value('no_hp'),
                };

                if (id == null) {
                  data['kamar_id'] = value('kamar_id');
                  data['tanggal_masuk'] = value('tanggal_masuk');

                  await ApiService.post(
                    'penyewa/create.php',
                    data,
                  );
                } else {
                  final day = int.tryParse(
                    value('tanggal_jatuh_tempo'),
                  );

                  if (day == null || day < 1 || day > 31) {
                    throw DataError(
                      'Tanggal jatuh tempo harus 1–31.',
                    );
                  }

                  data['id'] = id;
                  data['tanggal_jatuh_tempo'] = day;

                  await ApiService.post(
                    'penyewa/update.php',
                    data,
                  );
                }

                return {};

              // Checkout penyewa
              case 'checkout':
                await ApiService.post(
                  'penyewa/checkout.php',
                  {
                    'id': value('id'),
                  },
                );

                return {};

                // Mencatat pembayaran
                case 'pay':
                  final month = args['month']?.toString() ??
                      DateTime.now()
                          .toIso8601String()
                          .substring(0, 7);

                  if (!RegExp(r'^\d{4}-(0[1-9]|1[0-2])$')
                      .hasMatch(month)) {
                    throw DataError('Format bulan tidak valid.');
                  }

                  await ApiService.post(
                    'pembayaran/create.php',
                    {
                      'penyewa_id': value('id'),
                      'bulan_tagihan': month,
                      'metode_bayar': value('metode_bayar'),
                    },
                  );

                  return {};

                // Membatalkan pembayaran
                case 'cancel':
                  await ApiService.post(
                    'pembayaran/cancel.php',
                    {
                      'id': value('id'),
                    },
                  );

                  return {};

                  case 'rekap_pemasukan':
                    final dari = value('dari');
                    final sampai = value('sampai');

                    final formatBulan =
                        RegExp(r'^\d{4}-(0[1-9]|1[0-2])$');

                    if (!formatBulan.hasMatch(dari) ||
                        !formatBulan.hasMatch(sampai)) {
                      throw DataError('Format bulan tidak valid.');
                    }

                    if (dari.compareTo(sampai) > 0) {
                      throw DataError(
                        'Bulan akhir tidak boleh sebelum bulan awal.',
                      );
                    }

                    final tahunAwal = int.parse(dari.substring(0, 4));
                    final tahunAkhir = int.parse(sampai.substring(0, 4));

                    if (tahunAwal < 1000 || tahunAkhir > 9998 ||
                        tahunAkhir - tahunAwal > 10) {
                      throw DataError('Rentang tahun tidak didukung.');
                    }

                    final rekap = <RowData>[];

                    for (int tahun = tahunAwal;
                        tahun <= tahunAkhir;
                        tahun++) {

                      final result = await ApiService.get(
                        'rekap/tahunan.php?tahun=$tahun',
                      );

                      final bulanan = List<RowData>.from(
                        result['data']['bulanan'],
                      );

                      for (final item in bulanan) {
                        final nomorBulan =
                            item['bulan'].toString().padLeft(2, '0');

                        final periode = '$tahun-$nomorBulan';

                        final transaksi = int.parse(
                          item['jumlah_transaksi'].toString(),
                        );

                        if (periode.compareTo(dari) >= 0 &&
                            periode.compareTo(sampai) <= 0 &&
                            transaksi > 0) {

                          rekap.add({
                            'bulan': periode,
                            'jumlah_transaksi': transaksi,
                            'pemasukan': double.parse(
                              item['total'].toString(),
                            ),
                          });
                        }
                      }
                    }

                    rekap.sort(
                      (a, b) => a['bulan'].toString()
                          .compareTo(b['bulan'].toString()),
                    );

                    return {'rekap': rekap};

                    // Mengedit profil
                    case 'profile':
                      await ApiService.post(
                        'profil/update.php',
                        {
                          'nama_lengkap': value('nama_lengkap'),
                          'nama_kost': value('nama_kost'),
                          'alamat_kost': value('alamat_kost'),
                          if (args.containsKey('kontak_kost'))
                            'kontak_kost': args['kontak_kost']?.toString().trim() ?? '',
                          'username': value('username'),
                          'email': value('email'),
                        },
                      );

                      return {};

                    // Mengubah password
                    case 'password':
                      final sandiLama =
                          args['sandi_lama']?.toString() ?? '';

                      final sandiBaru =
                          args['sandi_baru']?.toString() ?? '';

                      final konfirmasi =
                          args['konfirmasi_sandi']?.toString() ?? '';

                      if (sandiLama.isEmpty) {
                        throw DataError('Masukkan password lama.');
                      }

                      if (sandiBaru.length < 8 ||
                          sandiBaru.length > 128) {
                        throw DataError(
                          'Password baru harus 8–128 karakter.',
                        );
                      }

                      if (sandiBaru != konfirmasi) {
                        throw DataError(
                          'Konfirmasi password tidak sesuai.',
                        );
                      }

                      if (sandiLama == sandiBaru) {
                        throw DataError(
                          'Password baru harus berbeda.',
                        );
                      }

                      await ApiService.post(
                        'profil/password.php',
                        {
                          'password_lama': sandiLama,
                          'password_baru': sandiBaru,
                        },
                      );

                      ApiService.clearToken();

                      return {};

        default:
          throw DataError(
            'Operasi $action belum terhubung ke API.',
          );
      }
    } on DataError {
      rethrow;
    } catch (e) {
      throw DataError(
        e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }
}