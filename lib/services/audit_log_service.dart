import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuditLogService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  // Mengambil daftar Log dengan pagination & pencarian
  Future<Map<String, dynamic>> fetchLogs({
    String search = '',
    int page = 1,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      String url = '$baseUrl/audit-log?page=$page';
      if (search.isNotEmpty)
        url +=
            '&q=$search'; // Asumsi parameter pencarian adalah 'q' atau 'search'

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return {'status': 'error', 'message': 'Gagal memuat data log audit.'};
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi error: $e'};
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
