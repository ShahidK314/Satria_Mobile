import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class EvaluasiService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  // Mengambil data ranking
  Future<Map<String, dynamic>> fetchEvaluasi({String? tahun}) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      String url = '$baseUrl/evaluasi';
      if (tahun != null && tahun.isNotEmpty) {
        url += '?tahun=$tahun';
      }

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
      return {'status': 'error', 'message': 'Gagal mengambil data evaluasi.'};
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi error: $e'};
    }
  }

  // Mengeksekusi tombol Kalkulasi SPK
  Future<Map<String, dynamic>> hitungEvaluasi(String tahun) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.post(
        Uri.parse('$baseUrl/evaluasi/hitung'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: {'tahun': tahun}, // Kirim parameter tahun ke Laravel
      );

      final body = json.decode(response.body);
      if (response.statusCode == 200) {
        return {
          'status': 'success',
          'message': body['message'] ?? 'Kalkulasi berhasil!',
        };
      }
      return {
        'status': 'error',
        'message': body['message'] ?? 'Gagal melakukan kalkulasi.',
      };
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi error: $e'};
    }
  }

  // Mengambil detail usulan berdasarkan Jurusan dan Tahun
  Future<Map<String, dynamic>> fetchDetailUsulan(
    int jurusanId,
    String tahun,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final url = Uri.parse('$baseUrl/evaluasi/detail/$jurusanId?tahun=$tahun');
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        return {'status': 'success', 'data': jsonResponse['data'] ?? []};
      } else {
        return {
          'status': 'error',
          'message':
              'Gagal mengambil detail usulan. Status: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'status': 'error', 'message': 'Terjadi kesalahan koneksi: $e'};
    }
  }
}
