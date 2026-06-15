import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/evaluasi_service.dart';
import 'detail_usulan_spk_screen.dart';

class EvaluasiKinerjaScreen extends StatefulWidget {
  const EvaluasiKinerjaScreen({super.key});

  @override
  State<EvaluasiKinerjaScreen> createState() => _EvaluasiKinerjaScreenState();
}

class _EvaluasiKinerjaScreenState extends State<EvaluasiKinerjaScreen> {
  final EvaluasiService _service = EvaluasiService();
  bool _isLoading = true;
  bool _isCalculating = false;

  List<dynamic> _listRanking = [];
  String _selectedTahun = DateTime.now().year.toString();

  final List<String> _listTahun = List.generate(
    5,
    (index) => (DateTime.now().year - index).toString(),
  );

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final result = await _service.fetchEvaluasi(tahun: _selectedTahun);

    if (mounted) {
      setState(() {
        if (result['status'] == 'success') {
          final rawData = result['data']['data'] ?? result['data'];
          _listRanking = rawData is List
              ? rawData
              : (rawData['ranking'] ?? rawData['data'] ?? []);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message']),
              backgroundColor: Colors.red,
            ),
          );
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _hitungUlang() async {
    HapticFeedback.mediumImpact();
    setState(() => _isCalculating = true);
    final result = await _service.hitungEvaluasi(_selectedTahun);

    if (mounted) {
      HapticFeedback.lightImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: result['status'] == 'success'
              ? Colors.teal
              : Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      setState(() => _isCalculating = false);
      if (result['status'] == 'success') _loadData();
    }
  }

  Widget _buildRankBadge(int rank) {
    if (rank == 1) {
      return Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.amber.withOpacity(0.4),
              blurRadius: 12,
              spreadRadius: 2,
            ),
          ],
        ),
        child: const CircleAvatar(
          backgroundColor: Color(0xFFFFF8E1),
          foregroundColor: Colors.amber,
          radius: 22,
          child: Icon(Icons.emoji_events, size: 26),
        ),
      );
    } else if (rank == 2) {
      return CircleAvatar(
        backgroundColor: Colors.blueGrey.shade50,
        foregroundColor: Colors.blueGrey.shade400,
        radius: 20,
        child: const Icon(Icons.emoji_events, size: 24),
      );
    } else if (rank == 3) {
      return CircleAvatar(
        backgroundColor: Colors.brown.shade50,
        foregroundColor: Colors.brown.shade400,
        radius: 20,
        child: const Icon(Icons.emoji_events, size: 24),
      );
    }
    return CircleAvatar(
      backgroundColor: Colors.grey.shade100,
      foregroundColor: Colors.grey.shade700,
      radius: 20,
      child: Text(
        '#$rank',
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 👇 ALGORITMA PENCARIAN NILAI MAX (PEMBAGI) GLOBAL 👇
    double maxC1 = 1.0, maxC2 = 1.0, maxC3 = 1.0, maxC4 = 1.0;
    if (_listRanking.isNotEmpty) {
      for (var r in _listRanking) {
        double v1 =
            double.tryParse(r['c1_kualitas_dokumen']?.toString() ?? '0') ?? 0;
        double v2 = double.tryParse(r['c2_lead_time']?.toString() ?? '0') ?? 0;
        double v3 =
            double.tryParse(r['c3_serapan_anggaran']?.toString() ?? '0') ?? 0;
        double v4 =
            double.tryParse(r['c4_ketepatan_lpj']?.toString() ?? '0') ?? 0;
        if (v1 > maxC1) maxC1 = v1;
        if (v2 > maxC2) maxC2 = v2;
        if (v3 > maxC3) maxC3 = v3;
        if (v4 > maxC4) maxC4 = v4;
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Evaluasi Kinerja (SPK)',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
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
                const Text(
                  'Ranking Kinerja WASPAS',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Sistem cerdas penentu kualitas kinerja jurusan.',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.white,
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedTahun,
                            isExpanded: true,
                            icon: const Icon(
                              Icons.unfold_more,
                              color: Colors.grey,
                            ),
                            items: _listTahun
                                .map(
                                  (t) => DropdownMenuItem(
                                    value: t,
                                    child: Text(
                                      'Tahun $t',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                HapticFeedback.selectionClick();
                                setState(() => _selectedTahun = val);
                                _loadData();
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: ElevatedButton.icon(
                        onPressed: _isCalculating ? null : _hitungUlang,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal.shade600,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: _isCalculating
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.auto_awesome, size: 20),
                        label: Text(
                          _isCalculating ? 'Memproses...' : 'Kalkulasi Ulang',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.teal),
                  )
                : _listRanking.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
                    color: Colors.teal,
                    onRefresh: _loadData,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 20,
                      ),
                      itemCount: _listRanking.length,
                      itemBuilder: (context, index) {
                        final item = _listRanking[index];
                        final rank =
                            int.tryParse(item['ranking']?.toString() ?? '') ??
                            (index + 1);
                        final namaJurusan =
                            item['nama_jurusan']?.toString() ?? '-';
                        final totalKegiatan =
                            item['total_kegiatan']?.toString() ?? '0';

                        // Ambil nilai masing-masing jurusan
                        final score =
                            double.tryParse(
                              item['nilai_waspas']?.toString() ?? '0',
                            ) ??
                            0.0;
                        final c1 =
                            double.tryParse(
                              item['c1_kualitas_dokumen']?.toString() ?? '0',
                            ) ??
                            0.0;
                        final c2 =
                            double.tryParse(
                              item['c2_lead_time']?.toString() ?? '0',
                            ) ??
                            0.0;
                        final c3 =
                            double.tryParse(
                              item['c3_serapan_anggaran']?.toString() ?? '0',
                            ) ??
                            0.0;
                        final c4 =
                            double.tryParse(
                              item['c4_ketepatan_lpj']?.toString() ?? '0',
                            ) ??
                            0.0;

                        bool isChampion = rank == 1;

                        return Card(
                          elevation: isChampion ? 8 : 0,
                          shadowColor: isChampion
                              ? Colors.amber.withOpacity(0.2)
                              : Colors.transparent,
                          margin: const EdgeInsets.only(bottom: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: isChampion
                                  ? Colors.amber.shade300
                                  : Colors.grey.shade200,
                              width: isChampion ? 1.5 : 1,
                            ),
                          ),
                          color: Colors.white,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              HapticFeedback.lightImpact();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DetailUsulanSpkScreen(
                                    namaJurusan: namaJurusan,
                                    tahun: _selectedTahun,
                                    jurusanId:
                                        int.tryParse(
                                          item['jurusan_id']?.toString() ?? '0',
                                        ) ??
                                        0,

                                    // 👇 LEMPAR DATA KE HALAMAN DETAIL UNTUK DIHITUNG 👇
                                    avgC1: c1,
                                    avgC2: c2,
                                    avgC3: c3,
                                    avgC4: c4,
                                    maxC1: maxC1,
                                    maxC2: maxC2,
                                    maxC3: maxC3,
                                    maxC4: maxC4,
                                    finalScore: score,
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      _buildRankBadge(rank),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              namaJurusan,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 15,
                                                color: Color(0xFF1E293B),
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.layers,
                                                  size: 14,
                                                  color: Colors.grey.shade500,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  '$totalKegiatan Kegiatan',
                                                  style: TextStyle(
                                                    color: Colors.grey.shade600,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.teal.shade50,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: Colors.teal.shade100,
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            const Text(
                                              'SCORE (Q)',
                                              style: TextStyle(
                                                fontSize: 9,
                                                color: Colors.teal,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              score.toStringAsFixed(4),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w900,
                                                color: Colors.teal,
                                                fontSize: 16,
                                                fontFamily: 'monospace',
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    child: Divider(height: 1),
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      _buildKriteriaBox('C1: Rencana', c1),
                                      _buildKriteriaBox('C2: Waktu', c2),
                                      _buildKriteriaBox('C3: Anggaran', c3),
                                      _buildKriteriaBox('C4: Tepat LPJ', c4),
                                    ],
                                  ),
                                ],
                              ),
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

  Widget _buildKriteriaBox(String label, dynamic valueRaw) {
    num value = double.tryParse(valueRaw?.toString() ?? '0') ?? 0;
    return Expanded(
      child: Column(
        children: [
          Text(
            value.toStringAsFixed(1).replaceAll('.0', ''),
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.analytics_outlined,
              size: 64,
              color: Colors.blue.shade300,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Belum Ada Evaluasi',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Data ranking untuk tahun $_selectedTahun masih kosong.',
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}
