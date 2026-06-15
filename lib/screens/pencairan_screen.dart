import 'package:flutter/material.dart';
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

  // ================= FETCH DATA =================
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

          // Kebal JSON untuk List Pencairan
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

          // Kebal JSON untuk List LPJ
          final lData = data['lpj'];
          _listLpj = lData is List ? lData : (lData?['data'] ?? []);

          _currentPageLpj = data['pagination']?['current'] ?? 1;
          _totalPagesLpj = data['pagination']?['total_pages'] ?? 1;
        }
        _isLoadingLpj = false;
      });
    }
  }

  // ================= AKSI TOMBOL =================
  Future<void> _prosesPencairan(dynamic item) async {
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.payments, color: Colors.teal),
              SizedBox(width: 8),
              Text('Proses Pencairan'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['nama_kegiatan'] ?? '-',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Total RAB: ${FormatHelper.rupiah(item['nominal_pencairan'])}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    Text(
                      'Sudah Cair: ${FormatHelper.rupiah(item['total_dicairkan'])}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    Text(
                      'Sisa Dana: ${FormatHelper.rupiah(sisaDana)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.teal.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Nominal Pencairan (Rp):',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: nominalCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Masukkan nominal...',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isProcessing ? null : () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton.icon(
              onPressed: isProcessing
                  ? null
                  : () async {
                      setDialogState(() => isProcessing = true);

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
                        setDialogState(() => isProcessing = false);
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
                        setDialogState(() => isProcessing = false);
                        return;
                      }

                      // Tembak API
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
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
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
                  : const Icon(Icons.send, size: 16),
              label: Text(isProcessing ? 'Memproses...' : 'Cairkan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _prosesLpj(dynamic item, String aksi) async {
    bool isProcessing = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(
                aksi == 'setuju' ? Icons.check_circle : Icons.autorenew,
                color: aksi == 'setuju' ? Colors.green : Colors.orange,
              ),
              const SizedBox(width: 8),
              Text(aksi == 'setuju' ? 'Setujui LPJ' : 'Kembalikan LPJ'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item['nama_kegiatan'] ?? '-',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                aksi == 'setuju'
                    ? 'LPJ ini akan disetujui. Lanjutkan?'
                    : 'LPJ akan dikembalikan untuk direvisi.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isProcessing ? null : () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: isProcessing
                  ? null
                  : () async {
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
              ),
              child: Text(aksi == 'setuju' ? 'Setujui' : 'Kembalikan'),
            ),
          ],
        ),
      ),
    );
  }

  // ================= UI HELPER =================
  Color _getStatusPencairanColor(String status) {
    switch (status) {
      case 'Lunas':
        return Colors.green;
      case 'Bertahap':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Color _getStatusLpjColor(String status) {
    switch (status.toLowerCase()) {
      case 'diajukan':
        return Colors.blue;
      case 'disetujui':
        return Colors.green;
      case 'revisi':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  // ================= BUILDER UTAMA =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Pencairan & LPJ',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.payments, size: 18), text: 'Pencairan'),
            Tab(icon: Icon(Icons.receipt_long, size: 18), text: 'LPJ'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildPencairanTab(), _buildLpjTab()],
      ),
    );
  }

  // ============ TAB PENCAIRAN UI ============
  Widget _buildPencairanTab() {
    return Column(
      children: [
        if (_statistikPencairan.isNotEmpty) _buildStatistikPencairan(),
        _buildSearchPencairan(),
        Expanded(
          child: _isLoadingPencairan
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.teal),
                )
              : _listPencairan.isEmpty
              ? _buildEmpty('Tidak ada data pencairan')
              : RefreshIndicator(
                  onRefresh: () => _loadPencairan(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _listPencairan.length + 1,
                    itemBuilder: (context, index) {
                      if (index == _listPencairan.length) {
                        return _buildPagination(
                          _currentPagePencairan,
                          _totalPagesPencairan,
                          (page) => _loadPencairan(page: page),
                        );
                      }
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.teal.shade700, Colors.teal.shade500],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Dana Cair',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
          Text(
            FormatHelper.rupiahFull(_statistikPencairan['total_dana_cair']),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStatChip(
                'Belum Cair',
                '${_statistikPencairan['total_belum_cair'] ?? 0}',
                Colors.red,
              ),
              const SizedBox(width: 8),
              _buildStatChip(
                'Bertahap',
                '${_statistikPencairan['total_bertahap'] ?? 0}',
                Colors.blue,
              ),
              const SizedBox(width: 8),
              _buildStatChip(
                'Lunas',
                '${_statistikPencairan['total_lunas'] ?? 0}',
                Colors.green,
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
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchPencairan() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      color: Colors.white,
      child: Column(
        children: [
          TextField(
            controller: _searchPencairanCtrl,
            decoration: InputDecoration(
              hintText: 'Cari kegiatan...',
              prefixIcon: const Icon(Icons.search, color: Colors.teal),
              suffixIcon: _searchPencairanCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchPencairanCtrl.clear();
                        _loadPencairan();
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
            ),
            onSubmitted: (_) => _loadPencairan(),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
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
            color: isSelected ? Colors.white : Colors.grey.shade700,
          ),
        ),
        selected: isSelected,
        onSelected: (_) => onTap(value),
        selectedColor: color,
        backgroundColor: Colors.grey.shade100,
        checkmarkColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 4),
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
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    item['nama_kegiatan'] ?? '-',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withOpacity(0.5)),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Oleh ${item['username'] ?? '-'}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total RAB',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    Text(
                      FormatHelper.rupiahFull(item['nominal_pencairan']),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Sudah Cair',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    Text(
                      FormatHelper.rupiahFull(item['total_dicairkan']),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.teal,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress.toDouble(),
                backgroundColor: Colors.grey.shade200,
                color: color,
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Sisa: ${FormatHelper.rupiahFull(item['sisa_dana'])}',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
            if (status != 'Lunas') ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _prosesPencairan(item),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.payments, size: 16),
                  label: const Text(
                    'Cairkan Dana',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ============ TAB LPJ UI ============
  Widget _buildLpjTab() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.white,
          child: TextField(
            controller: _searchLpjCtrl,
            decoration: InputDecoration(
              hintText: 'Cari LPJ...',
              prefixIcon: const Icon(Icons.search, color: Colors.teal),
              suffixIcon: _searchLpjCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchLpjCtrl.clear();
                        _loadLpj();
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
            ),
            onSubmitted: (_) => _loadLpj(),
          ),
        ),
        Expanded(
          child: _isLoadingLpj
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.teal),
                )
              : _listLpj.isEmpty
              ? _buildEmpty('Tidak ada LPJ menunggu verifikasi')
              : RefreshIndicator(
                  onRefresh: () => _loadLpj(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _listLpj.length + 1,
                    itemBuilder: (context, index) {
                      if (index == _listLpj.length) {
                        return _buildPagination(
                          _currentPageLpj,
                          _totalPagesLpj,
                          (page) => _loadLpj(page: page),
                        );
                      }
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
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    item['nama_kegiatan'] ?? '-',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withOpacity(0.5)),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Oleh ${item['username'] ?? '-'}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.payments, size: 14, color: Colors.teal),
                const SizedBox(width: 4),
                Text(
                  FormatHelper.rupiah(item['nominal_dicairkan']),
                  style: const TextStyle(
                    color: Colors.teal,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (item['tanggal_batas_lpj'] != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today,
                    size: 12,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Batas: ${FormatHelper.tanggalWaktu(item['tanggal_batas_lpj'])}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _prosesLpj(item, 'revisi'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.orange,
                      side: const BorderSide(color: Colors.orange),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.autorenew, size: 16),
                    label: const Text(
                      'Kembalikan',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _prosesLpj(item, 'setuju'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text(
                      'Setujui LPJ',
                      style: TextStyle(fontSize: 12),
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
            icon: const Icon(Icons.chevron_left),
            color: Colors.teal,
          ),
          Text(
            '$current / $total',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          IconButton(
            onPressed: current < total ? () => onTap(current + 1) : null,
            icon: const Icon(Icons.chevron_right),
            color: Colors.teal,
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(message, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
