import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class UsulanService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  Future<Map<String, dynamic>> fetchDaftarUsulan({
    int page = 1,
    String search = '',
    String status = '',
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      String? role = prefs.getString('role');

      if (token == null) {
        return {
          'success': false,
          'message': 'Sesi habis, silakan login ulang.',
        };
      }

      String endpoint;
      if (role == 'Admin' || role == 'Direktur') {
        endpoint = '/admin/usulan';
      } else if (role == 'Verifikator') {
        endpoint = '/verifikasi/riwayat';
      } else if (role == 'PPK') {
        endpoint = '/pengajuan/ppk/riwayat';
      } else if (role == 'WD2') {
        endpoint = '/pengajuan/wd2/riwayat';
      } else if (role == 'Bendahara') {
        endpoint = '/pencairan';
      } else {
        endpoint = '/pengajuan/usulan'; // Pengusul
      }

      String url = '$baseUrl$endpoint?page=$page';
      if (search.isNotEmpty) url += '&q=$search';
      if (status.isNotEmpty) url += '&status=$status';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);

        List<dynamic> data = [];
        Map<dynamic, dynamic> rawStats = {};
        Map<dynamic, dynamic> rawPagination = {};

        if (role == 'Bendahara') {
          data = body['data']?['pencairan'] ?? [];
          rawPagination = body['data']?['pagination'] ?? {};
        } else if (role == 'PPK' || role == 'WD2') {
          data = body['data']?['riwayat'] ?? [];
          rawPagination = body['pagination'] ?? {};
        } else {
          data = body['data'] ?? [];
          rawStats = body['stats'] ?? {};
          rawPagination = body['pagination'] ?? {};
        }

        return {
          'success': true,
          'data': data,
          'stats': Map<String, dynamic>.from(rawStats),
          'pagination': Map<String, dynamic>.from(rawPagination),
          'role': role,
        };
      } else if (response.statusCode == 401) {
        return {
          'success': false,
          'message': 'Sesi habis, silakan login ulang.',
        };
      } else {
        return {
          'success': false,
          'message': 'Gagal mengambil data dari server.',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan koneksi: $e'};
    }
  }
}
