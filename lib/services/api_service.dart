
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';

class ApiService {
  static String? _token;

  // Menyimpan token selama aplikasi berjalan
  static void setToken(String token) {
    _token = token;
  }

  // Menghapus token
  static void clearToken() {
    _token = null;
  }

  // Header request
  static Map<String, String> get headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_token != null)
          'Authorization': 'Bearer $_token',
      };

  // GET Request
  static Future<Map<String, dynamic>> get(
    String endpoint,
  ) async {
    final response = await http
        .get(
          Uri.parse('${ApiConfig.baseUrl}/$endpoint'),
          headers: headers,
        )
        .timeout(const Duration(seconds: 15));

    return _handleResponse(response);
  }

  // POST Request
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/$endpoint'),
          headers: headers,
          body: jsonEncode(data),
        )
        .timeout(const Duration(seconds: 15));

    return _handleResponse(response);
  }

  // Memproses response dari server
  static Map<String, dynamic> _handleResponse(
    http.Response response,
  ) {
    dynamic decoded;

    try {
      decoded = jsonDecode(
        utf8.decode(response.bodyBytes),
      );
    } on FormatException {
      throw Exception(
        'Respons server bukan JSON yang valid.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Format respons tidak valid.');
    }

    if (response.statusCode == 401) {
      clearToken();
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        decoded['success'] == true) {
      return decoded;
    }

    throw Exception(
      decoded['message'] ?? 'Terjadi kesalahan server.',
    );
  }
}
