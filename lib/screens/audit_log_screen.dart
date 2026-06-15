import 'package:flutter/material.dart';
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
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

  List<dynamic> _logs = [];
  bool _isLoading = true;
  bool _isFetchingMore = false;

  int _currentPage = 1;
  int _totalPages = 1;
  int _totalItems = 0;

  @override
  void initState() {
    super.initState();
    _loadData(page: 1);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 50) {
      if (!_isLoading && !_isFetchingMore && _currentPage < _totalPages) {
        _loadData(page: _currentPage + 1);
      }
    }
  }

  Future<void> _loadData({required int page, bool isRefresh = false}) async {
    if (page == 1) {
      setState(() => _isLoading = true);
    } else {
      setState(() => _isFetchingMore = true);
    }

    final result = await _service.fetchLogs(
      search: _searchCtrl.text,
      page: page,
    );

    if (mounted) {
      setState(() {
        if (result['status'] == 'success') {
          final responseData = result['data'];
          List<dynamic> newData = [];

          if (responseData is List) {
            newData = responseData;
            _currentPage = 1;
            _totalPages = 1;
            _totalItems = newData.length;
          } else if (responseData is Map<String, dynamic>) {
            newData = responseData['data'] ?? [];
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
          }

          if (page == 1 || isRefresh) {
            _logs = newData;
          } else {
            _logs.addAll(newData);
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
        _isFetchingMore = false;
      });
    }
  }

  Future<void> _clearLogs() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bersihkan Log'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus SELURUH riwayat log sistem? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya, Hapus Semua'),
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
        _loadData(page: 1, isRefresh: true);
      }
    }
  }

  // 👇 FUNGSI EXPORT CSV MENGGUNAKAN URL LAUNCHER 👇
  Future<void> _exportCsv() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      // Trik ninja injeksi token agar langsung terunduh tanpa login
      final String baseUrl = 'http://10.0.2.2:8000/api';
      final url = Uri.parse('$baseUrl/audit-log/export?token=$token');

      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal mengunduh CSV.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Log Audit Sistem',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blueGrey[800],
        foregroundColor: Colors.white,
        actions: [
          // 👇 TOMBOL EXPORT CSV BARU 👇
          IconButton(
            icon: const Icon(Icons.file_download),
            tooltip: 'Export ke CSV',
            onPressed: _exportCsv,
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Bersihkan Semua Log',
            onPressed: _clearLogs,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Cari aktivitas atau nama user...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          _loadData(page: 1, isRefresh: true);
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
              onSubmitted: (_) => _loadData(page: 1, isRefresh: true),
            ),
          ),

          if (_totalItems > 0 && !_isLoading && _currentPage == 1)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Menampilkan $_totalItems aktivitas',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

          Expanded(
            child: _isLoading && _currentPage == 1
                ? Center(
                    child: CircularProgressIndicator(
                      color: Colors.blueGrey[800],
                    ),
                  )
                : _logs.isEmpty
                ? const Center(child: Text('Tidak ada log aktivitas.'))
                : RefreshIndicator(
                    onRefresh: () => _loadData(page: 1, isRefresh: true),
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: _logs.length + (_isFetchingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _logs.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        final log = _logs[index];
                        return Card(
                          elevation: 1,
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blueGrey.shade100,
                              child: Icon(
                                Icons.history,
                                color: Colors.blueGrey.shade800,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              log['aksi'] ?? '-',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  'User: ${log['nama'] ?? log['username'] ?? 'Sistem'}',
                                  style: TextStyle(
                                    color: Colors.grey[800],
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  'IP: ${log['ip_address'] ?? '-'}',
                                  style: const TextStyle(
                                    color: Colors.blue,
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  log['created_at'] != null
                                      ? FormatHelper.tanggalWaktu(
                                          log['created_at'],
                                        )
                                      : '-',
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                            isThreeLine: true,
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
