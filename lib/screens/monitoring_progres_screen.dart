import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    if (page == 1)
      setState(() => _isLoading = true);
    else
      setState(() => _isFetchingMore = true);

    final result = await _service.fetchMonitoring(page: page);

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

          if (page == 1 || isRefresh)
            _listUsulan = dataArray;
          else
            _listUsulan.addAll(dataArray);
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

  // WIDGET TRACKING PAKET (Horizontal Stepper)
  Widget _buildStatusStepper(
    String title,
    String? statusText,
    String? date, {
    bool isLast = false,
  }) {
    bool isAcc =
        statusText?.toUpperCase() == 'ACC' ||
        statusText?.toUpperCase() == 'SELESAI' ||
        statusText?.toUpperCase() == 'DISETUJUI';
    bool isPending = statusText?.toLowerCase().contains('menunggu') ?? false;

    Color nodeColor = isAcc
        ? Colors.green
        : (isPending ? Colors.orange : Colors.grey.shade300);
    IconData nodeIcon = isAcc
        ? Icons.check_circle_rounded
        : (isPending
              ? Icons.run_circle_rounded
              : Icons.radio_button_unchecked_rounded);

    return Expanded(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 2,
                  color: isAcc ? Colors.green : Colors.grey.shade200,
                ),
              ),
              Icon(nodeIcon, color: nodeColor, size: 20),
              Expanded(
                child: Container(
                  height: 2,
                  color: isLast
                      ? Colors.transparent
                      : (isAcc ? Colors.green : Colors.grey.shade200),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF0F172A),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            statusText ?? 'Belum',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: nodeColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (date != null && date.isNotEmpty)
            Text(
              date,
              style: TextStyle(
                fontSize: 8,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Monitoring Progres',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
        ),
        backgroundColor: const Color(0xFFC2410C), // Orange 700
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              _loadData(page: 1, isRefresh: true);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (!_isLoading && _totalItems > 0 && _currentPage == 1)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.radar_rounded,
                        size: 16,
                        color: Color(0xFFC2410C),
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Pelacakan Lintas Unit',
                        style: TextStyle(
                          color: Color(0xFF475569),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Total Usulan: $_totalItems',
                      style: TextStyle(
                        color: Colors.orange.shade800,
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          Expanded(
            child: _isLoading && _currentPage == 1
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFFC2410C)),
                  )
                : _listUsulan.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.location_off_rounded,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Belum ada usulan',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          'Usulan yang diajukan akan dilacak di sini.',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    color: const Color(0xFFC2410C),
                    onRefresh: () => _loadData(page: 1, isRefresh: true),
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: _listUsulan.length + (_isFetchingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _listUsulan.length)
                          return const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFFC2410C),
                              ),
                            ),
                          );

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

                        // LOGIKA STATUS AKHIR DINAMIS
                        String statusAkhirDinamis =
                            item['status_terkini'] ?? '-';
                        Color bgColor = Colors.indigo.shade50;
                        Color textColor = Colors.indigo.shade700;

                        if (statusLpj == 'Disetujui') {
                          statusAkhirDinamis = 'Selesai';
                          bgColor = const Color(0xFF0F172A);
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
                          textColor = Colors.purple.shade700;
                        }

                        return Card(
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: Colors.grey.shade200,
                              width: 1.5,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            namaKegiatan,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 14,
                                              color: Color(0xFF0F172A),
                                              height: 1.3,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            FormatHelper.rupiahFull(nominal),
                                            style: const TextStyle(
                                              color: Colors.green,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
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
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 20),
                                  child: Divider(
                                    height: 1,
                                    color: Color(0xFFF1F5F9),
                                  ),
                                ),
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.route_rounded,
                                      size: 14,
                                      color: Color(0xFF64748B),
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Tracking Birokrasi:',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF475569),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildStatusStepper(
                                      'VERIF',
                                      statusVerif,
                                      tglVerif.split(',').first,
                                    ),
                                    _buildStatusStepper(
                                      'PPK',
                                      statusPpk,
                                      tglPpk.split(',').first,
                                    ),
                                    _buildStatusStepper(
                                      'WD2',
                                      statusWd2,
                                      tglWd2.split(',').first,
                                    ),
                                    _buildStatusStepper(
                                      'CAIR',
                                      statusCair,
                                      tglCair.split(',').first,
                                    ),
                                    _buildStatusStepper(
                                      'LPJ',
                                      statusLpj,
                                      tglLpj.split(',').first,
                                      isLast: true,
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
