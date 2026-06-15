import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class BendaharaService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  // --- TAB PENCAIRAN ---
  Future<Map<String, dynamic>> fetchPencairan({
    int page = 1,
    String q = '',
    String status = '',
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      String url = '$baseUrl/pencairan?page=$page';
      if (q.isNotEmpty) url += '&q=$q';
      if (status.isNotEmpty) url += '&status=$status';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return {'status': 'success', 'data': json.decode(response.body)};
      }
      return {'status': 'error', 'message': 'Gagal mengambil data pencairan.'};
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi error: $e'};
    }
  }

  Future<Map<String, dynamic>> prosesPencairan(
    String pengajuanId,
    int nominalInt,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.post(
        Uri.parse('$baseUrl/pencairan/proses'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: {
          'pengajuan_id': pengajuanId,
          'nominal_dicairkan': nominalInt.toString(),
        },
      );

      final body = json.decode(response.body);
      return {
        'status': response.statusCode == 200 ? 'success' : 'error',
        'message': body['message'] ?? 'Berhasil diproses',
      };
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi error: $e'};
    }
  }

  // --- TAB LPJ ---
  Future<Map<String, dynamic>> fetchLpj({int page = 1, String q = ''}) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      String url = '$baseUrl/lpj?page=$page';
      if (q.isNotEmpty) url += '&q=$q';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return {'status': 'success', 'data': json.decode(response.body)};
      }
      return {'status': 'error', 'message': 'Gagal mengambil data LPJ.'};
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi error: $e'};
    }
  }

  Future<Map<String, dynamic>> prosesLpj(String lpjId, String aksi) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.post(
        Uri.parse('$baseUrl/lpj/verifikasi'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: {
          'lpj_id': lpjId,
          'aksi': aksi, // 'setuju' atau 'revisi'
        },
      );

      final body = json.decode(response.body);
      return {
        'status': response.statusCode == 200 ? 'success' : 'error',
        'message': body['message'] ?? 'Berhasil diproses',
      };
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi error: $e'};
    }
  }
}
