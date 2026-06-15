import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/admin_service.dart';
import '../utils/format_helper.dart';
import 'usulan_detail_screen.dart'; // 👇 IMPORT LAYAR PDF PREVIEW DARI SINI

class SemuaUsulanScreen extends StatefulWidget {
  const SemuaUsulanScreen({super.key});

  @override
  State<SemuaUsulanScreen> createState() => _SemuaUsulanScreenState();
}

class _SemuaUsulanScreenState extends State<SemuaUsulanScreen> {
  final AdminService _service = AdminService();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

  List<dynamic> _listUsulan = [];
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

    final result = await _service.fetchSemuaUsulan(
      search: _searchCtrl.text,
      page: page,
    );

    if (mounted) {
      setState(() {
        if (result['status'] == 'success') {
          final dataArray = result['data'] is List
              ? result['data']
              : (result['data']?['data'] ?? []);
          final pagination = result['pagination'] ?? {};

          if (pagination.isNotEmpty) {
            _currentPage =
                int.tryParse(pagination['current']?.toString() ?? '1') ?? 1;
            _totalPages =
                int.tryParse(pagination['total_pages']?.toString() ?? '1') ?? 1;
            _totalItems =
                int.tryParse(pagination['total_items']?.toString() ?? '0') ??
                dataArray.length;
          } else {
            _currentPage = 1;
            _totalPages = 1;
            _totalItems = dataArray.length;
          }

          if (page == 1 || isRefresh) {
            _listUsulan = dataArray;
          } else {
            _listUsulan.addAll(dataArray);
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

  // 👇 LOGIKA BARU UNTUK MEMBUKA PREVIEW PDF 👇
  Future<void> _lihatPdf(String title, String endpoint, dynamic id) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final String baseUrl = 'http://10.0.2.2:8000/api';
      final String pdfUrl = '$baseUrl/pdf/$endpoint?id=$id&token=$token';

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                PdfPreviewScreen(title: title, pdfUrl: pdfUrl),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal membuka preview PDF.'),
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
          'Semua Usulan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.indigo[700],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Cari judul usulan...',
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
                'Total Keseluruhan: $_totalItems usulan',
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
                    child: CircularProgressIndicator(color: Colors.indigo[700]),
                  )
                : _listUsulan.isEmpty
                ? const Center(child: Text('Tidak ada usulan ditemukan.'))
                : RefreshIndicator(
                    onRefresh: () => _loadData(page: 1, isRefresh: true),
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: _listUsulan.length + (_isFetchingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _listUsulan.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        final item = _listUsulan[index];

                        final statusVerif = item['status_terkini'] ?? 'Belum';
                        final statusPpk =
                            item['pengajuan_status_ppk'] ?? 'Belum';
                        final statusWd2 =
                            item['pengajuan_status_wd2'] ?? 'Belum';
                        final totalCair =
                            double.tryParse(
                              item['total_sudah_cair']?.toString() ?? '0',
                            ) ??
                            0.0;
                        final statusCair = totalCair > 0 ? 'Selesai' : 'Belum';
                        final statusLpj = item['lpj_status'] ?? 'Belum';

                        String statusAkhirDinamis =
                            item['status_terkini'] ?? '-';
                        Color bgColor = Colors.indigo.shade50;
                        Color textColor = Colors.indigo.shade700;

                        if (statusLpj == 'Disetujui') {
                          statusAkhirDinamis = 'Selesai';
                          bgColor = Colors.black87;
                          textColor = Colors.white;
                        } else if (statusCair == 'Selesai') {
                          statusAkhirDinamis = 'LPJ Wajib Upload';
                          bgColor = Colors.orange.shade50;
                          textColor = Colors.orange.shade800;
                        } else if (statusWd2 == 'Disetujui') {
                          statusAkhirDinamis = 'Siap Pencairan';
                          bgColor = Colors.cyan.shade50;
                          textColor = Colors.cyan.shade800;
                        } else if (statusPpk == 'Disetujui' &&
                            statusWd2 != 'Disetujui') {
                          statusAkhirDinamis = 'Menunggu WD2';
                          bgColor = Colors.deepPurple.shade50;
                          textColor = Colors.deepPurple.shade700;
                        } else if (statusVerif == 'Disetujui' &&
                            statusPpk != 'Disetujui') {
                          statusAkhirDinamis = 'Menunggu PPK';
                          bgColor = Colors.purple.shade50;
                          textColor = Colors.purple.shade500;
                        } else {
                          switch (statusVerif.toLowerCase()) {
                            case 'disetujui':
                              bgColor = Colors.green.shade50;
                              textColor = Colors.green.shade700;
                              break;
                            case 'diajukan':
                              bgColor = Colors.blue.shade50;
                              textColor = Colors.blue.shade700;
                              break;
                            case 'revisi':
                              bgColor = Colors.orange.shade50;
                              textColor = Colors.orange.shade800;
                              break;
                            case 'ditolak':
                              bgColor = Colors.red.shade50;
                              textColor = Colors.red.shade700;
                              break;
                          }
                        }

                        bool showDokumenFinal =
                            (statusLpj == 'Disetujui' ||
                            statusAkhirDinamis == 'Selesai');

                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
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
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: bgColor,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        statusAkhirDinamis,
                                        style: TextStyle(
                                          color: textColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                _buildInfoRow(
                                  Icons.person,
                                  item['nama_pengusul'] ??
                                      item['username'] ??
                                      '-',
                                ),
                                _buildInfoRow(
                                  Icons.school,
                                  item['nama_jurusan'] ?? 'Umum/Pusat',
                                ),
                                _buildInfoRow(
                                  Icons.calendar_today,
                                  item['tanggal_mulai'] != null
                                      ? FormatHelper.tanggalWaktu(
                                          item['tanggal_mulai'],
                                        )
                                      : '-',
                                ),

                                const Divider(height: 24),

                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      // 👇 TOMBOL MENGGUNAKAN LOGIKA PREVIEW BARU 👇
                                      _buildPdfButton(
                                        'KAK',
                                        Colors.red,
                                        () =>
                                            _lihatPdf('KAK', 'kak', item['id']),
                                      ),
                                      const SizedBox(width: 8),
                                      _buildPdfButton(
                                        'RAB',
                                        Colors.green,
                                        () =>
                                            _lihatPdf('RAB', 'rab', item['id']),
                                      ),

                                      if (showDokumenFinal) ...[
                                        const SizedBox(width: 8),
                                        _buildPdfButton(
                                          'DOKUMEN FINAL',
                                          Colors.blue,
                                          () => _lihatPdf(
                                            'Dokumen Final',
                                            'berita_acara',
                                            item['id'],
                                          ),
                                        ),
                                      ],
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
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.grey[600]),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: Colors.grey[700], fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPdfButton(String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          border: Border.all(color: color.withOpacity(0.5)),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Icon(Icons.picture_as_pdf, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
