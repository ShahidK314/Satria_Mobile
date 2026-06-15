import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // DITAMBAHKAN UNTUK EFEK GETARAN
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/format_helper.dart';

import 'login_screen.dart';
import 'usulan_screen.dart';
import 'approval_screen.dart';
import 'monitoring_screen.dart';
import 'verifikasi_screen.dart';
import 'usulan_form_screen.dart';
import 'notifikasi_screen.dart';
import 'profil_screen.dart';
import 'pencairan_screen.dart';
import 'pengajuan_kegiatan_screen.dart';
import 'lpj_pengusul_screen.dart';
import 'users_screen.dart';
import 'master_data_screen.dart';
import 'monitoring_keterlambatan_screen.dart';
import 'audit_log_screen.dart';
import 'semua_usulan_screen.dart';
import 'monitoring_progres_screen.dart';
import 'laporan_kinerja_screen.dart';
import 'evaluasi_kinerja_screen.dart';
import 'admin_ticket_screen.dart';
import 'chatbot_screen.dart';
import 'bantuan_screen.dart';
import 'syarat_ketentuan_screen.dart';
import 'riwayat_lpj_bendahara_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _namaUser = '';
  String _roleUser = '';
  Map<String, dynamic>? _statistik;
  List<dynamic> _recentActivity = [];
  List<dynamic> _proposerStats = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null) {
        _logout();
        return;
      }

      final url = Uri.parse('http://10.0.2.2:8000/api/dashboard');
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final data = body['data'] ?? {};
        final stats = data['stats'] ?? {};

        setState(() {
          _namaUser = data['display_name'] ?? 'Pengguna';
          _roleUser = data['role'] ?? '';
          _recentActivity = data['recent_activity'] ?? [];
          _proposerStats = data['proposer_stats'] ?? [];

          if (_roleUser == 'Pengusul') {
            _statistik = {
              'total_usulan': stats['total'] ?? stats['total_usulan'] ?? 0,
              'disetujui': stats['disetujui'] ?? 0,
              'revisi': stats['revisi'] ?? 0,
              'ditolak': stats['ditolak'] ?? 0,
            };
          } else if (_roleUser == 'Bendahara') {
            _statistik = {
              'total_usulan': stats['count_cair'] ?? 0,
              'disetujui': stats['count_lpj'] ?? 0,
              'revisi': 0,
              'ditolak': 0,
            };
          } else {
            _statistik = {
              'total_usulan': stats['total_usulan'] ?? stats['total'] ?? 0,
              'disetujui': stats['disetujui'] ?? stats['disetujui_verif'] ?? 0,
              'revisi': stats['revisi'] ?? 0,
              'ditolak': stats['ditolak'] ?? 0,
            };
          }
          _isLoading = false;
        });
      } else {
        _logout();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengambil data: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      setState(() => _isLoading = false);
    }
  }

  void _showLogoutConfirmation() {
    HapticFeedback.heavyImpact(); // GETARAN TEGAS SAAT MUNCUL POPUP KELUAR
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          backgroundColor: Colors.white,
          elevation: 10,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: Colors.red,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Berhenti Sesi?',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Anda akan keluar dari sistem SATRIA.\nPastikan pekerjaan Anda sudah tersimpan aman.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.pop(context);
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          side: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          'Batal',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.pop(context);
                          _logout();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Keluar',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            SizedBox(width: 6),
                            Icon(Icons.arrow_forward, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'SATRIA Dashboard',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () {
              HapticFeedback.selectionClick();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotifikasiScreen(),
                ),
              );
            },
            tooltip: 'Notifikasi',
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () {
              HapticFeedback.selectionClick();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilScreen()),
              );
            },
            tooltip: 'Profil',
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: _showLogoutConfirmation,
            tooltip: 'Keluar',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchDashboardData,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                children: [
                  _buildHeroCard(),
                  const SizedBox(height: 32),
                  _buildSectionTitle('Ringkasan Data'),
                  const SizedBox(height: 16),
                  _buildStatistikGrid(),
                  const SizedBox(height: 32),
                  if (_roleUser == 'Admin' || _roleUser == 'Direktur') ...[
                    _buildProposerStatsChart(),
                    const SizedBox(height: 24),
                    _buildRecentActivity(),
                    const SizedBox(height: 32),
                  ],
                  _buildSectionTitle('Menu Utama'),
                  const SizedBox(height: 16),

                  // MENU UTAMA BERDASARKAN ROLE
                  if (_roleUser == 'Pengusul')
                    _buildMenuCard(
                      Icons.folder_shared_rounded,
                      'Data Pengajuan',
                      'Lihat dan kelola data usulan kegiatan',
                      Colors.blue,
                      targetScreen: const UsulanScreen(),
                    ),
                  if (_roleUser == 'PPK' || _roleUser == 'WD2')
                    _buildMenuCard(
                      Icons.gavel_rounded,
                      'Persetujuan (Approval)',
                      'Tinjau usulan yang masuk',
                      Colors.amber,
                      targetScreen: const ApprovalScreen(),
                    ),
                  if (_roleUser == 'Bendahara') ...[
                    _buildMenuCard(
                      Icons.account_balance_wallet_rounded,
                      'Pencairan & LPJ',
                      'Kelola keuangan kegiatan yang sedang aktif',
                      Colors.teal,
                      targetScreen: const PencairanScreen(),
                    ),
                    _buildMenuCard(
                      Icons.history_rounded,
                      'Riwayat LPJ',
                      'Arsip Laporan Pertanggungjawaban yang telah disetujui',
                      Colors.blue,
                      targetScreen: const RiwayatLpjBendaharaScreen(),
                    ),
                  ],
                  if (_roleUser == 'Pengusul')
                    _buildMenuCard(
                      Icons.track_changes_rounded,
                      'Monitoring Usulan',
                      'Pantau status pengajuan kamu',
                      Colors.teal,
                      targetScreen: const MonitoringScreen(),
                    ),
                  if (_roleUser == 'Pengusul')
                    _buildMenuCard(
                      Icons.send_rounded,
                      'Pengajuan Kegiatan',
                      'Ajukan kegiatan yang sudah disetujui verifikator ke PPK',
                      Colors.orange,
                      targetScreen: const PengajuanKegiatanScreen(),
                    ),
                  if (_roleUser == 'Pengusul') ...[
                    _buildMenuCard(
                      Icons.timeline_rounded,
                      'Monitoring Progres',
                      'Lacak posisi usulan secara real-time',
                      Colors.orange,
                      targetScreen: const MonitoringProgresScreen(),
                    ),
                    _buildMenuCard(
                      Icons.receipt_long_rounded,
                      'Pengajuan LPJ',
                      'Upload bukti nota untuk pencairan',
                      Colors.teal,
                      targetScreen: const LpjPengusulScreen(isRiwayat: false),
                    ),
                    _buildMenuCard(
                      Icons.verified_rounded,
                      'LPJ Saya',
                      'Riwayat laporan pertanggungjawaban kegiatan',
                      Colors.green,
                      targetScreen: const LpjPengusulScreen(isRiwayat: true),
                    ),
                  ],
                  if (_roleUser == 'Verifikator')
                    _buildMenuCard(
                      Icons.verified_user_rounded,
                      'Verifikasi Usulan',
                      'Tinjau dan verifikasi usulan masuk',
                      Colors.purple,
                      targetScreen: const VerifikasiScreen(),
                    ),
                  if (_roleUser == 'Admin') ...[
                    _buildMenuCard(
                      Icons.vpn_key_rounded,
                      'Tiket Reset Password',
                      'Setujui atau tolak permintaan reset password',
                      Colors.orange,
                      targetScreen: const AdminTicketScreen(),
                    ),
                    _buildMenuCard(
                      Icons.people_rounded,
                      'Manajemen Pengguna',
                      'Kelola akun, peran, dan status aktivasi',
                      Colors.blue,
                      targetScreen: const UsersScreen(),
                    ),
                    _buildMenuCard(
                      Icons.dns_rounded,
                      'Master Data',
                      'Kelola data Jurusan, IKU, dan Satuan',
                      Colors.teal,
                      targetScreen: const MasterDataScreen(),
                    ),
                    _buildMenuCard(
                      Icons.list_alt_rounded,
                      'Semua Usulan',
                      'Daftar lengkap seluruh usulan',
                      Colors.indigo,
                      targetScreen: const SemuaUsulanScreen(),
                    ),
                    _buildMenuCard(
                      Icons.warning_amber_rounded,
                      'Monitoring Keterlambatan',
                      'Pantau keterlambatan LPJ pengusul',
                      Colors.red,
                      targetScreen: const MonitoringKeterlambatanScreen(),
                    ),
                    _buildMenuCard(
                      Icons.security_rounded,
                      'Log Audit',
                      'Catatan aktivitas penting pengguna',
                      Colors.blueGrey,
                      targetScreen: const AuditLogScreen(),
                    ),
                  ],
                  if (_roleUser == 'Direktur') ...[
                    _buildMenuCard(
                      Icons.bar_chart_rounded,
                      'Laporan Kinerja',
                      'Rekapitulasi anggaran & kegiatan tahunan',
                      Colors.blue,
                      targetScreen: const LaporanKinerjaScreen(),
                    ),
                    _buildMenuCard(
                      Icons.list_alt_rounded,
                      'Semua Usulan',
                      'Daftar lengkap seluruh usulan',
                      Colors.indigo,
                      targetScreen: const SemuaUsulanScreen(),
                    ),
                    _buildMenuCard(
                      Icons.warning_amber_rounded,
                      'Monitoring Keterlambatan',
                      'Pantau keterlambatan LPJ pengusul',
                      Colors.red,
                      targetScreen: const MonitoringKeterlambatanScreen(),
                    ),
                    _buildMenuCard(
                      Icons.leaderboard_rounded,
                      'Evaluasi Kinerja (SPK)',
                      'Ranking kinerja menggunakan metode WASPAS',
                      Colors.purple,
                      targetScreen: const EvaluasiKinerjaScreen(),
                    ),
                  ],
                  const SizedBox(height: 32),
                  _buildSectionTitle('Bantuan & Informasi'),
                  const SizedBox(height: 16),
                  _buildMenuCard(
                    Icons.help_outline_rounded,
                    'Pusat Bantuan',
                    'FAQ dan panduan penggunaan sistem SATRIA',
                    Colors.blue,
                    targetScreen: const BantuanScreen(),
                  ),
                  _buildMenuCard(
                    Icons.privacy_tip_outlined,
                    'Syarat & Ketentuan',
                    'Kebijakan privasi dan aturan penggunaan',
                    Colors.orange,
                    targetScreen: const SyaratKetentuanScreen(),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (_roleUser == 'Pengusul')
            FloatingActionButton.extended(
              heroTag: 'btnUsulanBaru',
              onPressed: () async {
                HapticFeedback.mediumImpact();
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const UsulanFormScreen(),
                  ),
                );
                if (result == true) _fetchDashboardData();
              },
              backgroundColor: Colors.indigo,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'Usulan Baru',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          if (_roleUser == 'Pengusul') const SizedBox(height: 16),
          FloatingActionButton(
            heroTag: 'btnChatbot',
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ChatbotScreen()),
              );
            },
            backgroundColor: Colors.blueAccent,
            child: const Icon(
              Icons.smart_toy_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================
  // WIDGET BANTUAN (PREMIUM UI COMPONENTS)
  // ====================================================

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: Colors.indigo,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildHeroCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.indigo.shade900,
            Colors.indigo.shade500,
          ], // LEBIH DEEP & PREMIUM
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withOpacity(0.4),
            blurRadius: 20, // LEBIH GLOWING
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Icon(
              Icons.account_balance_rounded,
              size: 120,
              color: Colors.white.withOpacity(0.1),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.indigo.shade50,
                    child: Text(
                      _namaUser.isNotEmpty ? _namaUser[0].toUpperCase() : 'U',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: Colors.indigo.shade700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Selamat datang kembali,',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _namaUser,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _roleUser,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistikGrid() {
    if (_statistik == null) return const Text('Data statistik belum tersedia.');

    String label1 = 'Total Usulan',
        label2 = 'Disetujui',
        label3 = 'Revisi',
        label4 = 'Ditolak';

    if (_roleUser == 'Bendahara') {
      label1 = 'Pencairan';
      label2 = 'LPJ Masuk';
      label3 = '-';
      label4 = '-';
    } else if (_roleUser == 'PPK' || _roleUser == 'WD2') {
      label1 = 'Total Usulan';
      label2 = 'Disetujui';
      label3 = 'Antrian';
      label4 = 'Ditolak';
    } else if (_roleUser == 'Admin' || _roleUser == 'Direktur') {
      label1 = 'Total Usulan';
      label2 = 'Usulan Disetujui';
      label3 = 'Usulan Revisi';
      label4 = 'Usulan Ditolak';
    }

    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.3,
      children: [
        _buildStatCard(
          label1,
          _statistik!['total_usulan']?.toString() ?? '0',
          Icons.analytics_rounded,
          Colors.blue,
        ),
        _buildStatCard(
          label2,
          _statistik!['disetujui']?.toString() ?? '0',
          Icons.check_circle_rounded,
          Colors.green,
        ),
        if (label3 != '-')
          _buildStatCard(
            label3,
            _statistik!['revisi']?.toString() ?? '0',
            Icons.autorenew_rounded,
            Colors.orange,
          ),
        if (label4 != '-')
          _buildStatCard(
            label4,
            _statistik!['ditolak']?.toString() ?? '0',
            Icons.cancel_rounded,
            Colors.red,
          ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String count,
    IconData icon,
    MaterialColor color,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08), // BAYANGAN LEBIH HALUS & BERWARNA
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            bottom: -10,
            child: Icon(icon, size: 80, color: color.withOpacity(0.05)),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const Spacer(),
                Text(
                  count,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: color.shade800,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(
    IconData icon,
    String title,
    String subtitle,
    MaterialColor color, {
    Widget? targetScreen,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03), // LEBIH HALUS
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 10,
        ),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: Colors.black87,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.arrow_forward_ios_rounded,
            size: 14,
            color: Colors.grey.shade400,
          ),
        ),
        onTap: () {
          HapticFeedback.lightImpact(); // GETARAN HALUS SAAT MENU DITEKAN
          if (targetScreen != null) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => targetScreen),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Fitur $title belum tersedia.')),
            );
          }
        },
      ),
    );
  }

  Widget _buildProposerStatsChart() {
    if (_proposerStats.isEmpty) return const SizedBox.shrink();

    double maxTotal = 0;
    for (var stat in _proposerStats) {
      double total = double.tryParse(stat['total_usulan'].toString()) ?? 0;
      if (total > maxTotal) maxTotal = total;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.bar_chart_rounded, color: Colors.indigo),
              SizedBox(width: 8),
              Text(
                'Kinerja Pengusul',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ..._proposerStats.take(5).map((stat) {
            final String username = stat['username'] ?? '-';
            final double totalUsulan =
                double.tryParse(stat['total_usulan'].toString()) ?? 0;
            final double totalBerlangsung =
                double.tryParse(stat['total_berlangsung'].toString()) ?? 0;
            final double totalSelesai =
                double.tryParse(stat['total_selesai'].toString()) ?? 0;

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    username,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildHorizontalBar(
                    'Total',
                    totalUsulan,
                    maxTotal,
                    Colors.blue,
                  ),
                  const SizedBox(height: 4),
                  _buildHorizontalBar(
                    'Proses',
                    totalBerlangsung,
                    maxTotal,
                    Colors.orange,
                  ),
                  const SizedBox(height: 4),
                  _buildHorizontalBar(
                    'Selesai',
                    totalSelesai,
                    maxTotal,
                    Colors.green,
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildHorizontalBar(
    String label,
    double value,
    double max,
    MaterialColor color,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(
            label,
            style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: max > 0 ? (value / max) : 0,
              backgroundColor: Colors.grey.shade100,
              color: color,
              minHeight: 8,
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 24,
          child: Text(
            value.toInt().toString(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color.shade700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentActivity() {
    if (_recentActivity.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.history_rounded, color: Colors.indigo),
              SizedBox(width: 8),
              Text(
                'Aktivitas Sistem',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._recentActivity.map((activity) {
            final status = activity['status_terkini'] ?? '-';
            Color statusColor = Colors.grey;

            if (status == 'Disetujui' || status == 'Selesai')
              statusColor = Colors.green;
            if (status == 'Diajukan') statusColor = Colors.blue;
            if (status == 'Revisi') statusColor = Colors.orange;
            if (status == 'Ditolak') statusColor = Colors.red;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.notifications_active_rounded,
                      color: statusColor,
                      size: 14,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activity['nama_kegiatan'] ?? '-',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${activity['username'] ?? '-'}   ${activity['updated_at'] != null ? FormatHelper.tanggalWaktu(activity['updated_at']) : ''}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
