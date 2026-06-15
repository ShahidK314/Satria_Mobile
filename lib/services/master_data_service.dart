import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MasterDataService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  // Mengambil daftar Master Data (type = 'jurusan', 'iku', atau 'satuan')
  Future<Map<String, dynamic>> fetchMaster(String type) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.get(
        Uri.parse('$baseUrl/master/$type'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Terjadi kesalahan koneksi: $e'};
    }
  }

  // Tambah / Edit Master Data
  Future<Map<String, dynamic>> saveMaster(
    String type,
    Map<String, String> data,
    bool isEdit,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      String endpoint = isEdit ? '/master/$type/update' : '/master/$type/store';

      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: data,
      );

      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Terjadi kesalahan koneksi: $e'};
    }
  }

  // Aktifkan / Nonaktifkan Status
  Future<Map<String, dynamic>> toggleStatus(
    String type,
    int id,
    dynamic currentStatus,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.post(
        Uri.parse('$baseUrl/master/$type/toggle-status'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: {'id': id.toString(), 'current_status': currentStatus.toString()},
      );

      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Terjadi kesalahan koneksi: $e'};
    }
  }
}
