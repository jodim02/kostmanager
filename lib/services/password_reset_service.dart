import 'api_service.dart';
import 'admin_service.dart';

class PasswordResetService {
  static Future<String> request(String identity) async {
    final result = await ApiService.post('auth/reset_request.php', {
      'identity': identity.trim(),
    });
    return result['message'].toString();
  }

  static Future<void> complete({
    required String code,
    required String password,
    required String confirmation,
  }) async {
    await ApiService.post('auth/reset_complete.php', {
      'code': code.trim(),
      'password_baru': password,
      'konfirmasi_sandi': confirmation,
    });
  }

  static Future<List<Map<String, dynamic>>> adminList() async {
    final result = await AdminService.request('admin/reset_list.php');
    final data = result['data']['requests'];
    if (data is! List) throw Exception('Format data tidak valid.');
    return data.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  static Future<Map<String, dynamic>> decide(
    Map<String, dynamic> request, {
    required bool approve,
  }) async {
    final result = await AdminService.request('admin/reset_decision.php', body: {
      'user_id': int.parse(request['user_id'].toString()),
      'request_key': request['request_key'],
      'action': approve ? 'approve' : 'reject',
      'identity_verified': approve,
    });
    return Map<String, dynamic>.from(result['data'] is Map ? result['data'] : {});
  }
}
