import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Monitoring LPJ',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
        ),
        backgroundColor: const Color(0xFFBE123C), // Rose 700
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildStatistikHeader(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: const Border(
                bottom: BorderSide(color: Color(0xFFF1F5F9)),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Cari judul usulan...',
                    hintStyle: const TextStyle(fontSize: 13),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFFBE123C),
                    ),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              _loadData(page: 1);
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFFF1F5F9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  onSubmitted: (_) {
                    HapticFeedback.selectionClick();
                    _loadData(page: 1);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _filterPengusulId.isEmpty ? null : _filterPengusulId,
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Color(0xFFBE123C),
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFF1F5F9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  hint: const Text(
                    '-- Semua Pengusul --',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text(
                        '-- Semua Pengusul --',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    ..._listPengusul.map(
                      (p) => DropdownMenuItem(
                        value: p['id'].toString(),
                        child: Text(p['nama'] ?? p['username']),
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    HapticFeedback.selectionClick();
                    setState(() => _filterPengusulId = val ?? '');
                    _loadData(page: 1);
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFFBE123C)),
                  )
                : _listKeterlambatan.isEmpty
                ? const Center(
                    child: Text(
                      'Tidak ada data keterlambatan.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : RefreshIndicator(
                    color: const Color(0xFFBE123C),
                    onRefresh: () => _loadData(page: _currentPage),
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      itemCount: _listKeterlambatan.length,
                      itemBuilder: (context, index) =>
                          _buildCard(_listKeterlambatan[index]),
                    ),
                  ),
          ),
          if (_totalPages > 1 && !_isLoading) _buildPagination(),
        ],
      ),
    );
  }

  Widget _buildStatistikHeader() {
    if (_statistik.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.white,
      child: Row(
        children: [
          _buildStatBox(
            'TOTAL LPJ',
            _statistik['total_lpj'].toString(),
            Colors.blueAccent,
          ),
          const SizedBox(width: 12),
          _buildStatBox(
            'TELAT',
            _statistik['total_terlambat'].toString(),
            const Color(0xFFE11D48),
          ), // Rose 600
          const SizedBox(width: 12),
          _buildStatBox(
            'RATA-RATA',
            '${_statistik['rata_rata_keterlambatan']} Hari',
            Colors.orangeAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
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
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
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
    final bool isSuperLate = (item['hari_keterlambatan'] ?? 0) > 14;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSuperLate ? const Color(0xFFFDA4AF) : Colors.grey.shade200,
          width: isSuperLate ? 2 : 1,
        ),
      ), // Rose 300
      child: Padding(
        padding: const EdgeInsets.all(18),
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
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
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
                    color: const Color(0xFFFFF1F2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFECDD3)),
                  ), // Rose 50 / 200
                  child: Row(
                    children: [
                      const Icon(
                        Icons.warning_rounded,
                        size: 14,
                        color: Color(0xFFE11D48),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Telat ${item['hari_keterlambatan']} Hari',
                        style: const TextStyle(
                          color: Color(0xFFE11D48),
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(height: 1, color: Color(0xFFF1F5F9)),
            ),
            _buildRowInfo(
              Icons.person_rounded,
              'Pengusul',
              item['nama_pengusul'],
            ),
            _buildRowInfo(
              Icons.calendar_month_rounded,
              'Tgl Pengajuan',
              FormatHelper.tanggalWaktu(item['tanggal_pengajuan']),
            ),
            _buildRowInfo(
              Icons.event_busy_rounded,
              'Deadline LPJ',
              FormatHelper.tanggalWaktu(item['tanggal_deadline']),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Status Terkini:',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: statusColor.withOpacity(0.5)),
                    ),
                    child: Text(
                      status.toUpperCase(),
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRowInfo(IconData icon, String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade500),
          const SizedBox(width: 8),
          Text(
            '$label:',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              value ?? '-',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color: Color(0xFF334155),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPagination() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: _currentPage > 1
                ? () {
                    HapticFeedback.lightImpact();
                    _loadData(page: _currentPage - 1);
                  }
                : null,
          ),
          Text(
            '$_currentPage / $_totalPages',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right_rounded),
            onPressed: _currentPage < _totalPages
                ? () {
                    HapticFeedback.lightImpact();
                    _loadData(page: _currentPage + 1);
                  }
                : null,
          ),
        ],
      ),
    );
  }
}
