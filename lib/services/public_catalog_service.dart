import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';

class PublicCatalogService {
  static Future<Map<String, dynamic>> _get(String endpoint) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/$endpoint'),
      headers: {'Accept': 'application/json'},
    ).timeout(const Duration(seconds: 15));

    final dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw Exception('Respons server katalog tidak valid.');
    }
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Format respons katalog tidak valid.');
    }
    if (response.statusCode != 200 || decoded['success'] != true) {
      throw Exception(decoded['message'] ?? 'Katalog gagal dimuat.');
    }
    return Map<String, dynamic>.from(decoded['data'] as Map);
  }

  static Future<List<Map<String, dynamic>>> list() async {
    final data = await _get('katalog/list.php');
    return (data['rooms'] as List)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  static Future<Map<String, dynamic>> detail(int id) async {
    final data = await _get('katalog/detail.php?id=$id');
    return Map<String, dynamic>.from(data['room'] as Map);
  }
}
