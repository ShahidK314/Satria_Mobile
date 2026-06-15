import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuditLogService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  // Mengambil daftar Log dengan pagination & pencarian
  // Update parameter fungsi fetchLogs
  Future<Map<String, dynamic>> fetchLogs({
    int page = 1,
    String user = '',
    String aksi = '',
    String tanggal = '',
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      // Menyusun Query Parameters untuk URL
      final queryParams = <String>[];
      queryParams.add('page=$page');
      if (user.isNotEmpty) queryParams.add('user=$user');
      if (aksi.isNotEmpty) queryParams.add('aksi=$aksi');
      if (tanggal.isNotEmpty) queryParams.add('tanggal=$tanggal');

      final queryString = queryParams.join('&');
      final url = Uri.parse('$baseUrl/audit-log?$queryString');

      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return {'status': 'success', 'data': jsonDecode(response.body)};
      } else {
        return {'status': 'error', 'message': 'Gagal memuat log'};
      }
    } catch (e) {
      return {'status': 'error', 'message': 'Kesalahan jaringan: $e'};
    }
  }

  // Menghapus seluruh Log (Khusus Admin)
  Future<Map<String, dynamic>> clearAllLogs() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.post(
        Uri.parse('$baseUrl/audit-log/delete-all'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi error: $e'};
    }
  }
}
