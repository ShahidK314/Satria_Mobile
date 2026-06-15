import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/format_helper.dart';
import 'lpj_upload_screen.dart';

class LpjPengusulScreen extends StatefulWidget {
  // 👇 Saklar penentu jenis layar 👇
  final bool isRiwayat;
  const LpjPengusulScreen({super.key, required this.isRiwayat});

  @override
  State<LpjPengusulScreen> createState() => _LpjPengusulScreenState();
}

class _LpjPengusulScreenState extends State<LpjPengusulScreen> {
  List<dynamic> _listLpj = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/pengajuan/lpj'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final allData = body['data'] as List<dynamic>? ?? [];

        setState(() {
          // 👇 LOGIKA PEMISAHAN DATA 👇
          if (widget.isRiwayat) {
            // LPJ Saya: Hanya ambil yang sudah Disetujui
            _listLpj = allData
                .where((item) => item['status_terkini'] == 'Disetujui')
                .toList();
          } else {
            // Pengajuan LPJ: Ambil yang Belum Upload, Diajukan, atau Revisi
            _listLpj = allData
                .where((item) => item['status_terkini'] != 'Disetujui')
                .toList();
          }
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'diajukan':
        return Colors.blue;
      case 'disetujui':
        return Colors.green;
      case 'revisi':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        // 👇 Judul AppBar dinamis 👇
        title: Text(
          widget.isRiwayat ? 'Riwayat LPJ (Disetujui)' : 'Pengajuan LPJ',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : _listLpj.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    widget.isRiwayat ? Icons.verified : Icons.receipt_long,
                    size: 64,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.isRiwayat
                        ? 'Belum ada LPJ yang disetujui'
                        : 'Tidak ada tanggungan LPJ',
                    style: const TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.isRiwayat
                        ? 'LPJ yang sudah di-ACC oleh Bendahara akan muncul di sini.'
                        : 'Semua LPJ Anda sudah beres atau belum ada dana yang cair.',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _listLpj.length,
                itemBuilder: (context, index) => _buildCard(_listLpj[index]),
              ),
            ),
    );
  }

  Widget _buildCard(dynamic item) {
    final status = item['status_terkini'] ?? 'Belum Upload';
    final color = _getStatusColor(status);

    bool isOverdue = false;
    if (item['tanggal_batas_lpj'] != null) {
      try {
        final deadline = DateTime.parse(item['tanggal_batas_lpj']);
        isOverdue = DateTime.now().isAfter(deadline) && status != 'Disetujui';
      } catch (_) {}
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: isOverdue ? Colors.red.shade50 : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    item['nama_kegiatan'] ?? '-',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withOpacity(0.5)),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.payments, size: 14, color: Colors.teal),
                const SizedBox(width: 4),
                Text(
                  'Dana: ${FormatHelper.rupiahFull(item['nominal_dicairkan'])}',
                  style: const TextStyle(
                    color: Colors.teal,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (item['tanggal_batas_lpj'] != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    isOverdue ? Icons.warning : Icons.calendar_today,
                    size: 14,
                    color: isOverdue ? Colors.red : Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Batas: ${FormatHelper.tanggalWaktu(item['tanggal_batas_lpj'])}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isOverdue ? Colors.red : Colors.grey,
                      fontWeight: isOverdue
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ],

            // Catatan Bendahara jika ada Revisi
            if (item['catatan_bendahara'] != null &&
                item['catatan_bendahara'].toString().isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.comment, size: 14, color: Colors.orange),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Catatan: ${item['catatan_bendahara']}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // 👇 Tombol Upload Dihilangkan Jika isRiwayat (Sudah Disetujui) 👇
            if (!widget.isRiwayat && status != 'Disetujui') ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            LpjUploadScreen(lpjId: item['id']),
                      ),
                    ).then((_) => _loadData());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.upload_file, size: 16),
                  label: Text(
                    status == 'Revisi' ? 'Upload Ulang LPJ' : 'Upload LPJ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
