import 'package:flutter/material.dart';
import '../services/verifikasi_service.dart';
import 'usulan_detail_screen.dart';
import '../utils/format_helper.dart';

class VerifikasiScreen extends StatefulWidget {
  const VerifikasiScreen({super.key});

  @override
  State<VerifikasiScreen> createState() => _VerifikasiScreenState();
}

class _VerifikasiScreenState extends State<VerifikasiScreen>
    with SingleTickerProviderStateMixin {
  final VerifikasiService _service = VerifikasiService();
  late TabController _tabController;

  List<dynamic> _listMenunggu = [];
  List<dynamic> _listRiwayat = [];
  bool _isLoadingMenunggu = true;
  bool _isLoadingRiwayat = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadMenunggu();
    _loadRiwayat();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadMenunggu() async {
    setState(() => _isLoadingMenunggu = true);
    final result = await _service.fetchAntrian();
    if (mounted) {
      setState(() {
        if (result['status'] == 'success') {
          _listMenunggu = result['data']['data'] ?? [];
        }
        _isLoadingMenunggu = false;
      });
    }
  }

  Future<void> _loadRiwayat() async {
    setState(() => _isLoadingRiwayat = true);
    final result = await _service.fetchRiwayat();
    if (mounted) {
      setState(() {
        if (result['status'] == 'success') {
          _listRiwayat = result['data']['data'] ?? [];
        }
        _isLoadingRiwayat = false;
      });
    }
  }

  Future<void> _prosesVerifikasi(dynamic item, String aksi) async {
    final TextEditingController catatanController = TextEditingController();
    final TextEditingController kodeMakController = TextEditingController();
    bool isProcessing = false;

    final confirmed = await showDialog<bool>(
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
                aksi == 'setuju'
                    ? Icons.check_circle
                    : aksi == 'revisi'
                    ? Icons.autorenew
                    : Icons.cancel,
                color: aksi == 'setuju'
                    ? Colors.green
                    : aksi == 'revisi'
                    ? Colors.orange
                    : Colors.red,
              ),
              const SizedBox(width: 8),
              Text(
                aksi == 'setuju'
                    ? 'Setujui Usulan'
                    : aksi == 'revisi'
                    ? 'Minta Revisi'
                    : 'Tolak Usulan',
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item['nama_kegiatan']?.toString() ?? '-',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 16),

                if (aksi == 'setuju') ...[
                  const Text(
                    'Kode MAK *',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: kodeMakController,
                    decoration: InputDecoration(
                      hintText: 'Masukkan kode MAK...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                Text(
                  aksi == 'setuju'
                      ? 'Catatan (opsional)'
                      : 'Catatan * (wajib diisi)',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: catatanController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: aksi == 'setuju'
                        ? 'Catatan persetujuan...'
                        : 'Jelaskan alasan ${aksi == 'revisi' ? 'revisi' : 'penolakan'}...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isProcessing
                  ? null
                  : () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: isProcessing
                  ? null
                  : () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: aksi == 'setuju'
                    ? Colors.green
                    : aksi == 'revisi'
                    ? Colors.orange
                    : Colors.red,
                foregroundColor: Colors.white,
              ),
              child: Text(
                aksi == 'setuju'
                    ? 'Setujui'
                    : aksi == 'revisi'
                    ? 'Kirim Revisi'
                    : 'Tolak',
              ),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true) return;

    if (aksi == 'setuju' && kodeMakController.text.trim().isEmpty) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kode MAK wajib diisi!'),
            backgroundColor: Colors.red,
          ),
        );
      return;
    }

    if ((aksi == 'revisi' || aksi == 'tolak') &&
        catatanController.text.trim().isEmpty) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Catatan wajib diisi!'),
            backgroundColor: Colors.red,
          ),
        );
      return;
    }

    // Menembak API lewat Service
    final result = await _service.prosesUsulan(
      item['id'],
      aksi,
      catatanController.text.trim(),
      kodeMakController.text.trim(),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: result['status'] == 'success'
              ? Colors.green
              : Colors.red,
        ),
      );
      if (result['status'] == 'success') {
        _loadMenunggu();
        _loadRiwayat();
      }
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
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Verifikasi Usulan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.pending_actions, size: 16),
                  const SizedBox(width: 6),
                  Text('Menunggu (${_listMenunggu.length})'),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.history, size: 16),
                  const SizedBox(width: 6),
                  Text('Riwayat (${_listRiwayat.length})'),
                ],
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildMenungguTab(), _buildRiwayatTab()],
      ),
    );
  }

  Widget _buildMenungguTab() {
    if (_isLoadingMenunggu)
      return const Center(
        child: CircularProgressIndicator(color: Colors.purple),
      );
    if (_listMenunggu.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_turned_in, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Tidak ada usulan menunggu verifikasi',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadMenunggu,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _listMenunggu.length,
        itemBuilder: (context, index) =>
            _buildMenungguCard(_listMenunggu[index]),
      ),
    );
  }

  Widget _buildMenungguCard(dynamic item) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.purple.shade50,
                  child: Text(
                    (item['username'] ?? 'U').substring(0, 1).toUpperCase(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.purple.shade700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Oleh ${item['username'] ?? '-'}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        item['nama_kegiatan'] ?? '-',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '#${item['id']}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.account_balance_wallet,
                  size: 14,
                  color: Colors.green,
                ),
                const SizedBox(width: 4),
                Text(
                  FormatHelper.rupiahFull(item['nominal_pencairan']),
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      UsulanDetailScreen(usulanId: item['id']),
                ),
              ),
              child: const Text(
                'Lihat Detail →',
                style: TextStyle(color: Colors.purple, fontSize: 12),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _prosesVerifikasi(item, 'revisi'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.orange,
                      side: const BorderSide(color: Colors.orange),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.autorenew, size: 16),
                    label: const Text('Revisi', style: TextStyle(fontSize: 13)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _prosesVerifikasi(item, 'tolak'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.cancel, size: 16),
                    label: const Text('Tolak', style: TextStyle(fontSize: 13)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _prosesVerifikasi(item, 'setuju'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('Setuju', style: TextStyle(fontSize: 13)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiwayatTab() {
    if (_isLoadingRiwayat)
      return const Center(
        child: CircularProgressIndicator(color: Colors.purple),
      );
    if (_listRiwayat.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Belum ada riwayat verifikasi',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadRiwayat,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _listRiwayat.length,
        itemBuilder: (context, index) => _buildRiwayatCard(_listRiwayat[index]),
      ),
    );
  }

  Widget _buildRiwayatCard(dynamic item) {
    final status = item['status_terkini'] ?? '-';
    final color = _getStatusColor(status);

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(_getStatusIcon(status), color: color, size: 20),
        ),
        title: Text(
          item['nama_kegiatan'] ?? '-',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Oleh ${item['username'] ?? '-'}',
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              FormatHelper.rupiahFull(item['nominal_pencairan']),
              style: const TextStyle(color: Colors.green, fontSize: 12),
            ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => UsulanDetailScreen(usulanId: item['id']),
          ),
        ),
      ),
    );
  }
}
