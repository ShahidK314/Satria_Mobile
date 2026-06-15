import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/format_helper.dart';

class UsulanFormScreen extends StatefulWidget {
  final int? usulanId;
  const UsulanFormScreen({super.key, this.usulanId});

  @override
  State<UsulanFormScreen> createState() => _UsulanFormScreenState();
}

class _UsulanFormScreenState extends State<UsulanFormScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  bool _isLoading = false;
  bool _isSubmitting = false;

  List<dynamic> _masterIku = [];
  List<dynamic> _masterSatuan = [];
  List<dynamic> _masterKategori = [];

  // Step 1 - Info Dasar
  final _namaKegiatanCtrl = TextEditingController();
  final _gambaranUmumCtrl = TextEditingController();
  final _penerimManfaatCtrl = TextEditingController();
  final _strategiCtrl = TextEditingController();
  DateTime? _tanggalMulai;
  DateTime? _tanggalSelesai;
  List<TextEditingController> _metodeControllers = [TextEditingController()];
  List<TextEditingController> _tahapanControllers = [TextEditingController()];

  // Step 2 - RAB
  List<Map<String, dynamic>> _rabItems = [];

  // Step 3 - IKU & Indikator
  List<Map<String, dynamic>> _ikuItems = [];
  List<Map<String, dynamic>> _indikatorItems = [
    {
      'indikator': TextEditingController(),
      'bulan_target': TextEditingController(),
      'bobot': TextEditingController(),
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadMasterData();
    _addRabItem();
    if (widget.usulanId != null) _loadEditData();
  }

  Future<void> _loadEditData() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/usulan/edit?id=${widget.usulanId}'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final usulan = body['data']?['usulan'] ?? {};
        setState(() {
          _namaKegiatanCtrl.text = usulan['nama_kegiatan'] ?? '';
          _gambaranUmumCtrl.text = usulan['gambaran_umum'] ?? '';
          _penerimManfaatCtrl.text = usulan['penerima_manfaat'] ?? '';
          _strategiCtrl.text = usulan['strategi_pencapaian_keluaran'] ?? '';
          if (usulan['tanggal_mulai'] != null)
            _tanggalMulai = DateTime.tryParse(usulan['tanggal_mulai']);
          if (usulan['tanggal_selesai'] != null)
            _tanggalSelesai = DateTime.tryParse(usulan['tanggal_selesai']);
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _namaKegiatanCtrl.dispose();
    _gambaranUmumCtrl.dispose();
    _penerimManfaatCtrl.dispose();
    _strategiCtrl.dispose();
    for (var c in _metodeControllers) c.dispose();
    for (var c in _tahapanControllers) c.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadMasterData() async {
    setState(() => _isLoading = true);
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/usulan/create'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'] ?? {};
        setState(() {
          _masterIku = data['master_iku'] ?? [];
          _masterSatuan = data['master_satuan'] ?? [];
          _masterKategori = data['master_kategori'] ?? [];
          _ikuItems = _masterIku
              .map(
                (iku) => {
                  'iku_id': iku['id'],
                  'deskripsi': iku['deskripsi_iku'],
                  'target': TextEditingController(),
                  'selected': false,
                },
              )
              .toList();
        });
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal load data: $e'),
            backgroundColor: Colors.red,
          ),
        );
    }
    setState(() => _isLoading = false);
  }

  void _addRabItem() {
    HapticFeedback.lightImpact();
    setState(() {
      _rabItems.add({
        'deskripsi': TextEditingController(),
        'kategori_id': null,
        'volume_factor_1': TextEditingController(text: '1'),
        'satuan_factor_1_id': null,
        'volume_factor_2': TextEditingController(text: '1'),
        'satuan_factor_2_id': null,
        'harga_satuan': TextEditingController(),
      });
    });
  }

  void _removeRabItem(int index) {
    HapticFeedback.lightImpact();
    setState(() => _rabItems.removeAt(index));
  }

  double _hitungTotalRab() {
    double total = 0;
    for (var item in _rabItems) {
      double v1 = double.tryParse(item['volume_factor_1'].text) ?? 0;
      double v2 = double.tryParse(item['volume_factor_2'].text) ?? 0;
      double harga =
          double.tryParse(
            item['harga_satuan'].text.replaceAll('.', '').replaceAll(',', ''),
          ) ??
          0;
      total += v1 * v2 * harga;
    }
    return total;
  }

  int _hitungTotalBobot() {
    int total = 0;
    for (var item in _indikatorItems)
      total += int.tryParse(item['bobot'].text) ?? 0;
    return total;
  }

  void _showError(String msg) {
    HapticFeedback.heavyImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  bool _validateStep1() {
    if (_namaKegiatanCtrl.text.trim().isEmpty) {
      _showError('Nama kegiatan wajib diisi!');
      return false;
    }
    if (_gambaranUmumCtrl.text.trim().isEmpty) {
      _showError('Gambaran umum wajib diisi!');
      return false;
    }
    if (_tanggalMulai == null || _tanggalSelesai == null) {
      _showError('Tanggal mulai dan selesai wajib diisi!');
      return false;
    }
    if (_tanggalSelesai!.isBefore(_tanggalMulai!)) {
      _showError('Tanggal selesai tidak boleh sebelum tanggal mulai!');
      return false;
    }
    return true;
  }

  bool _validateStep2() {
    if (_rabItems.isEmpty) {
      _showError('Minimal 1 item RAB harus diisi!');
      return false;
    }
    for (int i = 0; i < _rabItems.length; i++) {
      if (_rabItems[i]['deskripsi'].text.trim().isEmpty) {
        _showError('Deskripsi RAB item ${i + 1} wajib diisi!');
        return false;
      }
      if (_rabItems[i]['kategori_id'] == null) {
        _showError('Kategori RAB item ${i + 1} wajib dipilih!');
        return false;
      }
      if (_rabItems[i]['harga_satuan'].text.trim().isEmpty) {
        _showError('Harga satuan RAB item ${i + 1} wajib diisi!');
        return false;
      }
    }
    if (_hitungTotalRab() <= 0) {
      _showError('Total RAB harus lebih dari 0!');
      return false;
    }
    return true;
  }

  bool _validateStep3() {
    int totalBobot = _hitungTotalBobot();
    if (totalBobot != 100) {
      _showError(
        'Total bobot indikator kinerja harus 100%! (Saat ini: $totalBobot%)',
      );
      return false;
    }
    if (!_indikatorItems.any(
      (item) => item['indikator'].text.trim().isNotEmpty,
    )) {
      _showError('Minimal 1 indikator kinerja harus diisi!');
      return false;
    }
    return true;
  }

  void _nextStep() {
    bool valid = false;
    if (_currentStep == 0) valid = _validateStep1();
    if (_currentStep == 1) valid = _validateStep2();
    if (!valid) return;
    HapticFeedback.selectionClick();
    setState(() => _currentStep++);
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _prevStep() {
    HapticFeedback.selectionClick();
    setState(() => _currentStep--);
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _submit(String action) async {
    if (!_validateStep3()) return;
    HapticFeedback.mediumImpact();
    setState(() => _isSubmitting = true);

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      List<Map<String, dynamic>> rabData = [];
      for (var item in _rabItems) {
        double v1 = double.tryParse(item['volume_factor_1'].text) ?? 1;
        double v2 = double.tryParse(item['volume_factor_2'].text) ?? 1;
        double harga =
            double.tryParse(item['harga_satuan'].text.replaceAll('.', '')) ?? 0;
        rabData.add({
          'deskripsi': item['deskripsi'].text,
          'kategori_id': item['kategori_id'].toString(),
          'volume_factor_1': v1.toString(),
          'satuan_factor_1_id': item['satuan_factor_1_id']?.toString() ?? '',
          'volume_factor_2': v2.toString(),
          'satuan_factor_2_id': item['satuan_factor_2_id']?.toString() ?? '',
          'harga_satuan': harga.toString(),
          'total_volume': (v1 * v2).toString(),
        });
      }

      List<Map<String, dynamic>> ikuData = [];
      for (var item in _ikuItems) {
        if (item['selected'] == true && item['target'].text.trim().isNotEmpty)
          ikuData.add({
            'iku_id': item['iku_id'].toString(),
            'target': item['target'].text,
          });
      }

      List<Map<String, dynamic>> indikatorData = [];
      for (var item in _indikatorItems) {
        if (item['indikator'].text.trim().isNotEmpty)
          indikatorData.add({
            'indikator': item['indikator'].text,
            'bulan_target': item['bulan_target'].text,
            'bobot': item['bobot'].text,
          });
      }

      List<String> metode = _metodeControllers
          .map((c) => c.text.trim())
          .where((t) => t.isNotEmpty)
          .toList();
      List<String> tahapan = _tahapanControllers
          .map((c) => c.text.trim())
          .where((t) => t.isNotEmpty)
          .toList();

      Map<String, String> body = {
        'action': action,
        'nama_kegiatan': _namaKegiatanCtrl.text,
        'gambaran_umum': _gambaranUmumCtrl.text,
        'penerima_manfaat': _penerimManfaatCtrl.text,
        'strategi_pencapaian_keluaran': _strategiCtrl.text,
        'tanggal_mulai': _tanggalMulai!.toIso8601String().substring(0, 10),
        'tanggal_selesai': _tanggalSelesai!.toIso8601String().substring(0, 10),
      };

      if (widget.usulanId != null) body['id'] = widget.usulanId.toString();
      for (int i = 0; i < metode.length; i++) body['metode[$i]'] = metode[i];
      for (int i = 0; i < tahapan.length; i++) body['tahapan[$i]'] = tahapan[i];

      for (int i = 0; i < rabData.length; i++) {
        rabData[i].forEach((key, value) {
          body['rab_data[$i][$key]'] = value?.toString() ?? '';
        });
      }
      for (int i = 0; i < ikuData.length; i++) {
        ikuData[i].forEach((key, value) {
          body['iku_data[$i][$key]'] = value?.toString() ?? '';
        });
      }
      for (int i = 0; i < indikatorData.length; i++) {
        indikatorData[i].forEach((key, value) {
          body['indikator_kinerja[$i][$key]'] = value?.toString() ?? '';
        });
      }

      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/api/usulan/process-store'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: body,
      );
      final resBody = json.decode(response.body);

      if (mounted) {
        HapticFeedback.heavyImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resBody['message'] ?? 'Berhasil disimpan'),
            backgroundColor: response.statusCode == 200
                ? Colors.green
                : Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
        if (response.statusCode == 200) Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
    }
    setState(() => _isSubmitting = false);
  }

  // Helper untuk mendapatkan nama Kategori & Satuan di Summary
  String _getKategoriName(dynamic id) {
    if (id == null) return '-';
    final match = _masterKategori
        .where((k) => k['id'].toString() == id.toString())
        .toList();
    return match.isNotEmpty ? match.first['nama_kategori'] : '-';
  }

  String _getSatuanName(dynamic id) {
    if (id == null) return '';
    final match = _masterSatuan
        .where((s) => s['id'].toString() == id.toString())
        .toList();
    return match.isNotEmpty ? match.first['nama_satuan'] : '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          widget.usulanId == null ? 'Usulan Baru' : 'Edit Usulan',
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: const Color(0xFF312E81), // Indigo 900
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF312E81)),
            )
          : Column(
              children: [
                _buildStepIndicator(),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [_buildStep1(), _buildStep2(), _buildStep3()],
                  ),
                ),
                _buildBottomNav(),
              ],
            ),
    );
  }

  Widget _buildStepIndicator() {
    final steps = ['KAK', 'RAB', 'Finalisasi'];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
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
        children: List.generate(steps.length * 2 - 1, (index) {
          if (index % 2 != 0) {
            bool isDone = (index ~/ 2) < _currentStep;
            return Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                color: isDone ? Colors.green : Colors.grey.shade200,
              ),
            );
          }
          int stepIndex = index ~/ 2;
          bool isActive = stepIndex == _currentStep;
          bool isDone = stepIndex < _currentStep;

          return SizedBox(
            width: 65,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isDone
                        ? Colors.green
                        : (isActive
                              ? const Color(0xFF312E81)
                              : Colors.grey.shade100),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isActive || isDone
                          ? Colors.transparent
                          : Colors.grey.shade300,
                    ),
                  ),
                  child: Center(
                    child: isDone
                        ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 16,
                          )
                        : Text(
                            '${stepIndex + 1}',
                            style: TextStyle(
                              color: isActive
                                  ? Colors.white
                                  : Colors.grey.shade500,
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  steps[stepIndex],
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isActive ? FontWeight.w900 : FontWeight.w600,
                    color: isActive
                        ? const Color(0xFF0F172A)
                        : Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // ============ STEP 1 (KAK) ============
  Widget _buildStep1() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // CARD: INFORMASI UTAMA
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: Colors.indigo.shade700,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Informasi Utama KAK',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  _namaKegiatanCtrl,
                  'Nama Kegiatan *',
                  Icons.title_rounded,
                  maxLines: 2,
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  _gambaranUmumCtrl,
                  'Gambaran Umum *',
                  Icons.description_rounded,
                  maxLines: 4,
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  _penerimManfaatCtrl,
                  'Penerima Manfaat',
                  Icons.people_alt_rounded,
                  maxLines: 2,
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  _strategiCtrl,
                  'Strategi Pencapaian',
                  Icons.flag_rounded,
                  maxLines: 3,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // CARD: JADWAL PELAKSANAAN
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.event_note_rounded,
                      color: Colors.indigo.shade700,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Jadwal Pelaksanaan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildDatePicker(
                        'Mulai *',
                        _tanggalMulai,
                        (d) => setState(() => _tanggalMulai = d),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDatePicker(
                        'Selesai *',
                        _tanggalSelesai,
                        (d) => setState(() => _tanggalSelesai = d),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // CARD: METODE & TAHAPAN
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDynamicList('Metode Pelaksanaan', _metodeControllers),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(height: 1),
                ),
                _buildDynamicList('Tahapan Pelaksanaan', _tahapanControllers),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildDynamicList(
    String title,
    List<TextEditingController> controllers,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.format_list_numbered_rounded,
              color: Colors.indigo.shade700,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...controllers.asMap().entries.map(
          (e) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    e.value,
                    '${title.split(' ')[0]} ${e.key + 1}',
                    Icons.check_circle_outline_rounded,
                  ),
                ),
                if (controllers.length > 1)
                  IconButton(
                    icon: const Icon(
                      Icons.remove_circle_rounded,
                      color: Colors.redAccent,
                    ),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      setState(() => controllers.removeAt(e.key));
                    },
                  ),
              ],
            ),
          ),
        ),
        TextButton.icon(
          onPressed: () {
            HapticFeedback.selectionClick();
            setState(() => controllers.add(TextEditingController()));
          },
          icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
          label: Text(
            'Tambah ${title.split(' ')[0]}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          style: TextButton.styleFrom(foregroundColor: const Color(0xFF312E81)),
        ),
      ],
    );
  }

  // ============ STEP 2 (RAB) ============
  Widget _buildStep2() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF312E81), Color(0xFF4338CA)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.indigo.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'TOTAL RAB',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Colors.white70,
                    fontSize: 11,
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  FormatHelper.rupiahFull(_hitungTotalRab()),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ..._rabItems.asMap().entries.map(
            (e) => _buildRabItemCard(e.key, e.value),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _addRabItem,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF312E81),
                side: const BorderSide(color: Color(0xFF312E81), width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text(
                'Tambah Item RAB',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildRabItemCard(int index, Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Color(0xFF312E81),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Detail Item RAB',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                if (_rabItems.length > 1)
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.red,
                      size: 20,
                    ),
                    onPressed: () => _removeRabItem(index),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildTextField(
                  item['deskripsi'],
                  'Deskripsi Item *',
                  Icons.inventory_2_rounded,
                ),
                const SizedBox(height: 12),
                _buildDropdown(
                  'Kategori *',
                  item['kategori_id'],
                  _masterKategori,
                  'nama_kategori',
                  (v) => setState(() => item['kategori_id'] = v),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        item['volume_factor_1'],
                        'Vol 1',
                        Icons.format_list_numbered_rounded,
                        isNumber: true,
                        onChange: () => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildDropdown(
                        'Satuan 1',
                        item['satuan_factor_1_id'],
                        _masterSatuan,
                        'nama_satuan',
                        (v) => setState(() => item['satuan_factor_1_id'] = v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        item['volume_factor_2'],
                        'Vol 2',
                        Icons.format_list_numbered_rounded,
                        isNumber: true,
                        onChange: () => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildDropdown(
                        'Satuan 2',
                        item['satuan_factor_2_id'],
                        _masterSatuan,
                        'nama_satuan',
                        (v) => setState(() => item['satuan_factor_2_id'] = v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  item['harga_satuan'],
                  'Harga Satuan (Rp) *',
                  Icons.sell_rounded,
                  isNumber: true,
                  onChange: () => setState(() {}),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Subtotal Item:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Colors.green,
                        ),
                      ),
                      Text(
                        FormatHelper.rupiahFull(
                          (double.tryParse(item['volume_factor_1'].text) ?? 0) *
                              (double.tryParse(item['volume_factor_2'].text) ??
                                  0) *
                              (double.tryParse(
                                    item['harga_satuan'].text.replaceAll(
                                      '.',
                                      '',
                                    ),
                                  ) ??
                                  0),
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Colors.green,
                          fontSize: 14,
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

  // ============ STEP 3 (FINALISASI & RINGKASAN) ============
  Widget _buildStep3() {
    int totalBobot = _hitungTotalBobot();
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: totalBobot == 100
                  ? Colors.green.shade50
                  : Colors.orange.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: totalBobot == 100
                    ? Colors.green.shade200
                    : Colors.orange.shade200,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Bobot Indikator',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: totalBobot == 100
                        ? Colors.green.shade800
                        : Colors.orange.shade800,
                  ),
                ),
                Text(
                  '$totalBobot%',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                    color: totalBobot == 100 ? Colors.green : Colors.orange,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Indikator Kinerja *',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),

          ..._indikatorItems.asMap().entries.map(
            (e) => _buildIndikatorRow(e.key, e.value),
          ),

          TextButton.icon(
            onPressed: () {
              HapticFeedback.selectionClick();
              setState(
                () => _indikatorItems.add({
                  'indikator': TextEditingController(),
                  'bulan_target': TextEditingController(),
                  'bobot': TextEditingController(),
                }),
              );
            },
            icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
            label: const Text(
              'Tambah Indikator',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF312E81),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Divider(height: 1),
          ),

          if (_masterIku.isNotEmpty) ...[
            const Text(
              'Indikator Kinerja Utama (IKU)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pilih IKU yang relevan dan isi targetnya',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 16),
            ..._ikuItems.asMap().entries.map(
              (e) => _buildIkuRow(e.key, e.value),
            ),
          ],

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Divider(height: 1, thickness: 2, color: Color(0xFFE2E8F0)),
          ),

          // 👇 KARTU RINGKASAN FINAL 👇
          const Center(
            child: Text(
              'VERIFIKASI DATA FINAL',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: Colors.grey,
                letterSpacing: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 1. RINGKASAN UTAMA
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.indigo.shade100, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.indigo.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade50,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(15),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.assignment_turned_in_rounded,
                        size: 18,
                        color: Colors.indigo.shade700,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Ringkasan Usulan',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Colors.indigo.shade900,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _buildSummaryItem(
                        Icons.title_rounded,
                        Colors.blue,
                        'Nama Kegiatan',
                        _namaKegiatanCtrl.text.isNotEmpty
                            ? _namaKegiatanCtrl.text
                            : '-',
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                      ),
                      _buildSummaryItem(
                        Icons.date_range_rounded,
                        Colors.orange,
                        'Jadwal Pelaksanaan',
                        '${_tanggalMulai?.toIso8601String().substring(0, 10) ?? '-'} s/d ${_tanggalSelesai?.toIso8601String().substring(0, 10) ?? '-'}',
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                      ),
                      _buildSummaryItem(
                        Icons.inventory_2_rounded,
                        Colors.purple,
                        'Jumlah Item RAB',
                        '${_rabItems.length} Item Kebutuhan',
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                      ),
                      _buildSummaryItem(
                        Icons.account_balance_wallet_rounded,
                        Colors.green,
                        'Estimasi Total RAB',
                        FormatHelper.rupiahFull(_hitungTotalRab()),
                        isBold: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. DETAIL KAK
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200, width: 1.5),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(15),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.text_snippet_rounded,
                        size: 18,
                        color: Color(0xFF475569),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Detail KAK',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF1E293B),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextSummary(
                        'Gambaran Umum',
                        _gambaranUmumCtrl.text,
                      ),
                      const SizedBox(height: 12),
                      _buildTextSummary(
                        'Penerima Manfaat',
                        _penerimManfaatCtrl.text,
                      ),
                      const SizedBox(height: 12),
                      _buildTextSummary(
                        'Strategi Pencapaian',
                        _strategiCtrl.text,
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                      ),
                      _buildListSummary(
                        'Metode Pelaksanaan',
                        _metodeControllers,
                      ),
                      const SizedBox(height: 12),
                      _buildListSummary(
                        'Tahapan Pelaksanaan',
                        _tahapanControllers,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 3. RINCIAN RAB
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200, width: 1.5),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(15),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.shopping_cart_rounded,
                        size: 18,
                        color: Color(0xFF475569),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Rincian RAB',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF1E293B),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: _rabItems.asMap().entries.map((e) {
                      int idx = e.key + 1;
                      var item = e.value;
                      double v1 =
                          double.tryParse(item['volume_factor_1'].text) ?? 0;
                      double v2 =
                          double.tryParse(item['volume_factor_2'].text) ?? 0;
                      double hrg =
                          double.tryParse(
                            item['harga_satuan'].text.replaceAll('.', ''),
                          ) ??
                          0;
                      String s1 = _getSatuanName(item['satuan_factor_1_id']);
                      String s2 = _getSatuanName(item['satuan_factor_2_id']);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$idx.',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF475569),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['deskripsi'].text.isNotEmpty
                                        ? item['deskripsi'].text
                                        : 'Item Kosong',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _getKategoriName(item['kategori_id']),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade500,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Vol: $v1 $s1 x $v2 $s2',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                  Text(
                                    'Hrg: ${FormatHelper.rupiahFull(hrg)}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              FormatHelper.rupiahFull(v1 * v2 * hrg),
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                color: Colors.green,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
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

  // WIDGET BANTUAN UNTUK KARTU RINGKASAN PREMIUM
  Widget _buildSummaryItem(
    IconData icon,
    MaterialColor color,
    String label,
    String value, {
    bool isBold = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: color.shade700),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
                  fontSize: isBold ? 15 : 13,
                  color: isBold ? color.shade700 : const Color(0xFF0F172A),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextSummary(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value.isNotEmpty ? value : '-',
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildListSummary(
    String title,
    List<TextEditingController> controllers,
  ) {
    List<String> items = controllers
        .map((c) => c.text.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        if (items.isEmpty)
          const Text(
            '-',
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF0F172A),
              fontWeight: FontWeight.w600,
            ),
          )
        else
          ...items.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(color: Color(0xFF475569))),
                  Expanded(
                    child: Text(
                      e,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF0F172A),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildIndikatorRow(int index, Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildTextField(
                  item['indikator'],
                  'Indikator ${index + 1}',
                  Icons.track_changes_rounded,
                  onChange: () => setState(() {}),
                ),
              ),
              if (_indikatorItems.length > 1) ...[
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(
                    Icons.remove_circle_rounded,
                    color: Colors.red,
                  ),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    setState(() => _indikatorItems.removeAt(index));
                  },
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: _buildTextField(
                  item['bulan_target'],
                  'Bulan Target',
                  Icons.event_available_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: _buildTextField(
                  item['bobot'],
                  'Bobot (%)',
                  Icons.percent_rounded,
                  isNumber: true,
                  onChange: () => setState(() {}),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIkuRow(int index, Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: item['selected'] ? Colors.indigo.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: item['selected']
              ? Colors.indigo.shade200
              : Colors.grey.shade200,
        ),
      ),
      child: CheckboxListTile(
        activeColor: const Color(0xFF312E81),
        value: item['selected'] ?? false,
        onChanged: (val) {
          HapticFeedback.selectionClick();
          setState(() => item['selected'] = val);
        },
        title: Text(
          item['deskripsi'] ?? '-',
          style: TextStyle(
            fontSize: 12,
            fontWeight: item['selected'] ? FontWeight.w800 : FontWeight.w600,
            color: const Color(0xFF0F172A),
          ),
        ),
        subtitle: item['selected'] == true
            ? Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _buildTextField(
                  item['target'],
                  'Target pencapaian...',
                  Icons.flag_rounded,
                ),
              )
            : null,
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
    );
  }

  // ============ WIDGET HELPERS ============
  Widget _buildTextField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    int maxLines = 1,
    bool isNumber = false,
    VoidCallback? onChange,
  }) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      onChanged: (_) {
        if (onChange != null) onChange();
      },
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 18, color: Colors.grey.shade500),
        filled: true,
        fillColor: const Color(0xFFF1F5F9), // Slate 100
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF312E81), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    dynamic value,
    List<dynamic> items,
    String textKey,
    Function(dynamic) onChanged,
  ) {
    return DropdownButtonFormField<dynamic>(
      isExpanded: true,
      value: value,
      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey),
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: const Color(0xFFF1F5F9),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
      items: items
          .map(
            (i) => DropdownMenuItem(
              value: i['id'],
              child: Text(
                i[textKey]?.toString() ?? '-',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: (val) {
        HapticFeedback.selectionClick();
        onChanged(val);
      },
    );
  }

  Widget _buildDatePicker(
    String label,
    DateTime? value,
    Function(DateTime) onPick,
  ) {
    return InkWell(
      onTap: () async {
        HapticFeedback.selectionClick();
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          builder: (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(
                primary: Color(0xFF312E81),
                onPrimary: Colors.white,
                onSurface: Color(0xFF0F172A),
              ),
            ),
            child: child!,
          ),
        );
        if (picked != null) onPick(picked);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_month_rounded,
              size: 18,
              color: value != null
                  ? const Color(0xFF312E81)
                  : Colors.grey.shade500,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                value != null
                    ? value.toIso8601String().substring(0, 10)
                    : label,
                style: TextStyle(
                  color: value != null
                      ? const Color(0xFF0F172A)
                      : Colors.grey.shade600,
                  fontWeight: value != null ? FontWeight.bold : FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              flex: 1,
              child: OutlinedButton(
                onPressed: _prevStep,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  side: BorderSide(color: Colors.grey.shade300, width: 1.5),
                ),
                child: const Text(
                  'Kembali',
                  style: TextStyle(
                    color: Color(0xFF475569),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: _currentStep < 2
                ? ElevatedButton(
                    onPressed: _nextStep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF312E81),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Lanjutkan',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  )
                : Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _isSubmitting
                              ? null
                              : () => _submit('draft'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.orange.shade700,
                            side: BorderSide(
                              color: Colors.orange.shade300,
                              width: 1.5,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Simpan Draft',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isSubmitting
                              ? null
                              : () => _submit('ajukan'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade600,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Ajukan',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
