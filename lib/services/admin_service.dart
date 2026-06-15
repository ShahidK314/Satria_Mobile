import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AdminService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  // Ambil daftar user dan master jurusan
  Future<Map<String, dynamic>> fetchUsers({
    String search = '',
    String jurusan = '',
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      String url = '$baseUrl/users?search=$search';
      if (jurusan.isNotEmpty) url += '&jurusan=$jurusan';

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
      return {'status': 'error', 'message': 'Gagal mengambil data pengguna.'};
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi error: $e'};
    }
  }

  // Mengambil daftar Semua Usulan (Untuk Admin & Direktur)
  Future<Map<String, dynamic>> fetchSemuaUsulan({
    String search = '',
    int page = 1,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      String url = '$baseUrl/admin/usulan?page=$page';
      if (search.isNotEmpty) url += '&q=$search';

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
      return {
        'status': 'error',
        'message': 'Gagal mengambil data semua usulan.',
      };
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi error: $e'};
    }
  }

  // 👇 FUNGSI BARU: Tambah User
  Future<Map<String, dynamic>> createUser(Map<String, dynamic> data) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.post(
        Uri.parse('$baseUrl/users/create'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: data,
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi error: $e'};
    }
  }

  // 👇 FUNGSI BARU: Update User
  Future<Map<String, dynamic>> updateUser(Map<String, dynamic> data) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.post(
        Uri.parse('$baseUrl/users/update'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: data,
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi error: $e'};
    }
  }

  // Aktifkan / Nonaktifkan User
  Future<Map<String, dynamic>> toggleStatus(int id, int currentStatus) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.post(
        Uri.parse('$baseUrl/users/toggle-status'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: {'id': id.toString(), 'current_status': currentStatus.toString()},
      );

      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi error: $e'};
    }
  }
}
