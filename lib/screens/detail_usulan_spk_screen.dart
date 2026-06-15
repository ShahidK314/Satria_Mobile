import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math; // 👇 IMPORT FUNGSI MATEMATIKA 👇
import '../services/evaluasi_service.dart';

class DetailUsulanSpkScreen extends StatefulWidget {
  final String namaJurusan;
  final String tahun;
  final int jurusanId;

  // 👇 PARAMETER BARU UNTUK MENGHITUNG LOGIKA SPK 👇
  final double avgC1;
  final double avgC2;
  final double avgC3;
  final double avgC4;
  final double maxC1;
  final double maxC2;
  final double maxC3;
  final double maxC4;
  final double finalScore;

  const DetailUsulanSpkScreen({
    super.key,
    required this.namaJurusan,
    required this.tahun,
    required this.jurusanId,
    required this.avgC1,
    required this.avgC2,
    required this.avgC3,
    required this.avgC4,
    required this.maxC1,
    required this.maxC2,
    required this.maxC3,
    required this.maxC4,
    required this.finalScore,
  });

  @override
  State<DetailUsulanSpkScreen> createState() => _DetailUsulanSpkScreenState();
}

class _DetailUsulanSpkScreenState extends State<DetailUsulanSpkScreen> {
  final EvaluasiService _service = EvaluasiService();
  bool _isLoading = true;
  List<dynamic> _listDetail = [];

  String? _activeSortCol;
  bool _isAscending = false;

  @override
  void initState() {
    super.initState();
    _loadDetailUsulan();
  }

  Future<void> _loadDetailUsulan() async {
    setState(() => _isLoading = true);
    final result = await _service.fetchDetailUsulan(
      widget.jurusanId,
      widget.tahun,
    );

    if (mounted) {
      if (result['status'] == 'success') {
        setState(() {
          _listDetail = result['data'] ?? [];
          _isLoading = false;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  void _sortData(String col) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_activeSortCol == col) {
        _isAscending = !_isAscending;
      } else {
        _activeSortCol = col;
        _isAscending = false;
      }
      _listDetail.sort((a, b) {
        num valA = a[col] ?? 0;
        num valB = b[col] ?? 0;
        return _isAscending ? valA.compareTo(valB) : valB.compareTo(valA);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: Text(
            widget.namaJurusan,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 17,
              letterSpacing: 0.5,
            ),
          ),
          backgroundColor: const Color(0xFF1E293B),
          foregroundColor: Colors.white,
          elevation: 0,
          bottom: TabBar(
            onTap: (index) => HapticFeedback.lightImpact(),
            indicatorColor: Colors.tealAccent,
            indicatorWeight: 4,
            labelColor: Colors.tealAccent,
            unselectedLabelColor: Colors.white60,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
            tabs: const [
              Tab(icon: Icon(Icons.table_chart_rounded), text: 'Tabel Usulan'),
              Tab(
                icon: Icon(Icons.memory),
                text: 'Rumus WASPAS',
              ), // 👇 UBAH NAMA TAB 👇
            ],
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.teal))
            : TabBarView(
                physics: const BouncingScrollPhysics(),
                children: [_buildTabelTab(), _buildMathTab()],
              ),
      ),
    );
  }

  // ==========================================
  // TAB 1: TABEL RINCIAN USULAN
  // ==========================================
  Widget _buildTabelTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          color: Colors.white,
          child: Row(
            children: [
              Icon(Icons.info_outline, size: 18, color: Colors.blue.shade400),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Ketuk header tabel (C1-C4) untuk mengurutkan nilai.',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: SizedBox(
                  width: 720,
                  child: Column(
                    children: [
                      _buildTableHeaderRow(),
                      const Divider(
                        height: 1,
                        thickness: 1.5,
                        color: Color(0xFFE2E8F0),
                      ),
                      Expanded(
                        child: _listDetail.isEmpty
                            ? const Center(
                                child: Text(
                                  'Tidak ada data.',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              )
                            : ListView.builder(
                                physics: const BouncingScrollPhysics(),
                                itemCount: _listDetail.length,
                                itemBuilder: (context, index) {
                                  bool isEven = index % 2 == 0;
                                  return _buildTableRow(
                                    _listDetail[index],
                                    index + 1,
                                    isEven,
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTableHeaderRow() {
    return Container(
      color: const Color(0xFFF1F5F9),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _buildStaticHeaderCell('NO', 50),
            _buildStaticHeaderCell('NAMA KEGIATAN', 230),
            _buildSortableHeaderCell('C1', 'Kualitas Dok.', 'c1', 110),
            _buildSortableHeaderCell('C2', 'Disiplin Wkt.', 'c2', 110),
            _buildSortableHeaderCell('C3', 'Akurasi Uang', 'c3', 110),
            _buildSortableHeaderCell(
              'C4',
              'Tepat LPJ',
              'c4',
              110,
              isLast: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStaticHeaderCell(String title, double width) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: const BoxDecoration(
        border: Border(right: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 11,
          color: Color(0xFF475569),
        ),
      ),
    );
  }

  Widget _buildSortableHeaderCell(
    String title,
    String subtitle,
    String col,
    double width, {
    bool isLast = false,
  }) {
    bool isActive = _activeSortCol == col;
    return InkWell(
      onTap: () => _sortData(col),
      child: Container(
        width: width,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: isActive
              ? Colors.blue.shade100.withOpacity(0.5)
              : Colors.transparent,
          border: isLast
              ? null
              : const Border(right: BorderSide(color: Color(0xFFE2E8F0))),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      color: isActive
                          ? Colors.blue.shade800
                          : const Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 9,
                      color: isActive
                          ? Colors.blue.shade600
                          : const Color(0xFF94A3B8),
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              isActive
                  ? (_isAscending
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded)
                  : Icons.unfold_more_rounded,
              size: 18,
              color: isActive ? Colors.blue.shade700 : Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableRow(Map<String, dynamic> item, int urutan, bool isEven) {
    return Container(
      decoration: BoxDecoration(
        color: isEven ? Colors.white : const Color(0xFFF8FAFC),
        border: const Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 50,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                border: Border(right: BorderSide(color: Color(0xFFF1F5F9))),
              ),
              child: Text(
                '$urutan',
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Container(
              width: 230,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: const BoxDecoration(
                border: Border(right: BorderSide(color: Color(0xFFF1F5F9))),
              ),
              child: Text(
                item['nama_kegiatan'] ?? '-',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: Color(0xFF0F172A),
                  height: 1.3,
                ),
              ),
            ),
            _buildDataCell(item['c1'], 110),
            _buildDataCell(item['c2'], 110),
            _buildDataCell(item['c3'], 110),
            _buildDataCell(item['c4'], 110, isLast: true),
          ],
        ),
      ),
    );
  }

  Widget _buildDataCell(dynamic scoreRaw, double width, {bool isLast = false}) {
    num score = double.tryParse(scoreRaw?.toString() ?? '0') ?? 0;
    bool isRed = score <= 50;
    return Container(
      width: width,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isRed ? const Color(0xFFFFF1F2) : Colors.transparent,
        border: isLast
            ? null
            : const Border(right: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        score.toStringAsFixed(1).replaceAll('.0', ''),
        style: TextStyle(
          fontWeight: isRed ? FontWeight.bold : FontWeight.w600,
          fontFamily: 'monospace',
          color: isRed ? const Color(0xFFE11D48) : const Color(0xFF334155),
          fontSize: 14,
        ),
      ),
    );
  }

  // ==========================================
  // TAB 2: LOGIKA SPK WASPAS (DENGAN RUMUS DINAMIS)
  // ==========================================
  Widget _buildMathTab() {
    // 👇 LOGIKA PERHITUNGAN DINAMIS 👇
    // Tahap 1: Normalisasi (R)
    double r1 = widget.maxC1 > 0 ? widget.avgC1 / widget.maxC1 : 0;
    double r2 = widget.maxC2 > 0 ? widget.avgC2 / widget.maxC2 : 0;
    double r3 = widget.maxC3 > 0 ? widget.avgC3 / widget.maxC3 : 0;
    double r4 = widget.maxC4 > 0 ? widget.avgC4 / widget.maxC4 : 0;

    // Tahap 2: WSM & WPM (Bobot = 0.25 untuk 4 kriteria)
    double wsm = (r1 * 0.25) + (r2 * 0.25) + (r3 * 0.25) + (r4 * 0.25);

    double wpm =
        (math.pow(r1, 0.25) *
                math.pow(r2, 0.25) *
                math.pow(r3, 0.25) *
                math.pow(r4, 0.25))
            .toDouble();

    // Tahap 3: Score WASPAS (Q)
    double q = (0.5 * wsm) + (0.5 * wpm);
    // Jika ada selisih pembulatan kecil dari server, kita utamakan nilai finalScore dari API
    String finalQ = widget.finalScore > 0
        ? widget.finalScore.toStringAsFixed(4)
        : q.toStringAsFixed(4);

    return Container(
      color: const Color(0xFF020617), // Very Dark Slate
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.teal.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.memory,
                  color: Colors.tealAccent,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LOGIKA MESIN WASPAS',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        letterSpacing: 1.5,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Kalkulasi Real-Time sesuai Data Jurusan',
                      style: TextStyle(color: Colors.white54, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          _buildMathCard(
            '1',
            Colors.blueAccent,
            'NORMALISASI (R)',
            'Sistem menggunakan rumus kriteria Benefit:\nR = Nilai Rata-Rata Jurusan ÷ Nilai Maksimal Global',
            Column(
              children: [
                _buildMathRow(
                  'R1 (C1 Dokumen)',
                  '${widget.avgC1.toStringAsFixed(2)} ÷ ${widget.maxC1.toStringAsFixed(2)} = ${r1.toStringAsFixed(4)}',
                ),
                const Divider(color: Color(0xFF1E293B)),
                _buildMathRow(
                  'R2 (C2 Waktu)',
                  '${widget.avgC2.toStringAsFixed(2)} ÷ ${widget.maxC2.toStringAsFixed(2)} = ${r2.toStringAsFixed(4)}',
                ),
                const Divider(color: Color(0xFF1E293B)),
                _buildMathRow(
                  'R3 (C3 Anggaran)',
                  '${widget.avgC3.toStringAsFixed(2)} ÷ ${widget.maxC3.toStringAsFixed(2)} = ${r3.toStringAsFixed(4)}',
                ),
                const Divider(color: Color(0xFF1E293B)),
                _buildMathRow(
                  'R4 (C4 LPJ)',
                  '${widget.avgC4.toStringAsFixed(2)} ÷ ${widget.maxC4.toStringAsFixed(2)} = ${r4.toStringAsFixed(4)}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _buildMathCard(
            '2',
            Colors.amber,
            'WEIGHTED SUM (WSM)',
            'Nilai (R) dikalikan bobot kriteria (0.25) & dijumlahkan.',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '(${r1.toStringAsFixed(4)} × 0.25) + (${r2.toStringAsFixed(4)} × 0.25) + \n(${r3.toStringAsFixed(4)} × 0.25) + (${r4.toStringAsFixed(4)} × 0.25)',
                  style: const TextStyle(
                    color: Colors.white60,
                    fontFamily: 'monospace',
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'WSM =',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      wsm.toStringAsFixed(4),
                      style: const TextStyle(
                        color: Colors.amber,
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _buildMathCard(
            '3',
            Colors.purpleAccent,
            'WEIGHTED PRODUCT (WPM)',
            'Nilai (R) dipangkatkan bobot (0.25) & dikalikan.',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '(${r1.toStringAsFixed(4)}^0.25) × (${r2.toStringAsFixed(4)}^0.25) × \n(${r3.toStringAsFixed(4)}^0.25) × (${r4.toStringAsFixed(4)}^0.25)',
                  style: const TextStyle(
                    color: Colors.white60,
                    fontFamily: 'monospace',
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'WPM =',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      wpm.toStringAsFixed(4),
                      style: const TextStyle(
                        color: Colors.purpleAccent,
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // FINAL SCORE GLOWING BOX
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF064E3B), Color(0xFF020617)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.green.shade500),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.15),
                  blurRadius: 30,
                  spreadRadius: -5,
                ),
              ],
            ),
            child: Column(
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.military_tech,
                      color: Colors.greenAccent,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'SKOR PREFERENSI AKHIR (Q)',
                      style: TextStyle(
                        color: Colors.greenAccent,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'TOTAL SCORE',
                        style: TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 10,
                          letterSpacing: 2,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        finalQ,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 42,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '(0.5 × ${wsm.toStringAsFixed(4)}) + (0.5 × ${wpm.toStringAsFixed(4)})',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildMathCard(
    String step,
    Color color,
    String title,
    String desc,
    Widget content,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: color.withOpacity(0.2),
                child: Text(
                  step,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            desc,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 11,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF020617),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: content,
          ),
        ],
      ),
    );
  }

  Widget _buildMathRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white60, fontSize: 11),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.blueAccent,
              fontWeight: FontWeight.w900,
              fontFamily: 'monospace',
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
