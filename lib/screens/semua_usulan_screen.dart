import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/admin_service.dart';
import '../utils/format_helper.dart';
import 'usulan_detail_screen.dart'; // 👇 IMPORT LAYAR PDF PREVIEW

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

  // 👇 LOGIKA ASLI UNTUK MEMBUKA PREVIEW PDF 👇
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
            builder: (context) => PdfPreviewScreen(
              title: title,
              pdfUrl: pdfUrl,
            ), // Pastikan ini mengarah ke class yg benar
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
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Semua Usulan',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
        ),
        backgroundColor: const Color(0xFF3730A3), // Indigo 800
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Header & Pencarian
          Container(
            padding: const EdgeInsets.all(20),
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
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Cari judul usulan...',
                hintStyle: const TextStyle(fontSize: 13),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF3730A3)),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          _loadData(page: 1, isRefresh: true);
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
                _loadData(page: 1, isRefresh: true);
              },
            ),
          ),

          if (_totalItems > 0 && !_isLoading && _currentPage == 1)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              color: const Color(0xFFF8FAFC),
              child: Text(
                'Total Keseluruhan: $_totalItems usulan',
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),

          // Daftar Data
          Expanded(
            child: _isLoading && _currentPage == 1
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF3730A3)),
                  )
                : _listUsulan.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.folder_off_rounded,
                          size: 64,
                          color: Colors.indigo.shade200,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Data Kosong',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                        const Text(
                          'Tidak ada usulan yang ditemukan.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    color: const Color(0xFF3730A3),
                    onRefresh: () => _loadData(page: 1, isRefresh: true),
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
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

                        // 👇 LOGIKA STATUS DINAMIS ASLI MILIKMU 👇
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
                          bgColor = Colors.teal.shade50;
                          textColor = Colors.teal.shade700;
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
                          textColor = Colors.purple.shade700;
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
                              bgColor = Colors.amber.shade50;
                              textColor = Colors.amber.shade800;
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

                        // 👇 UI CARD ELEGAN BARU 👇
                        return Card(
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: Colors.grey.shade200,
                              width: 1.5,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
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
                                        color: bgColor,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        statusAkhirDinamis,
                                        style: TextStyle(
                                          color: textColor,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 10,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                _buildInfoRow(
                                  Icons.person_rounded,
                                  item['nama_pengusul'] ??
                                      item['username'] ??
                                      '-',
                                ),
                                _buildInfoRow(
                                  Icons.school_rounded,
                                  item['nama_jurusan'] ?? 'Umum/Pusat',
                                ),
                                _buildInfoRow(
                                  Icons.calendar_month_rounded,
                                  item['tanggal_mulai'] != null
                                      ? FormatHelper.tanggalWaktu(
                                          item['tanggal_mulai'],
                                        )
                                      : '-',
                                ),

                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 14),
                                  child: Divider(
                                    height: 1,
                                    color: Color(0xFFE2E8F0),
                                  ),
                                ),

                                // 👇 KUMPULAN TOMBOL DOKUMEN 👇
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  physics: const BouncingScrollPhysics(),
                                  child: Row(
                                    children: [
                                      _buildPdfButton(
                                        'KAK',
                                        Colors.red,
                                        () =>
                                            _lihatPdf('KAK', 'kak', item['id']),
                                      ),
                                      const SizedBox(width: 10),
                                      _buildPdfButton(
                                        'RAB',
                                        Colors.green,
                                        () =>
                                            _lihatPdf('RAB', 'rab', item['id']),
                                      ),
                                      if (showDokumenFinal) ...[
                                        const SizedBox(width: 10),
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

  // WIDGET INFO ROW (Ikon & Teks)
  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF64748B)), // Slate 500
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Color(0xFF475569),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET TOMBOL PDF ELEGAN (Menyesuaikan Screenshot)
  Widget _buildPdfButton(
    String label,
    MaterialColor color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: color.shade50, // Latar belakang sangat tipis
          border: Border.all(
            color: color.shade300,
            width: 1.5,
          ), // Garis pinggir tegas
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.picture_as_pdf_rounded, size: 16, color: color.shade700),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: color.shade700,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
