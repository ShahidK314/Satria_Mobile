import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class VerifikasiService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  // 1. Ambil Antrean Menunggu
  Future<Map<String, dynamic>> fetchAntrian() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.get(
        Uri.parse('$baseUrl/verifikasi'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      return {
        'status': response.statusCode == 200 ? 'success' : 'error',
        'data': json.decode(response.body),
      };
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi error: $e'};
    }
  }

  // 2. Ambil Riwayat
  Future<Map<String, dynamic>> fetchRiwayat() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.get(
        Uri.parse('$baseUrl/verifikasi/riwayat'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      return {
        'status': response.statusCode == 200 ? 'success' : 'error',
        'data': json.decode(response.body),
      };
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi error: $e'};
    }
  }

  // 3. Proses Usulan
  Future<Map<String, dynamic>> prosesUsulan(
    int id,
    String aksi,
    String catatan,
    String kodeMak,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.post(
        Uri.parse('$baseUrl/verifikasi/aksi?id=$id'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: {'aksi': aksi, 'catatan': catatan, 'kode_mak': kodeMak},
      );

      final body = json.decode(response.body);
      return {
        'status': response.statusCode == 200 ? 'success' : 'error',
        'message': body['message'] ?? 'Berhasil',
      };
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi error: $e'};
    }
  }
}
