import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LaporanService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  Future<Map<String, dynamic>> fetchLaporanKinerja() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.get(
        Uri.parse('$baseUrl/laporan'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final data = body['data'] ?? {};

        return {
          'status': 'success',
          'stats': data['stats'] ?? {},
          // 👇 KUNCI RAHASIANYA KITA PASANG DI SINI
          'kategori': data['distribusi_anggaran'] ?? {},
        };
      }

      return {'status': 'error', 'message': 'Gagal mengambil data laporan.'};
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi error: $e'};
    }
  }
}
