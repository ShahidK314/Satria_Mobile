import 'package:flutter/material.dart';
import '../services/monitoring_service.dart';
import '../utils/format_helper.dart';

class MonitoringKeterlambatanScreen extends StatefulWidget {
  const MonitoringKeterlambatanScreen({super.key});

  @override
  State<MonitoringKeterlambatanScreen> createState() =>
      _MonitoringKeterlambatanScreenState();
}

class _MonitoringKeterlambatanScreenState
    extends State<MonitoringKeterlambatanScreen> {
  final MonitoringService _service = MonitoringService();
  List<dynamic> _listKeterlambatan = [];
  List<dynamic> _listPengusul = [];
  Map<String, dynamic> _statistik = {};
  bool _isLoading = true;

  final TextEditingController _searchCtrl = TextEditingController();
  String _filterPengusulId = '';

  // Pagination sederhana
  int _currentPage = 1;
  int _totalPages = 1;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData({int page = 1}) async {
    setState(() => _isLoading = true);
    final result = await _service.fetchKeterlambatan(
      search: _searchCtrl.text,
      pengusulId: _filterPengusulId,
      page: page,
    );

    if (mounted) {
      setState(() {
        if (result['status'] == 'success') {
          final data = result['data'];
          _listKeterlambatan = data['keterlambatan_lpj'] ?? [];
          _listPengusul = data['list_pengusul'] ?? [];
          _statistik = data['statistik'] ?? {};

          final pagination = data['pagination'] ?? {};
          _currentPage = pagination['current'] ?? 1;
          _totalPages = pagination['total_pages'] ?? 1;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Error'),
              backgroundColor: Colors.red,
            ),
          );
        }
        _isLoading = false;
      });
    }
  }

  // 👇 FUNGSI UNTUK MENDAPATKAN WARNA STATUS 👇
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'verified':
        return Colors.green;
      case 'submitted':
        return Colors.blue;
      case 'rejected':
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
        title: const Text(
          'Monitoring LPJ',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.red[700],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Bagian Header Statistik
          _buildStatistikHeader(),

          // Bagian Pencarian dan Filter
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.white,
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Cari judul usulan...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              _loadData(page: 1);
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  onSubmitted: (_) => _loadData(page: 1),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _filterPengusulId.isEmpty ? null : _filterPengusulId,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  hint: const Text('-- Semua Pengusul --'),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text('-- Semua Pengusul --'),
                    ),
                    ..._listPengusul.map(
                      (p) => DropdownMenuItem(
                        value: p['id'].toString(),
                        child: Text(p['nama'] ?? p['username']),
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    setState(() => _filterPengusulId = val ?? '');
                    _loadData(page: 1);
                  },
                ),
              ],
            ),
          ),

          // Daftar Keterlambatan
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.red),
                  )
                : _listKeterlambatan.isEmpty
                ? const Center(child: Text('Tidak ada data keterlambatan.'))
                : RefreshIndicator(
                    onRefresh: () => _loadData(page: _currentPage),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _listKeterlambatan.length,
                      itemBuilder: (context, index) =>
                          _buildCard(_listKeterlambatan[index]),
                    ),
                  ),
          ),

          // Pagination jika halaman lebih dari 1
          if (_totalPages > 1 && !_isLoading) _buildPagination(),
        ],
      ),
    );
  }

  Widget _buildStatistikHeader() {
    if (_statistik.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          _buildStatBox(
            'Total\nLPJ',
            _statistik['total_lpj'].toString(),
            Colors.blue,
          ),
          const SizedBox(width: 8),
          _buildStatBox(
            'Total\nTelat',
            _statistik['total_terlambat'].toString(),
            Colors.red,
          ),
          const SizedBox(width: 8),
          _buildStatBox(
            'Rata-rata\nTelat',
            '${_statistik['rata_rata_keterlambatan']} Hari',
            Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(dynamic item) {
    final status = item['status_lpj'] ?? 'Draft';
    final statusColor = _getStatusColor(status);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.red.shade200, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item['judul_usulan'] ?? '-',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.timer_off, size: 12, color: Colors.red),
                      const SizedBox(width: 4),
                      Text(
                        'Telat ${item['hari_keterlambatan']} Hari',
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            _buildRowInfo(Icons.person, 'Pengusul', item['nama_pengusul']),
            _buildRowInfo(
              Icons.event,
              'Tgl Pengajuan',
              FormatHelper.tanggalWaktu(item['tanggal_pengajuan']),
            ),
            _buildRowInfo(
              Icons.warning_amber_rounded,
              'Deadline LPJ',
              FormatHelper.tanggalWaktu(item['tanggal_deadline']),
            ),
            const SizedBox(height: 8),
            // 👇 BAGIAN STATUS TERKINI YANG SUDAH MENJADI BADGE 👇
            Row(
              children: [
                Icon(Icons.info_outline, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 6),
                Text(
                  'Status Terkini: ',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: statusColor.withOpacity(0.5)),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRowInfo(IconData icon, String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.grey[600]),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
          Expanded(
            child: Text(
              value ?? '-',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPagination() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: _currentPage > 1
                ? () => _loadData(page: _currentPage - 1)
                : null,
          ),
          Text(
            '$_currentPage / $_totalPages',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: _currentPage < _totalPages
                ? () => _loadData(page: _currentPage + 1)
                : null,
          ),
        ],
      ),
    );
  }
}
