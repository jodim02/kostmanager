import 'admin_service.dart';

class AdminMitraService {
  static Future<List<Map<String, dynamic>>> list() async {
    final result = await AdminService.request('admin/mitra_list.php');
    final data = result['data']['mitra'];
    if (data is! List) throw Exception('Format daftar mitra tidak valid.');
    return data.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  static Future<Map<String, dynamic>> detail(int id) async {
    final result = await AdminService.request('admin/mitra_detail.php?id=$id');
    return Map<String, dynamic>.from(result['data']['mitra'] as Map);
  }

  static Future<String> setActive(int id, bool active) async {
    final result = await AdminService.request('admin/mitra_status.php', body: {
      'user_id': id,
      'action': active ? 'enable' : 'disable',
    });
    return result['message'].toString();
  }
}
