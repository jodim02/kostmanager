
import 'api_service.dart';

class AuthService {
  // Registrasi akun
  static Future<void> register({
    required String namaLengkap,
    required String namaKost,
    required String alamatKost,
    required String username,
    required String email,
    required String password,
  }) async {
    await ApiService.post('auth/register.php', {
      'nama_lengkap': namaLengkap.trim(),
      'nama_kost': namaKost.trim(),
      'alamat_kost': alamatKost,
      'username': username.trim(),
      'email': email.trim(),
      'password': password,
    });
  }

  // Login akun
  static Future<void> login({
    required String identity,
    required String password,
  }) async {
    final result = await ApiService.post(
      'auth/login.php',
      {
        'identity': identity.trim(),
        'password': password,
      },
    );

    final token = result['data']['token'];

    if (token is! String || token.isEmpty) {
      throw Exception('Token login tidak valid.');
    }

    ApiService.setToken(token);
  }

  // Mengambil profil pengguna
  static Future<Map<String, dynamic>> getProfile() async {
    final result = await ApiService.get(
      'profil/detail.php',
    );

    return Map<String, dynamic>.from(
      result['data']['user'],
    );
  }

  // Logout akun
  static Future<void> logout() async {
    try {
      await ApiService.post('auth/logout.php', {});
    } finally {
      ApiService.clearToken();
    }
  }
}
