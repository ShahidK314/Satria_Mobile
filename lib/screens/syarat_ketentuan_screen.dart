import 'package:flutter/material.dart';

class SyaratKetentuanScreen extends StatelessWidget {
  const SyaratKetentuanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Syarat & Ketentuan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Center(
            child: Icon(Icons.gavel_rounded, size: 64, color: Colors.indigo),
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text(
              'Syarat & Kebijakan\nPenggunaan',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Colors.black87,
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'SATRIA - Sistem Administrasi TOR & LPJ',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ),
          const SizedBox(height: 32),

          // Highlight Warning
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, color: Colors.orange),
                const SizedBox(width: 12),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: TextStyle(
                        color: Colors.orange.shade900,
                        fontSize: 13,
                        height: 1.5,
                      ),
                      children: const [
                        TextSpan(
                          text: 'Penting: ',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(
                          text:
                              'Dengan mengakses dan menggunakan sistem ini, Anda dianggap telah membaca, memahami, dan menyetujui seluruh ketentuan di bawah ini.',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          _buildSectionCard(
            title: '1. Akun & Keamanan',
            icon: Icons.security,
            points: [
              'Pengguna wajib menjaga kerahasiaan Username dan Password. Kelalaian yang menyebabkan penyalahgunaan akun adalah tanggung jawab pengguna sepenuhnya.',
              'Dilarang keras meminjamkan akun kepada pihak lain untuk tujuan manipulasi data atau persetujuan (approval) tanpa wewenang.',
              'Sistem mencatat alamat IP, waktu akses, dan aktivitas (Audit Log) untuk keperluan keamanan dan investigasi digital.',
            ],
          ),
          const SizedBox(height: 16),

          _buildSectionCard(
            title: '2. Integritas Data & Dokumen',
            icon: Icons.verified_user_outlined,
            points: [
              'Segala bentuk dokumen yang diunggah (TOR, RAB, Surat Pengantar, Bukti Transaksi) wajib merupakan dokumen asli dan sah.',
              'Manipulasi nilai anggaran (mark-up) atau pemalsuan dokumen pertanggungjawaban merupakan pelanggaran berat dan akan dikenakan sanksi akademik/administratif sesuai peraturan Politeknik Negeri Jakarta.',
            ],
          ),

          const SizedBox(height: 40),
          Center(
            child: Text(
              'Terakhir diperbarui: 11 Juni 2026\n© 2026 Unit IT Politeknik Negeri Jakarta',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<String> points,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: Colors.indigo, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...points.map(
              (point) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 6),
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Colors.indigo,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        point,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
