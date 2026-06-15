import 'dart:ui';
import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'syarat_ketentuan_screen.dart';
import 'bantuan_screen.dart'; // 👇 IMPORT LAYAR PUSAT BANTUAN

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: Stack(
        children: [
          // --- EFEK GLOWING BACKGROUND ---
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blue.withValues(alpha: 0.2),
              ),
            ).blurred(120),
          ),
          Positioned(
            bottom: 200,
            right: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF10B981).withValues(alpha: 0.15),
              ),
            ).blurred(100),
          ),

          // --- KONTEN UTAMA ---
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 20.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildNavbar(),
                  const SizedBox(height: 60),
                  _buildHeroSection(context),
                  const SizedBox(height: 80),
                  _buildFeaturesSection(),
                  const SizedBox(height: 80),
                  _buildWorkflowSection(),
                  const SizedBox(height: 80),
                  _buildFooter(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // WIDGET NAVBAR
  // ==========================================
  Widget _buildNavbar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
              ),
              child: Image.asset('assets/logo_pnj.png', width: 30, height: 30),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SATRIA',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Politeknik Negeri Jakarta',
                  style: TextStyle(
                    color: Colors.blueAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  // ==========================================
  // WIDGET HERO (Judul Utama)
  // ==========================================
  Widget _buildHeroSection(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.blueAccent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Sistem Administrasi Terintegrasi',
                style: TextStyle(
                  color: Colors.blueAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        const Text(
          'Kelola Anggaran\nKegiatan',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 36,
            fontWeight: FontWeight.w900,
            height: 1.1,
          ),
        ),

        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF60A5FA), Color(0xFF34D399)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: const Text(
            'Lebih Transparan & Cepat.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w900,
              height: 1.2,
            ),
          ),
        ),

        const SizedBox(height: 20),
        const Text(
          'Platform digital resmi PNJ untuk pengajuan TOR, RAB, dan LPJ. Memangkas birokrasi, mempercepat pencairan, dan menjamin akuntabilitas data.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white60, fontSize: 14, height: 1.5),
        ),
        const SizedBox(height: 40),

        SizedBox(
          width: double.infinity,
          height: 56,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: const LinearGradient(
                colors: [Colors.blue, Colors.blueAccent],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              },
              icon: const Icon(Icons.rocket_launch, color: Colors.white),
              label: const Text(
                'Mulai Sekarang',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // WIDGET FITUR (3 Kartu)
  // ==========================================
  Widget _buildFeaturesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          'FITUR UNGGULAN',
          style: TextStyle(
            color: Colors.blueAccent,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Solusi Administrasi Modern',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Container(
          margin: const EdgeInsets.only(top: 16, bottom: 32),
          width: 60,
          height: 4,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Colors.blue, Color(0xFF10B981)],
            ),
            borderRadius: BorderRadius.circular(10),
          ),
        ),

        _buildGlassCard(
          icon: Icons.cloud_upload,
          iconColor: Colors.blueAccent,
          title: 'Arsip Terpusat',
          desc:
              'Tidak ada lagi dokumen hilang. Upload TOR, RAB, dan bukti LPJ dalam satu cloud storage yang aman dan mudah diakses kembali.',
        ),
        const SizedBox(height: 16),
        _buildGlassCard(
          icon: Icons.timeline,
          iconColor: const Color(0xFF10B981), // Emerald
          title: 'Tracking Transparan',
          desc:
              'Pantau posisi usulan Anda secara real-time. Ketahui kapan disetujui, kapan cair, dan kapan harus setor LPJ.',
        ),
        const SizedBox(height: 16),
        _buildGlassCard(
          icon: Icons.verified_user,
          iconColor: const Color(0xFFF59E0B), // Amber
          title: 'Audit Compliance',
          desc:
              'Sistem memvalidasi nominal RAB vs LPJ secara otomatis. Meminimalisir kesalahan hitung dan temuan audit.',
        ),
      ],
    );
  }

  // ==========================================
  // WIDGET ALUR KERJA (4 Step)
  // ==========================================
  Widget _buildWorkflowSection() {
    return Column(
      children: [
        const Text(
          'ALUR KERJA',
          style: TextStyle(
            color: Color(0xFF10B981),
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Sederhana & Terstruktur',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 40),

        _buildWorkflowStep(
          step: '1',
          icon: Icons.edit_note,
          color: Colors.blue,
          title: 'Usulan Baru',
          desc: 'Pengusul mengisi KAK, IKU, & RAB melalui wizard 3 langkah.',
        ),
        _buildVerticalLine(),
        _buildWorkflowStep(
          step: '2',
          icon: Icons.fact_check,
          color: const Color(0xFF6366F1),
          title: 'Verifikasi & Approval',
          desc: 'Verifikator cek dokumen, dilanjutkan persetujuan PPK & WD2.',
        ),
        _buildVerticalLine(),
        _buildWorkflowStep(
          step: '3',
          icon: Icons.payments,
          color: const Color(0xFF10B981),
          title: 'Pencairan Dana',
          desc: 'Dana ditransfer. Kegiatan dilaksanakan sesuai jadwal.',
        ),
        _buildVerticalLine(),
        _buildWorkflowStep(
          step: '4',
          icon: Icons.receipt_long,
          color: const Color(0xFFF59E0B),
          title: 'Pelaporan (LPJ)',
          desc: 'Upload bukti transaksi. Verifikasi akhir oleh Bendahara.',
        ),
      ],
    );
  }

  Widget _buildWorkflowStep({
    required String step,
    required IconData icon,
    required Color color,
    required String title,
    required String desc,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFF020617),
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 15,
                  ),
                ],
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Center(
                  child: Text(
                    step,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                desc,
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVerticalLine() {
    return Container(
      margin: const EdgeInsets.only(left: 29, top: 8, bottom: 8),
      alignment: Alignment.centerLeft,
      height: 40,
      width: 2,
      color: Colors.white.withValues(alpha: 0.1),
    );
  }

  // ==========================================
  // WIDGET FOOTER
  // ==========================================
  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 40, bottom: 20),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/logo_pnj.png',
                width: 30, // Sesuaikan ukurannya agar pas
                height: 30,
              ),
              const SizedBox(width: 8),
              const Text(
                'SATRIA System',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Sistem Administrasi Terintegrasi & Akuntabel.',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(height: 24),

          // 👇 DERETAN TIGA MENU BAWAH 👇
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // TOMBOL PUSAT BANTUAN
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const BantuanScreen(),
                    ),
                  );
                },
                child: const Text(
                  'Pusat Bantuan',
                  style: TextStyle(
                    color: Colors.blueAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              // TITIK PEMISAH
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 10),
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: Colors.white30,
                  shape: BoxShape.circle,
                ),
              ),

              // TOMBOL KEBIJAKAN PRIVASI
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SyaratKetentuanScreen(),
                    ),
                  );
                },
                child: const Text(
                  'Kebijakan Privasi',
                  style: TextStyle(
                    color: Colors.blueAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              // TITIK PEMISAH
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 10),
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: Colors.white30,
                  shape: BoxShape.circle,
                ),
              ),

              // TOMBOL HUBUNGI IT
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Silakan hubungi Unit IT PNJ di Gedung A atau email ke it@pnj.ac.id',
                      ),
                      backgroundColor: Colors.blueAccent,
                    ),
                  );
                },
                child: const Text(
                  'Hubungi IT',
                  style: TextStyle(
                    color: Colors.blueAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
          const Text(
            '© 2026 Politeknik Negeri Jakarta.\nAll rights reserved.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white30, fontSize: 10, height: 1.5),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // BANTUAN KARTU KACA (GLASSMORPHISM)
  // ==========================================
  Widget _buildGlassCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String desc,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: iconColor.withValues(alpha: 0.2)),
                ),
                child: Icon(icon, color: iconColor, size: 32),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                desc,
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension BlurExtension on Widget {
  Widget blurred(double sigma) {
    return ImageFilterWidget(sigma: sigma, child: this);
  }
}

class ImageFilterWidget extends StatelessWidget {
  final double sigma;
  final Widget child;
  const ImageFilterWidget({
    super.key,
    required this.sigma,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
      child: child,
    );
  }
}
