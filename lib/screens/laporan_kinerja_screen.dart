import 'package:flutter/material.dart';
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

  // 1. Membaca data berdasarkan 'nama_kategori'
  Map<String, dynamic> _getKategoriData(String keyword) {
    if (_dataKategori is List) {
      for (var item in (_dataKategori as List)) {
        if (item is Map) {
          String nama = item['nama_kategori']?.toString() ?? '';
          if (nama.toLowerCase().contains(keyword.toLowerCase())) {
            return Map<String, dynamic>.from(item);
          }
        }
      }
    }
    return {'total_anggaran': 0};
  }

  // 2. Menghitung total semua anggaran untuk rumus persentase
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
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Laporan Kinerja',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: Colors.blue[700]))
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Rekapitulasi Tahun Berjalan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),

                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 1.1,
                      children: [
                        _buildSummaryCard(
                          'Total Kegiatan',
                          _dataStats['total_usulan']?.toString() ?? '0',
                          'Semua Status',
                          Colors.blue,
                          Icons.assignment,
                        ),
                        _buildSummaryCard(
                          'Kegiatan Selesai',
                          _dataStats['selesai']?.toString() ?? '0',
                          'Fully Audited',
                          Colors.green,
                          Icons.check_circle,
                        ),
                        _buildSummaryCard(
                          'Total RAB Diajukan',
                          FormatHelper.rupiah(
                            _dataStats['total_rab_diajukan'] ?? 0,
                          ),
                          'Estimasi Anggaran',
                          Colors.purple,
                          Icons.account_balance_wallet,
                        ),
                        _buildSummaryCard(
                          'Dana Terserap',
                          FormatHelper.rupiah(
                            _dataStats['total_dana_lpj_disetujui'] ?? 0,
                          ),
                          'LPJ Disetujui',
                          Colors.orange,
                          Icons.monetization_on,
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),
                    const Text(
                      'Distribusi Anggaran per Kategori',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _buildProgressBar(
                              'Belanja Barang',
                              _getKategoriData('barang'),
                              Colors.blue,
                              totalSemuaKategori,
                            ),
                            const Divider(height: 30),
                            _buildProgressBar(
                              'Belanja Jasa',
                              _getKategoriData('jasa'),
                              Colors.green,
                              totalSemuaKategori,
                            ),
                            const Divider(height: 30),
                            _buildProgressBar(
                              'Belanja Perjalanan',
                              _getKategoriData('perjalanan'),
                              Colors.orange,
                              totalSemuaKategori,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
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
    MaterialColor color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.shade100),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[600],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, size: 16, color: color),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: color.shade700,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: color.shade50,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              subtitle,
              style: TextStyle(fontSize: 9, color: color.shade700),
            ),
          ),
        ],
      ),
    );
  }

  // 3. Kalkulasi Progress Bar dan Persentase
  Widget _buildProgressBar(
    String title,
    Map<String, dynamic> dataKategori,
    Color color,
    double totalSemua,
  ) {
    double amount =
        double.tryParse(dataKategori['total_anggaran']?.toString() ?? '0') ??
        0.0;

    // Rumus persentase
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
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            Text(
              '${percentage.toStringAsFixed(1)}%',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progressValue.clamp(0.0, 1.0),
            backgroundColor: Colors.grey[200],
            color: color,
            minHeight: 10,
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            FormatHelper.rupiahFull(amount),
            style: TextStyle(color: Colors.grey[600], fontSize: 11),
          ),
        ),
      ],
    );
  }
}
