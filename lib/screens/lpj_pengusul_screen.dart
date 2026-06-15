import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/format_helper.dart';
import 'lpj_upload_screen.dart';

class LpjPengusulScreen extends StatefulWidget {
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
          if (widget.isRiwayat) {
            _listLpj = allData
                .where((item) => item['status_terkini'] == 'Disetujui')
                .toList();
          } else {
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
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          widget.isRiwayat ? 'Riwayat LPJ (Selesai)' : 'Pengajuan LPJ',
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: const Color(0xFF0F766E), // Teal 700
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              _loadData();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF0F766E)),
            )
          : _listLpj.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.teal.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.isRiwayat
                          ? Icons.verified_rounded
                          : Icons.receipt_long_rounded,
                      size: 64,
                      color: Colors.teal.shade300,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.isRiwayat
                        ? 'Belum ada LPJ selesai'
                        : 'Tidak ada tanggungan LPJ',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.isRiwayat
                        ? 'LPJ yang disetujui Bendahara akan muncul di sini.'
                        : 'Semua urusan LPJ Anda sudah beres. Mantap!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              color: const Color(0xFF0F766E),
              onRefresh: _loadData,
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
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
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isOverdue ? Colors.red.shade300 : Colors.grey.shade200,
          width: isOverdue ? 2 : 1.5,
        ),
      ),
      color: isOverdue ? const Color(0xFFFFF1F2) : Colors.white, // Rose 50
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item['nama_kegiatan'] ?? '-',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: Color(0xFF0F172A),
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: color,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_rounded,
                    size: 14,
                    color: Colors.teal,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Dana Cair: ${FormatHelper.rupiahFull(item['nominal_dicairkan'])}',
                    style: const TextStyle(
                      color: Colors.teal,
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            if (item['tanggal_batas_lpj'] != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isOverdue
                          ? Colors.red.shade100
                          : Colors.grey.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isOverdue
                          ? Icons.warning_rounded
                          : Icons.calendar_month_rounded,
                      size: 14,
                      color: isOverdue ? Colors.red : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Batas: ${FormatHelper.tanggalWaktu(item['tanggal_batas_lpj'])}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isOverdue
                            ? Colors.red.shade700
                            : Colors.grey.shade600,
                        fontWeight: isOverdue
                            ? FontWeight.w900
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (item['catatan_bendahara'] != null &&
                item['catatan_bendahara'].toString().isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.feedback_rounded,
                      size: 16,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Catatan Revisi: ${item['catatan_bendahara']}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange.shade800,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (!widget.isRiwayat && status != 'Disetujui') ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Divider(height: 1, color: Color(0xFFF1F5F9)),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            LpjUploadScreen(lpjId: item['id']),
                      ),
                    ).then((_) => _loadData());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.upload_file_rounded, size: 16),
                  label: Text(
                    status == 'Revisi'
                        ? 'Perbaiki & Upload Ulang LPJ'
                        : 'Mulai Upload LPJ',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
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
