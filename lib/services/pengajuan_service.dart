import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PengajuanService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  // Mengambil data monitoring khusus untuk Pengusul yang sedang login
  // Pastikan fungsinya menerima parameter page
  Future<Map<String, dynamic>> fetchMonitoring({int page = 1}) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      // Tambahkan ?page=$page di akhir URL
      final response = await http.get(
        Uri.parse('$baseUrl/monitoring?page=$page'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return {'status': 'error', 'message': 'Gagal mengambil data monitoring.'};
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi error: $e'};
    }
  }
}
