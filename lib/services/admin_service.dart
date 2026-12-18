import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';

class AdminService {

    static Future<void> konfirmasiMitra(
      int userId,
      String status,
    ) async {
      await request(
        'admin/konfirmasi.php',
        body: {
          'user_id': userId,
          'status': status,
        },
      );
    }
  static String? _adminToken;

  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    if (_adminToken != null)
      'Authorization': 'Bearer $_adminToken',
  };

  static Future<Map<String, dynamic>> request(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/$endpoint');

    final response = await (body == null
        ? http.get(url, headers: headers)
        : http.post(
            url,
            headers: headers,
            body: jsonEncode(body),
          )).timeout(const Duration(seconds: 15));

    if (response.statusCode == 401) {
      _adminToken = null;
    }

    final result = jsonDecode(
      utf8.decode(response.bodyBytes),
    );

    if (result is! Map<String, dynamic>) {
      throw Exception('Respons admin tidak valid.');
    }

    if (
      response.statusCode >= 200 &&
      response.statusCode < 300 &&
      result['success'] == true
    ) {
      return result;
    }

    throw Exception(
      result['message'] ?? 'Terjadi kesalahan server.',
    );
  }

  static Future<Map<String, dynamic>> login({
    required String identity,
    required String password,
  }) async {
    _adminToken = null;

    final result = await request(
      'admin/login.php',
      body: {
        'identity': identity,
        'password': password,
      },
    );

    final token = result['data']['token'];
    if (token is! String || !token.startsWith('adm_')) {
      throw Exception('Token admin tidak valid.');
    }

    _adminToken = token;

    try {
      return await getProfile();
    } catch (_) {
      _adminToken = null;
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> getProfile() async {
    final result = await request('admin/detail.php');

    return Map<String, dynamic>.from(
      result['data']['admin'],
    );
  }

  static Future<void> logout() async {
    try {
      if (_adminToken != null) {
        await request('admin/logout.php', body: {});
      }
    } finally {
      _adminToken = null;
    }
  }
  static Future<Map<String, dynamic>> getDashboard() async {
    final result = await request('admin/dashboard.php');

    return Map<String, dynamic>.from(
      result['data'],
    );
  }
}