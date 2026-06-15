import 'package:flutter/material.dart';
import '../services/pengajuan_service.dart';
import '../utils/format_helper.dart';

class MonitoringProgresScreen extends StatefulWidget {
  const MonitoringProgresScreen({super.key});

  @override
  State<MonitoringProgresScreen> createState() =>
      _MonitoringProgresScreenState();
}

class _MonitoringProgresScreenState extends State<MonitoringProgresScreen> {
  final PengajuanService _service = PengajuanService();
  final ScrollController _scrollController = ScrollController();

  List<dynamic> _listUsulan = [];
  bool _isLoading = true;
  bool _isFetchingMore = false;

  // Variabel Paginasi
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

    final result = await _service.fetchMonitoring(page: page);

    if (mounted) {
      setState(() {
        if (result['status'] == 'success') {
          // Tangkap array datanya secara eksplisit
          final dataArray = result['data'] is List
              ? result['data']
              : (result['data']?['data'] ?? []);

          // Tangkap informasi paginasinya (berada di luar 'data' pada API milikmu)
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
            // Fallback jika tidak ada paginasi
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

  Widget _buildStatusBadge(String title, String? statusText, String? date) {
    bool isAcc =
        statusText?.toUpperCase() == 'ACC' ||
        statusText?.toUpperCase() == 'SELESAI' ||
        statusText?.toUpperCase() == 'DISETUJUI';
    bool isPending = statusText?.toLowerCase().contains('menunggu') ?? false;

    Color bgColor = isAcc
        ? Colors.green.shade50
        : (isPending ? Colors.orange.shade50 : Colors.grey.shade100);
    Color textColor = isAcc
        ? Colors.green.shade700
        : (isPending ? Colors.orange.shade800 : Colors.grey.shade600);

    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: textColor.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              statusText ?? 'Belum',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (date != null && date.isNotEmpty)
              Text(
                date,
                style: TextStyle(fontSize: 8, color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Monitoring Progres',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.orange[700],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // 👇 Header Total Usulan seperti di Web 👇
          if (!_isLoading && _totalItems > 0 && _currentPage == 1)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              color: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pelacakan real-time status usulan',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Text(
                      'Total Usulan: $_totalItems',
                      style: TextStyle(
                        color: Colors.orange.shade800,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          Expanded(
            child: _isLoading && _currentPage == 1
                ? Center(
                    child: CircularProgressIndicator(color: Colors.orange[700]),
                  )
                : _listUsulan.isEmpty
                ? const Center(child: Text('Belum ada usulan yang diajukan.'))
                : RefreshIndicator(
                    onRefresh: () => _loadData(page: 1, isRefresh: true),
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(12),
                      itemCount: _listUsulan.length + (_isFetchingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _listUsulan.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        final item = _listUsulan[index];
                        final namaKegiatan =
                            item['nama_kegiatan'] ??
                            item['detail_kegiatan'] ??
                            '-';
                        final nominal =
                            double.tryParse(
                              item['nominal_pencairan']?.toString() ?? '0',
                            ) ??
                            0.0;

                        // Variabel Status dari masing-masing tahap
                        final statusVerif = item['status_terkini'] ?? 'Belum';
                        final tglVerif = item['created_at'] != null
                            ? FormatHelper.tanggalWaktu(item['created_at'])
                            : '';
                        final statusPpk =
                            item['pengajuan_status_ppk'] ?? 'Belum';
                        final tglPpk = item['tgl_pengajuan_ppk'] != null
                            ? FormatHelper.tanggalWaktu(
                                item['tgl_pengajuan_ppk'],
                              )
                            : '';
                        final statusWd2 =
                            item['pengajuan_status_wd2'] ?? 'Belum';
                        final tglWd2 = item['tgl_status_wd2'] != null
                            ? FormatHelper.tanggalWaktu(item['tgl_status_wd2'])
                            : '';
                        final totalCair =
                            double.tryParse(
                              item['total_sudah_cair']?.toString() ?? '0',
                            ) ??
                            0.0;
                        final statusCair = totalCair > 0 ? 'Selesai' : 'Belum';
                        final tglCair = item['tgl_cair_pertama'] != null
                            ? FormatHelper.tanggalWaktu(
                                item['tgl_cair_pertama'],
                              )
                            : '';
                        final statusLpj = item['lpj_status'] ?? 'Belum';
                        final tglLpj = item['tgl_batas_lpj'] != null
                            ? FormatHelper.tanggalWaktu(item['tgl_batas_lpj'])
                            : '';

                        // 👇 LOGIKA STATUS AKHIR DINAMIS (Persis seperti versi Web) 👇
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
                        }

                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 16),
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
                                        namaKegiatan,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    // 👇 KOTAK STATUS AKHIR YANG SUDAH DI-UPGRADE 👇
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
                                Text(
                                  FormatHelper.rupiahFull(nominal),
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Divider(height: 24),
                                const Text(
                                  'Progres Persetujuan:',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildStatusBadge(
                                      'VERIF',
                                      statusVerif,
                                      tglVerif.split(',').first,
                                    ),
                                    _buildStatusBadge(
                                      'PPK',
                                      statusPpk,
                                      tglPpk.split(',').first,
                                    ),
                                    _buildStatusBadge(
                                      'WD2',
                                      statusWd2,
                                      tglWd2.split(',').first,
                                    ),
                                    _buildStatusBadge(
                                      'CAIR',
                                      statusCair,
                                      tglCair.split(',').first,
                                    ),
                                    _buildStatusBadge(
                                      'LPJ',
                                      statusLpj,
                                      tglLpj.split(',').first,
                                    ),
                                  ],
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
}
