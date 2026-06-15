import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LpjService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  // 1. Ambil Detail LPJ & List RAB
  Future<Map<String, dynamic>> fetchUploadDetail(int lpjId) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.get(
        Uri.parse('$baseUrl/lpj/upload/detail?id=$lpjId'),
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

  // 2. Upload Nota dan Simpan Realisasi per Item RAB
  Future<Map<String, dynamic>> prosesUploadItem({
    required int lpjId,
    required int rabId,
    required int kategoriId,
    required String nominal,
    required String keterangan,
    List<File>? files,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/lpj/upload/proses'),
      );

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      // Tambahkan data form
      request.fields['action'] = 'save';
      request.fields['lpj_id'] = lpjId.toString();
      request.fields['rab_id'] = rabId.toString();
      request.fields['kategori_id'] = kategoriId.toString();
      request.fields['nominal'] = nominal;
      request.fields['keterangan'] = keterangan;

      // Tambahkan file jika ada
      if (files != null && files.isNotEmpty) {
        for (var file in files) {
          request.files.add(
            await http.MultipartFile.fromPath('files[]', file.path),
          );
        }
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Gagal upload dokumen: $e'};
    }
  }

  // 3. Submit Final LPJ ke Bendahara
  Future<Map<String, dynamic>> submitLpj(int lpjId) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.post(
        Uri.parse('$baseUrl/lpj/submit'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: {'lpj_id': lpjId.toString()},
      );

      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Gagal submit LPJ: $e'};
    }
  }
}
