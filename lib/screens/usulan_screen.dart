import 'package:flutter/material.dart';
import '../services/usulan_service.dart';
import 'usulan_detail_screen.dart';
import 'usulan_form_screen.dart';
import 'lpj_pengusul_screen.dart';
import '../utils/format_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UsulanScreen extends StatefulWidget {
  const UsulanScreen({super.key});

  @override
  State<UsulanScreen> createState() => _UsulanScreenState();
}

class _UsulanScreenState extends State<UsulanScreen> {
  final UsulanService _usulanService = UsulanService();
  List<dynamic> _listUsulan = [];
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;
  String _errorMessage = '';
  String _roleUser = '';

  // Pagination
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalItems = 0;

  // Filter
  String _filterStatus = '';
  final TextEditingController _searchCtrl = TextEditingController();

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
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final result = await _usulanService.fetchDaftarUsulan(
      page: page,
      search: _searchCtrl.text,
      status: _filterStatus,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
        _roleUser = result['role'] ?? '';
        if (result['success']) {
          _listUsulan = result['data'] as List<dynamic>;
          final rawStats = result['stats'];
          _stats = rawStats != null ? Map<String, dynamic>.from(rawStats) : {};
          final pagination =
              result['pagination'] as Map<String, dynamic>? ?? {};
          _currentPage = pagination['current'] ?? 1;
          _totalPages = pagination['total_pages'] ?? 1;
          _totalItems = pagination['total_items'] ?? _listUsulan.length;
        } else {
          _errorMessage = result['message'];
        }
      });
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'disetujui':
        return Colors.green;
      case 'diajukan':
        return Colors.blue;
      case 'revisi':
        return Colors.orange;
      case 'ditolak':
        return Colors.red;
      case 'draft':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'disetujui':
        return Icons.check_circle;
      case 'diajukan':
        return Icons.send;
      case 'revisi':
        return Icons.autorenew;
      case 'ditolak':
        return Icons.cancel;
      default:
        return Icons.drafts;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Data Pengajuan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _loadData(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter hanya untuk Pengusul
          if (_roleUser == 'Pengusul') _buildSearchFilter(),

          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.indigo),
                  )
                : _errorMessage.isNotEmpty
                ? _buildError()
                : RefreshIndicator(
                    onRefresh: () => _loadData(),
                    child: ListView(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      children: [
                        if (_stats.isNotEmpty) _buildStatsRow(),
                        if (_stats.isNotEmpty) const SizedBox(height: 16),

                        // Info total data
                        if (_totalItems > 0)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Text(
                              'Menampilkan $_totalItems usulan kegiatan',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),

                        if (_listUsulan.isEmpty)
                          _buildEmpty()
                        else
                          ..._listUsulan.map(
                            (item) => Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: _buildCard(item),
                            ),
                          ),

                        if (_totalPages > 1) _buildPagination(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchFilter() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Cari nama kegiatan...',
              prefixIcon: const Icon(Icons.search, color: Colors.indigo),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchCtrl.clear();
                        _loadData();
                      },
                    )
                  : null,
            ),
            onSubmitted: (_) => _loadData(),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('Semua', ''),
                _buildFilterChip('Draft', 'Draft'),
                _buildFilterChip('Diajukan', 'Diajukan'),
                _buildFilterChip('Disetujui', 'Disetujui'),
                _buildFilterChip('Revisi', 'Revisi'),
                _buildFilterChip('Ditolak', 'Ditolak'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filterStatus == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : Colors.grey.shade700,
          ),
        ),
        selected: isSelected,
        onSelected: (_) {
          setState(() => _filterStatus = value);
          _loadData();
        },
        selectedColor: Colors.indigo,
        backgroundColor: Colors.grey.shade100,
        checkmarkColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? Colors.indigo : Colors.grey.shade300,
          ),
        ),
      ),
    );
  }

  // 👇 PERBAIKAN: Statistik dibuat bisa di-scroll horizontal agar tidak sempit 👇
  Widget _buildStatsRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildStatChip(
            'Total',
            '${_stats['total'] ?? 0}',
            Colors.blue,
            Icons.analytics,
          ),
          const SizedBox(width: 12),
          _buildStatChip(
            'Diajukan',
            '${_stats['diajukan'] ?? 0}',
            Colors.indigo,
            Icons.send,
          ),
          const SizedBox(width: 12),
          _buildStatChip(
            'Disetujui',
            '${_stats['disetujui'] ?? 0}',
            Colors.green,
            Icons.check_circle,
          ),
          const SizedBox(width: 12),
          _buildStatChip(
            'Revisi',
            '${_stats['revisi'] ?? 0}',
            Colors.orange,
            Icons.autorenew,
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      width: 110, // Lebar tetap agar seragam
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 20),
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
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
            onPressed: _currentPage > 1
                ? () => _loadData(page: _currentPage - 1)
                : null,
            icon: const Icon(Icons.chevron_left),
            color: Colors.indigo,
            style: IconButton.styleFrom(
              backgroundColor: Colors.indigo.withOpacity(0.1),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            'Halaman $_currentPage dari $_totalPages',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(width: 16),
          IconButton(
            onPressed: _currentPage < _totalPages
                ? () => _loadData(page: _currentPage + 1)
                : null,
            icon: const Icon(Icons.chevron_right),
            color: Colors.indigo,
            style: IconButton.styleFrom(
              backgroundColor: Colors.indigo.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage,
              style: const TextStyle(color: Colors.red, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // 👇 PERBAIKAN: Empty State lebih cantik 👇
  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 60, bottom: 40),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.folder_open,
                size: 64,
                color: Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum Ada Pengajuan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Data usulan kegiatan yang kamu buat\nakan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(dynamic item) {
    final status = item['status_terkini'] ?? 'Draft';
    final color = _getStatusColor(status);
    final isRevisi = status == 'Revisi';
    final isDraft = status == 'Draft';
    final isDitolak = status == 'Ditolak';

    return Card(
      // Warna border khusus untuk Revisi atau Ditolak agar menonjol
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isRevisi
              ? Colors.orange.shade300
              : (isDitolak ? Colors.red.shade300 : Colors.grey.shade200),
          width: isRevisi || isDitolak ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => UsulanDetailScreen(usulanId: item['id']),
            ),
          ).then((_) => _loadData(page: _currentPage));
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '#${item['id'] ?? '-'}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade700,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_getStatusIcon(status), size: 14, color: color),
                        const SizedBox(width: 4),
                        Text(
                          status,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                item['nama_kegiatan']?.toString() ?? '-',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet,
                    size: 16,
                    color: Colors.green.shade600,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    FormatHelper.rupiahFull(item['nominal_pencairan']),
                    style: TextStyle(
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              if (item['tanggal_mulai'] != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${FormatHelper.tanggalWaktu(item['tanggal_mulai'])} s/d ${FormatHelper.tanggalWaktu(item['tanggal_selesai'])}',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],

              // Tombol aksi untuk Pengusul
              if (_roleUser == 'Pengusul' &&
                  (isRevisi || isDraft || isDitolak)) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1),
                ),

                if (isRevisi || isDraft)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                UsulanFormScreen(usulanId: item['id']),
                          ),
                        );
                        if (result == true) _loadData(page: _currentPage);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isRevisi
                            ? Colors.orange
                            : Colors.indigo,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: Icon(isRevisi ? Icons.edit : Icons.send, size: 16),
                      label: Text(
                        isRevisi
                            ? 'Perbaiki Revisi & Ajukan'
                            : 'Lanjutkan Edit & Ajukan',
                      ),
                    ),
                  ),

                if (isDitolak)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _konfirmasiHapus(item['id']),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                      icon: const Icon(Icons.delete, size: 16),
                      label: const Text('Hapus Usulan Ini'),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _konfirmasiHapus(int usulanId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Usulan'),
        content: const Text('Yakin ingin menghapus usulan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final prefs = await SharedPreferences.getInstance() as dynamic;
    } catch (_) {}

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Buka detail untuk hapus usulan ini'),
        backgroundColor: Colors.orange,
      ),
    );
  }
}
