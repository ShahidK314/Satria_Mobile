import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/laporan_service.dart';
import '../utils/format_helper.dart';

class LaporanKinerjaScreen extends StatefulWidget {
  const LaporanKinerjaScreen({super.key});

  @override
  State<LaporanKinerjaScreen> createState() => _LaporanKinerjaScreenState();
}

class _LaporanKinerjaScreenState extends State<LaporanKinerjaScreen> {
  final LaporanService _service = LaporanService();
  bool _isLoading = true;
  Map<String, dynamic> _dataStats = {};
  dynamic _dataKategori = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final result = await _service.fetchLaporanKinerja();

    if (mounted) {
      setState(() {
        if (result['status'] == 'success') {
          _dataStats = result['stats'] ?? {};
          _dataKategori = result['kategori'] ?? [];
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message']),
              backgroundColor: Colors.red,
            ),
          );
        }
        _isLoading = false;
      });
    }
  }

  Map<String, dynamic> _getKategoriData(String keyword) {
    if (_dataKategori is List) {
      for (var item in (_dataKategori as List)) {
        if (item is Map) {
          String nama = item['nama_kategori']?.toString() ?? '';
          if (nama.toLowerCase().contains(keyword.toLowerCase()))
            return Map<String, dynamic>.from(item);
        }
      }
    }
    return {'total_anggaran': 0};
  }

  double _hitungTotalSemuaKategori() {
    double total = 0;
    if (_dataKategori is List) {
      for (var item in (_dataKategori as List)) {
        if (item is Map) {
          total +=
              double.tryParse(item['total_anggaran']?.toString() ?? '0') ?? 0;
        }
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    double totalSemuaKategori = _hitungTotalSemuaKategori();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Laporan Kinerja',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
        ),
        backgroundColor: const Color(0xFF1E293B), // Navy Blue
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              HapticFeedback.lightImpact();
              _loadData();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.blueAccent),
            )
          : RefreshIndicator(
              color: Colors.blueAccent,
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Rekapitulasi Tahun Berjalan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Statistik realisasi anggaran dan kegiatan',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                    const SizedBox(height: 20),
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 1.05,
                      children: [
                        _buildSummaryCard(
                          'Total Kegiatan',
                          _dataStats['total_usulan']?.toString() ?? '0',
                          'Semua Status',
                          Colors.blueAccent,
                          Icons.assignment_rounded,
                        ),
                        _buildSummaryCard(
                          'Kegiatan Selesai',
                          _dataStats['selesai']?.toString() ?? '0',
                          'Fully Audited',
                          Colors.greenAccent,
                          Icons.check_circle_rounded,
                        ),
                        _buildSummaryCard(
                          'Total RAB',
                          FormatHelper.rupiah(
                            _dataStats['total_rab_diajukan'] ?? 0,
                          ),
                          'Estimasi Dana',
                          Colors.purpleAccent,
                          Icons.account_balance_wallet_rounded,
                        ),
                        _buildSummaryCard(
                          'Dana Terserap',
                          FormatHelper.rupiah(
                            _dataStats['total_dana_lpj_disetujui'] ?? 0,
                          ),
                          'LPJ Disetujui',
                          Colors.orangeAccent,
                          Icons.monetization_on_rounded,
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'Distribusi Anggaran',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey.shade200),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _buildProgressBar(
                            'Belanja Barang',
                            _getKategoriData('barang'),
                            Colors.blueAccent,
                            totalSemuaKategori,
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Divider(
                              color: Color(0xFFF1F5F9),
                              thickness: 1.5,
                            ),
                          ),
                          _buildProgressBar(
                            'Belanja Jasa',
                            _getKategoriData('jasa'),
                            Colors.greenAccent,
                            totalSemuaKategori,
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Divider(
                              color: Color(0xFFF1F5F9),
                              thickness: 1.5,
                            ),
                          ),
                          _buildProgressBar(
                            'Belanja Perjalanan',
                            _getKategoriData('perjalanan'),
                            Colors.orangeAccent,
                            totalSemuaKategori,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    String subtitle,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF1E293B).withOpacity(0.9),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF64748B),
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(
    String title,
    Map<String, dynamic> dataKategori,
    Color color,
    double totalSemua,
  ) {
    double amount =
        double.tryParse(dataKategori['total_anggaran']?.toString() ?? '0') ??
        0.0;
    double percentage = totalSemua > 0 ? (amount / totalSemua) * 100 : 0.0;
    double progressValue = totalSemua > 0 ? (amount / totalSemua) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: Color(0xFF1E293B),
              ),
            ),
            Text(
              '${percentage.toStringAsFixed(1)}%',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 13,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progressValue.clamp(0.0, 1.0),
            backgroundColor: const Color(0xFFF1F5F9),
            color: color,
            minHeight: 8,
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            FormatHelper.rupiahFull(amount),
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
