import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApprovalService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  // 1. Ambil Antrian Persetujuan
  Future<Map<String, dynamic>> fetchAntrianApproval() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      String? role = prefs.getString('role');

      if (token == null || role == null) {
        return {
          'success': false,
          'message': 'Sesi habis, silakan login ulang.',
        };
      }

      String endpoint = role == 'PPK'
          ? '/pengajuan/ppk'
          : (role == 'WD2' ? '/pengajuan/wd2' : '');
      if (endpoint.isEmpty)
        return {'success': false, 'message': 'Akses ditolak.'};

      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        return {'success': true, 'data': body['data'] ?? [], 'role': role};
      }
      return {
        'success': false,
        'message': 'Gagal mengambil data antrian approval.',
      };
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan koneksi: $e'};
    }
  }

  // 2. Ambil Riwayat Persetujuan
  Future<Map<String, dynamic>> fetchRiwayatApproval() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      String? role = prefs.getString('role');

      if (token == null || role == null) {
        return {'success': false, 'message': 'Sesi habis.'};
      }

      String endpoint = role == 'PPK'
          ? '/pengajuan/ppk/riwayat'
          : (role == 'WD2' ? '/pengajuan/wd2/riwayat' : '');
      if (endpoint.isEmpty)
        return {'success': false, 'message': 'Akses ditolak.'};

      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);

        List<dynamic> dataList = [];
        final dataNode = body['data'];

        // Deteksi bentuk JSON untuk menangkap array-nya
        if (dataNode is List) {
          dataList = dataNode;
        } else if (dataNode is Map) {
          if (dataNode.containsKey('riwayat') && dataNode['riwayat'] is List) {
            // 👇 INI DIA KUNCI JAWABANNYA: Menangkap body['data']['riwayat']
            dataList = dataNode['riwayat'];
          } else if (dataNode.containsKey('data') && dataNode['data'] is List) {
            dataList = dataNode['data'];
          }
        }

        return {'success': true, 'data': dataList, 'role': role};
      }

      return {
        'success': false,
        'message': 'Gagal mengambil riwayat (Status: ${response.statusCode})',
      };
    } catch (e) {
      return {'success': false, 'message': 'Koneksi error: $e'};
    }
  }

  // 3. Proses Approval (Setujui)
  Future<Map<String, dynamic>> prosesApproval(
    int pengajuanId,
    String rekomendasi,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      String? role = prefs.getString('role');

      if (token == null) return {'success': false, 'message': 'Sesi habis.'};

      String endpoint = role == 'PPK'
          ? '/pengajuan/ppk/aksi'
          : '/pengajuan/wd2/aksi';

      final response = await http.post(
        Uri.parse('$baseUrl$endpoint?id=$pengajuanId'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: {'aksi': 'setuju', 'rekomendasi': rekomendasi},
      );

      final body = json.decode(response.body);
      return {
        'success': response.statusCode == 200,
        'message':
            body['message'] ??
            (response.statusCode == 200 ? 'Berhasil' : 'Gagal'),
      };
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }
}
