import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/bendahara_service.dart';
import '../utils/format_helper.dart';

class PencairanScreen extends StatefulWidget {
  const PencairanScreen({super.key});

  @override
  State<PencairanScreen> createState() => _PencairanScreenState();
}

class _PencairanScreenState extends State<PencairanScreen>
    with SingleTickerProviderStateMixin {
  final BendaharaService _service = BendaharaService();
  late TabController _tabController;

  // Pencairan
  List<dynamic> _listPencairan = [];
  Map<String, dynamic> _statistikPencairan = {};
  bool _isLoadingPencairan = true;
  int _currentPagePencairan = 1;
  int _totalPagesPencairan = 1;
  String _filterStatusPencairan = '';
  final _searchPencairanCtrl = TextEditingController();

  // LPJ
  List<dynamic> _listLpj = [];
  bool _isLoadingLpj = true;
  int _currentPageLpj = 1;
  int _totalPagesLpj = 1;
  final _searchLpjCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) HapticFeedback.lightImpact();
    });
    _loadPencairan();
    _loadLpj();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchPencairanCtrl.dispose();
    _searchLpjCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPencairan({int page = 1}) async {
    setState(() => _isLoadingPencairan = true);
    final result = await _service.fetchPencairan(
      page: page,
      q: _searchPencairanCtrl.text,
      status: _filterStatusPencairan,
    );
    if (mounted) {
      setState(() {
        if (result['status'] == 'success') {
          final data = result['data']['data'] ?? {};
          final pData = data['pencairan'];
          _listPencairan = pData is List ? pData : (pData?['data'] ?? []);
          _statistikPencairan = data['statistik'] ?? {};
          _currentPagePencairan = data['pagination']?['current'] ?? 1;
          _totalPagesPencairan = data['pagination']?['total_pages'] ?? 1;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message']),
              backgroundColor: Colors.red,
            ),
          );
        }
        _isLoadingPencairan = false;
      });
    }
  }

  Future<void> _loadLpj({int page = 1}) async {
    setState(() => _isLoadingLpj = true);
    final result = await _service.fetchLpj(page: page, q: _searchLpjCtrl.text);
    if (mounted) {
      setState(() {
        if (result['status'] == 'success') {
          final data = result['data']['data'] ?? {};
          final lData = data['lpj'];
          _listLpj = lData is List ? lData : (lData?['data'] ?? []);
          _currentPageLpj = data['pagination']?['current'] ?? 1;
          _totalPagesLpj = data['pagination']?['total_pages'] ?? 1;
        }
        _isLoadingLpj = false;
      });
    }
  }

  Future<void> _prosesPencairan(dynamic item) async {
    HapticFeedback.mediumImpact();
    final TextEditingController nominalCtrl = TextEditingController();
    bool isProcessing = false;
    final sisaDana =
        (double.tryParse(item['nominal_pencairan']?.toString() ?? '0') ?? 0) -
        (double.tryParse(item['total_dicairkan']?.toString() ?? '0') ?? 0);

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          titlePadding: const EdgeInsets.all(0),
          title: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.teal.shade50,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.payments_rounded, color: Colors.teal.shade700),
                const SizedBox(width: 10),
                Text(
                  'Proses Pencairan',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Colors.teal.shade900,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['nama_kegiatan'] ?? '-',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total RAB:',
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                        Text(
                          FormatHelper.rupiah(item['nominal_pencairan']),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Sudah Cair:',
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                        Text(
                          FormatHelper.rupiah(item['total_dicairkan']),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(height: 1),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'SISA DANA:',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          FormatHelper.rupiah(sisaDana),
                          style: TextStyle(
                            color: Colors.teal.shade700,
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Nominal Pencairan (Rp):',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nominalCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                decoration: InputDecoration(
                  prefixText: 'Rp ',
                  prefixStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    fontSize: 16,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.teal, width: 2),
                  ),
                  contentPadding: const EdgeInsets.all(16),
                ),
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          actions: [
            TextButton(
              onPressed: isProcessing ? null : () => Navigator.pop(context),
              child: const Text(
                'Batal',
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: isProcessing
                  ? null
                  : () async {
                      final nominal =
                          int.tryParse(
                            nominalCtrl.text
                                .replaceAll('.', '')
                                .replaceAll(',', '')
                                .replaceAll(' ', ''),
                          ) ??
                          0;
                      if (nominal <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Nominal harus lebih dari 0!'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }
                      if (nominal > sisaDana) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Nominal melebihi sisa dana (${FormatHelper.rupiah(sisaDana)})!',
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      HapticFeedback.heavyImpact();
                      setDialogState(() => isProcessing = true);
                      final result = await _service.prosesPencairan(
                        item['pengajuan_id'].toString(),
                        nominal,
                      );
                      if (mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(result['message']),
                            backgroundColor: result['status'] == 'success'
                                ? Colors.green
                                : Colors.red,
                          ),
                        );
                        if (result['status'] == 'success') _loadPencairan();
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal.shade600,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              icon: isProcessing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.send_rounded, size: 16),
              label: Text(
                isProcessing ? 'Memproses...' : 'Cairkan',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _prosesLpj(dynamic item, String aksi) async {
    HapticFeedback.mediumImpact();
    bool isProcessing = false;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(
                aksi == 'setuju'
                    ? Icons.check_circle_rounded
                    : Icons.autorenew_rounded,
                color: aksi == 'setuju' ? Colors.green : Colors.orange,
              ),
              const SizedBox(width: 10),
              Text(
                aksi == 'setuju' ? 'Setujui LPJ' : 'Kembalikan LPJ',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Text(
                  item['nama_kegiatan'] ?? '-',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                aksi == 'setuju'
                    ? 'Dokumen LPJ ini akan disahkan. Pastikan semua nota telah valid.'
                    : 'LPJ akan dikembalikan kepada pengusul untuk direvisi.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isProcessing ? null : () => Navigator.pop(context),
              child: const Text(
                'Batal',
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: isProcessing
                  ? null
                  : () async {
                      HapticFeedback.heavyImpact();
                      setDialogState(() => isProcessing = true);
                      final result = await _service.prosesLpj(
                        item['id'].toString(),
                        aksi,
                      );
                      if (mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(result['message']),
                            backgroundColor: result['status'] == 'success'
                                ? Colors.green
                                : Colors.red,
                          ),
                        );
                        if (result['status'] == 'success') _loadLpj();
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: aksi == 'setuju'
                    ? Colors.green
                    : Colors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: Text(
                aksi == 'setuju' ? 'Sah & Setujui' : 'Revisi',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusPencairanColor(String status) {
    if (status == 'Lunas') return Colors.green;
    if (status == 'Bertahap') return Colors.blue;
    return Colors.grey;
  }

  Color _getStatusLpjColor(String status) {
    if (status.toLowerCase() == 'diajukan') return Colors.blue;
    if (status.toLowerCase() == 'disetujui') return Colors.green;
    if (status.toLowerCase() == 'revisi') return Colors.orange;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Keuangan & LPJ',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
        ),
        backgroundColor: const Color(0xFF0F766E), // Teal 700
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.yellowAccent,
          indicatorWeight: 4,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
          tabs: const [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.account_balance_wallet_rounded, size: 18),
                  SizedBox(width: 8),
                  Text('Pencairan'),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_rounded, size: 18),
                  SizedBox(width: 8),
                  Text('Verifikasi LPJ'),
                ],
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        physics: const BouncingScrollPhysics(),
        children: [_buildPencairanTab(), _buildLpjTab()],
      ),
    );
  }

  Widget _buildPencairanTab() {
    return Column(
      children: [
        if (_statistikPencairan.isNotEmpty) _buildStatistikPencairan(),
        _buildSearchPencairan(),
        Expanded(
          child: _isLoadingPencairan
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF0F766E)),
                )
              : _listPencairan.isEmpty
              ? const Center(
                  child: Text(
                    'Tidak ada data pencairan',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : RefreshIndicator(
                  color: const Color(0xFF0F766E),
                  onRefresh: () => _loadPencairan(),
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: _listPencairan.length + 1,
                    itemBuilder: (context, index) {
                      if (index == _listPencairan.length)
                        return _buildPagination(
                          _currentPagePencairan,
                          _totalPagesPencairan,
                          (page) {
                            HapticFeedback.lightImpact();
                            _loadPencairan(page: page);
                          },
                        );
                      return _buildPencairanCard(_listPencairan[index]);
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildStatistikPencairan() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F766E), Color(0xFF115E59)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TOTAL DANA CAIR',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              Icon(
                Icons.credit_card_rounded,
                color: Colors.white.withOpacity(0.5),
                size: 24,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            FormatHelper.rupiahFull(_statistikPencairan['total_dana_cair']),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
              fontFamily: 'monospace',
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildStatChip(
                'Belum Cair',
                '${_statistikPencairan['total_belum_cair'] ?? 0}',
                Colors.redAccent,
              ),
              const SizedBox(width: 10),
              _buildStatChip(
                'Bertahap',
                '${_statistikPencairan['total_bertahap'] ?? 0}',
                Colors.lightBlueAccent,
              ),
              const SizedBox(width: 10),
              _buildStatChip(
                'Lunas',
                '${_statistikPencairan['total_lunas'] ?? 0}',
                Colors.greenAccent,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchPencairan() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        children: [
          TextField(
            controller: _searchPencairanCtrl,
            decoration: InputDecoration(
              hintText: 'Cari kegiatan...',
              hintStyle: const TextStyle(fontSize: 13),
              prefixIcon: const Icon(Icons.search, color: Color(0xFF0F766E)),
              suffixIcon: _searchPencairanCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchPencairanCtrl.clear();
                        _loadPencairan();
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            onSubmitted: (_) {
              HapticFeedback.selectionClick();
              _loadPencairan();
            },
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildFilterChip(
                  'Semua',
                  '',
                  Colors.teal,
                  _filterStatusPencairan,
                  (v) {
                    setState(() => _filterStatusPencairan = v);
                    _loadPencairan();
                  },
                ),
                _buildFilterChip(
                  'Belum Cair',
                  'Belum Dicairkan',
                  Colors.grey,
                  _filterStatusPencairan,
                  (v) {
                    setState(() => _filterStatusPencairan = v);
                    _loadPencairan();
                  },
                ),
                _buildFilterChip(
                  'Bertahap',
                  'Bertahap',
                  Colors.blue,
                  _filterStatusPencairan,
                  (v) {
                    setState(() => _filterStatusPencairan = v);
                    _loadPencairan();
                  },
                ),
                _buildFilterChip(
                  'Lunas',
                  'Lunas',
                  Colors.green,
                  _filterStatusPencairan,
                  (v) {
                    setState(() => _filterStatusPencairan = v);
                    _loadPencairan();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    String value,
    Color color,
    String current,
    Function(String) onTap,
  ) {
    final isSelected = current == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
        selected: isSelected,
        onSelected: (_) {
          HapticFeedback.selectionClick();
          onTap(value);
        },
        selectedColor: color,
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: isSelected ? color : Colors.grey.shade300),
        ),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  Widget _buildPencairanCard(dynamic item) {
    final status = item['status_pembayaran'] ?? 'Belum Dicairkan';
    final color = _getStatusPencairanColor(status);
    final sudahCair =
        double.tryParse(item['total_dicairkan']?.toString() ?? '0') ?? 0;
    final totalRab =
        double.tryParse(item['nominal_pencairan']?.toString() ?? '0') ?? 0;
    final progress = totalRab > 0
        ? (sudahCair / totalRab).clamp(0.0, 1.0)
        : 0.0;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200, width: 1.5),
      ),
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
                    item['nama_kegiatan'] ?? '-',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: Color(0xFF0F172A),
                      height: 1.3,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: color,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person_rounded, size: 14, color: Colors.grey),
                const SizedBox(width: 6),
                Text(
                  'Oleh ${item['username'] ?? '-'}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(height: 1, color: Color(0xFFF1F5F9)),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TOTAL RAB',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      FormatHelper.rupiahFull(item['nominal_pencairan']),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'SUDAH CAIR',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      FormatHelper.rupiahFull(item['total_dicairkan']),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F766E),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress.toDouble(),
                backgroundColor: const Color(0xFFF1F5F9),
                color: color,
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Sisa Dana: ${FormatHelper.rupiahFull(item['sisa_dana'])}',
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (status != 'Lunas') ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _prosesPencairan(item),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.send_rounded, size: 16),
                  label: const Text(
                    'Cairkan Dana',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLpjTab() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchLpjCtrl,
            decoration: InputDecoration(
              hintText: 'Cari LPJ...',
              hintStyle: const TextStyle(fontSize: 13),
              prefixIcon: const Icon(Icons.search, color: Color(0xFF0F766E)),
              suffixIcon: _searchLpjCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchLpjCtrl.clear();
                        _loadLpj();
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            onSubmitted: (_) {
              HapticFeedback.selectionClick();
              _loadLpj();
            },
          ),
        ),
        Expanded(
          child: _isLoadingLpj
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF0F766E)),
                )
              : _listLpj.isEmpty
              ? const Center(
                  child: Text(
                    'Tidak ada LPJ menunggu verifikasi',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : RefreshIndicator(
                  color: const Color(0xFF0F766E),
                  onRefresh: () => _loadLpj(),
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: _listLpj.length + 1,
                    itemBuilder: (context, index) {
                      if (index == _listLpj.length)
                        return _buildPagination(
                          _currentPageLpj,
                          _totalPagesLpj,
                          (page) {
                            HapticFeedback.lightImpact();
                            _loadLpj(page: page);
                          },
                        );
                      return _buildLpjCard(_listLpj[index]);
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildLpjCard(dynamic item) {
    final status = item['status_terkini'] ?? '-';
    final color = _getStatusLpjColor(status);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200, width: 1.5),
      ),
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
                    item['nama_kegiatan'] ?? '-',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: Color(0xFF0F172A),
                      height: 1.3,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: color,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.person_rounded, size: 14, color: Colors.grey),
                const SizedBox(width: 6),
                Text(
                  'Oleh ${item['username'] ?? '-'}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 14,
                  color: Colors.teal,
                ),
                const SizedBox(width: 6),
                Text(
                  FormatHelper.rupiah(item['nominal_dicairkan']),
                  style: const TextStyle(
                    color: Colors.teal,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            if (item['tanggal_batas_lpj'] != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_month_rounded,
                    size: 14,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Batas: ${FormatHelper.tanggalWaktu(item['tanggal_batas_lpj'])}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(height: 1, color: Color(0xFFF1F5F9)),
            ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _prosesLpj(item, 'revisi'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.orange.shade700,
                      side: BorderSide(
                        color: Colors.orange.shade300,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.autorenew_rounded, size: 16),
                    label: const Text(
                      'Revisi',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _prosesLpj(item, 'setuju'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade600,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text(
                      'Sah & Setujui',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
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

  Widget _buildPagination(int current, int total, Function(int) onTap) {
    if (total <= 1) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: current > 1 ? () => onTap(current - 1) : null,
            icon: const Icon(Icons.chevron_left_rounded),
            color: const Color(0xFF0F766E),
          ),
          Text(
            '$current / $total',
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
          IconButton(
            onPressed: current < total ? () => onTap(current + 1) : null,
            icon: const Icon(Icons.chevron_right_rounded),
            color: const Color(0xFF0F766E),
          ),
        ],
      ),
    );
  }
}
