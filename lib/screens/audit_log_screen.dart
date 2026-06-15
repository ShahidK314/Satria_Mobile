import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/audit_log_service.dart';
import '../utils/format_helper.dart';

class AuditLogScreen extends StatefulWidget {
  const AuditLogScreen({super.key});

  @override
  State<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends State<AuditLogScreen> {
  final AuditLogService _service = AuditLogService();

  // Controller untuk Filter
  final TextEditingController _userCtrl = TextEditingController();
  final TextEditingController _aksiCtrl = TextEditingController();
  final TextEditingController _tanggalCtrl = TextEditingController();

  List<dynamic> _logs = [];
  bool _isLoading = true;

  // Variabel Paginasi
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalItems = 0;

  // Status Panel Filter
  bool _isFilterExpanded = false;

  @override
  void initState() {
    super.initState();
    _loadData(page: 1);
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _aksiCtrl.dispose();
    _tanggalCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData({required int page}) async {
    setState(() => _isLoading = true);

    final result = await _service.fetchLogs(
      page: page,
      user: _userCtrl.text.trim(),
      aksi: _aksiCtrl.text.trim(),
      tanggal: _tanggalCtrl.text.trim(), // Format: YYYY-MM-DD
    );

    if (mounted) {
      setState(() {
        if (result['status'] == 'success') {
          final responseData = result['data'];

          if (responseData is Map<String, dynamic>) {
            _logs = responseData['data'] ?? [];
            _currentPage =
                int.tryParse(
                  responseData['current_page']?.toString() ??
                      responseData['current']?.toString() ??
                      '1',
                ) ??
                1;
            _totalPages =
                int.tryParse(
                  responseData['last_page']?.toString() ??
                      responseData['total_pages']?.toString() ??
                      '1',
                ) ??
                1;
            _totalItems =
                int.tryParse(
                  responseData['total']?.toString() ??
                      responseData['total_items']?.toString() ??
                      '0',
                ) ??
                0;
          } else if (responseData is List) {
            _logs = responseData;
            _currentPage = 1;
            _totalPages = 1;
            _totalItems = _logs.length;
          }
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

  // Fungsi Pilih Tanggal
  Future<void> _pilihTanggal(BuildContext context) async {
    HapticFeedback.selectionClick();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1E293B), // Navy color
              onPrimary: Colors.white,
              onSurface: Color(0xFF0F172A),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        // Format YYYY-MM-DD untuk API
        String formattedDate =
            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
        _tanggalCtrl.text = formattedDate;
      });
    }
  }

  void _resetFilter() {
    HapticFeedback.lightImpact();
    setState(() {
      _userCtrl.clear();
      _aksiCtrl.clear();
      _tanggalCtrl.clear();
    });
    _loadData(page: 1);
  }

  Future<void> _clearLogs() async {
    HapticFeedback.heavyImpact();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text(
              'Bersihkan Log',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ],
        ),
        content: const Text(
          'Apakah Anda yakin ingin menghapus SELURUH riwayat log sistem? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Ya, Hapus Semua',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      final result = await _service.clearAllLogs();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Berhasil diproses'),
            backgroundColor: result['status'] == 'success'
                ? Colors.green
                : Colors.red,
          ),
        );
        _loadData(page: 1);
      }
    }
  }

  Future<void> _exportCsv() async {
    HapticFeedback.lightImpact();
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      final String baseUrl = 'http://10.0.2.2:8000/api';
      final url = Uri.parse('$baseUrl/audit-log/export?token=$token');
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal mengunduh CSV.'),
            backgroundColor: Colors.red,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Log Audit Sistem',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
        ),
        backgroundColor: const Color(0xFF1E293B), // Navy/Slate 800
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_rounded),
            tooltip: 'Export ke CSV',
            onPressed: _exportCsv,
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep_rounded),
            tooltip: 'Bersihkan Semua Log',
            onPressed: _clearLogs,
          ),
        ],
      ),
      body: Column(
        children: [
          // PANEL FILTER (Bisa Dilipat/Expandable)
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: const Border(
                bottom: BorderSide(color: Color(0xFFE2E8F0)),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Theme(
              data: Theme.of(context).copyWith(
                dividerColor: Colors.transparent,
              ), // Hilangkan garis bawaan ExpansionTile
              child: ExpansionTile(
                initiallyExpanded: _isFilterExpanded,
                onExpansionChanged: (val) {
                  HapticFeedback.selectionClick();
                  setState(() => _isFilterExpanded = val);
                },
                leading: Icon(
                  Icons.filter_alt_rounded,
                  color: _isFilterExpanded
                      ? Colors.blue
                      : const Color(0xFF475569),
                ),
                title: const Text(
                  'Pencarian Lanjutan',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
                subtitle: Text(
                  'Filter User, Aksi, atau Tanggal',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildFilterInput(
                                'Filter User',
                                _userCtrl,
                                Icons.person_rounded,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildFilterInput(
                                'Filter Aksi',
                                _aksiCtrl,
                                Icons.settings_rounded,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            // Date Picker Input
                            Expanded(
                              flex: 2,
                              child: InkWell(
                                onTap: () => _pilihTanggal(context),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_month_rounded,
                                        size: 16,
                                        color: Color(0xFF64748B),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        _tanggalCtrl.text.isEmpty
                                            ? 'YYYY-MM-DD'
                                            : _tanggalCtrl.text,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: _tanggalCtrl.text.isEmpty
                                              ? Colors.grey.shade500
                                              : const Color(0xFF0F172A),
                                          fontWeight: _tanggalCtrl.text.isEmpty
                                              ? FontWeight.normal
                                              : FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            // Tombol Aksi
                            Expanded(
                              flex: 1,
                              child: ElevatedButton(
                                onPressed: () {
                                  HapticFeedback.mediumImpact();
                                  _loadData(page: 1);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blueAccent,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  elevation: 0,
                                ),
                                child: const Text(
                                  'Filter',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: IconButton(
                                onPressed: _resetFilter,
                                icon: const Icon(
                                  Icons.refresh_rounded,
                                  color: Colors.red,
                                ),
                                tooltip: 'Reset Filter',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_totalItems > 0 && !_isLoading)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Aktivitas: $_totalItems',
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Hal $_currentPage dari $_totalPages',
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

          // DAFTAR LOG AUDIT
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF1E293B)),
                  )
                : _logs.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.blueGrey.shade50,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.security_rounded,
                            size: 64,
                            color: Colors.blueGrey.shade300,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Sistem Aman',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Tidak ada log aktivitas mencurigakan.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    color: const Color(0xFF1E293B),
                    onRefresh: () => _loadData(page: 1),
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: _logs.length,
                      itemBuilder: (context, index) {
                        final log = _logs[index];

                        bool isWarning =
                            log['aksi'].toString().toLowerCase().contains(
                              'hapus',
                            ) ||
                            log['aksi'].toString().toLowerCase().contains(
                              'delete',
                            );

                        return Card(
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: isWarning
                                  ? Colors.red.shade100
                                  : Colors.grey.shade200,
                              width: 1,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isWarning
                                        ? Colors.red.shade50
                                        : const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    isWarning
                                        ? Icons.warning_rounded
                                        : Icons.terminal_rounded,
                                    color: isWarning
                                        ? Colors.red
                                        : const Color(0xFF475569),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        log['aksi'] ?? '-',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13,
                                          color: isWarning
                                              ? Colors.red.shade700
                                              : const Color(0xFF0F172A),
                                          height: 1.3,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.person_outline,
                                            size: 12,
                                            color: Colors.grey,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              log['nama'] ??
                                                  log['username'] ??
                                                  'Sistem',
                                              style: const TextStyle(
                                                color: Color(0xFF475569),
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.wifi_rounded,
                                            size: 12,
                                            color: Colors.blueAccent,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'IP: ${log['ip_address'] ?? '-'}',
                                            style: const TextStyle(
                                              color: Colors.blueAccent,
                                              fontSize: 11,
                                              fontFamily: 'monospace',
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            log['created_at'] != null
                                                ? FormatHelper.tanggalWaktu(
                                                    log['created_at'],
                                                  )
                                                : '-',
                                            style: const TextStyle(
                                              color: Colors.grey,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),

          // KONTROL PAGINASI BAWAH
          if (_totalPages > 1 && !_isLoading) _buildPagination(),
        ],
      ),
    );
  }

  Widget _buildFilterInput(
    String hint,
    TextEditingController controller,
    IconData icon,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.normal,
          ),
          prefixIcon: Icon(icon, size: 16, color: const Color(0xFF64748B)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildPagination() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFF1F5F9))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left_rounded, size: 28),
            color: Colors.blueAccent,
            disabledColor: Colors.grey.shade300,
            onPressed: _currentPage > 1
                ? () {
                    HapticFeedback.lightImpact();
                    _loadData(page: _currentPage - 1);
                  }
                : null,
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Halaman $_currentPage',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 13,
                color: Colors.blueAccent,
              ),
            ),
          ),
          const SizedBox(width: 10),
          IconButton(
            icon: const Icon(Icons.chevron_right_rounded, size: 28),
            color: Colors.blueAccent,
            disabledColor: Colors.grey.shade300,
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
