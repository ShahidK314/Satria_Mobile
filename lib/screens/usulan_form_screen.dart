import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/format_helper.dart';

class UsulanFormScreen extends StatefulWidget {
  final int? usulanId; // ✅ null = buat baru, ada = edit
  const UsulanFormScreen({super.key, this.usulanId});

  @override
  State<UsulanFormScreen> createState() => _UsulanFormScreenState();
}

class _UsulanFormScreenState extends State<UsulanFormScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  bool _isLoading = false;
  bool _isSubmitting = false;

  // Master data dari API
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
    // ✅ Jika ada usulanId, load data untuk edit
    if (widget.usulanId != null) {
      _loadEditData();
    }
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
        final data = body['data'] ?? {};
        final usulan = data['usulan'] ?? {};

        setState(() {
          _namaKegiatanCtrl.text = usulan['nama_kegiatan'] ?? '';
          _gambaranUmumCtrl.text = usulan['gambaran_umum'] ?? '';
          _penerimManfaatCtrl.text = usulan['penerima_manfaat'] ?? '';
          _strategiCtrl.text = usulan['strategi_pencapaian_keluaran'] ?? '';

          if (usulan['tanggal_mulai'] != null) {
            _tanggalMulai = DateTime.tryParse(usulan['tanggal_mulai']);
          }
          if (usulan['tanggal_selesai'] != null) {
            _tanggalSelesai = DateTime.tryParse(usulan['tanggal_selesai']);
          }
        });
      }
    } catch (e) {
      // ignore
    }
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
        final body = json.decode(response.body);
        final data = body['data'] ?? {};
        setState(() {
          _masterIku = data['master_iku'] ?? [];
          _masterSatuan = data['master_satuan'] ?? [];
          _masterKategori = data['master_kategori'] ?? [];
          // Init IKU items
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal load data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
    setState(() => _isLoading = false);
  }

  void _addRabItem() {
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
    for (var item in _indikatorItems) {
      total += int.tryParse(item['bobot'].text) ?? 0;
    }
    return total;
  }

  String _formatRupiah(double nominal) {
    return FormatHelper.rupiah(nominal);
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
      var item = _rabItems[i];
      if (item['deskripsi'].text.trim().isEmpty) {
        _showError('Deskripsi RAB item ${i + 1} wajib diisi!');
        return false;
      }
      if (item['kategori_id'] == null) {
        _showError('Kategori RAB item ${i + 1} wajib dipilih!');
        return false;
      }
      if (item['harga_satuan'].text.trim().isEmpty) {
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
    bool adaIndikator = _indikatorItems.any(
      (item) => item['indikator'].text.trim().isNotEmpty,
    );
    if (!adaIndikator) {
      _showError('Minimal 1 indikator kinerja harus diisi!');
      return false;
    }
    return true;
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  void _nextStep() {
    bool valid = false;
    if (_currentStep == 0) valid = _validateStep1();
    if (_currentStep == 1) valid = _validateStep2();
    if (!valid) return;

    setState(() => _currentStep++);
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _prevStep() {
    setState(() => _currentStep--);
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _submit(String action) async {
    if (!_validateStep3()) return;

    setState(() => _isSubmitting = true);

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      // Build RAB data
      List<Map<String, dynamic>> rabData = [];
      for (int i = 0; i < _rabItems.length; i++) {
        var item = _rabItems[i];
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

      // Build IKU data
      List<Map<String, dynamic>> ikuData = [];
      for (var item in _ikuItems) {
        if (item['selected'] == true && item['target'].text.trim().isNotEmpty) {
          ikuData.add({
            'iku_id': item['iku_id'].toString(),
            'target': item['target'].text,
          });
        }
      }

      // Build Indikator data
      List<Map<String, dynamic>> indikatorData = [];
      for (var item in _indikatorItems) {
        if (item['indikator'].text.trim().isNotEmpty) {
          indikatorData.add({
            'indikator': item['indikator'].text,
            'bulan_target': item['bulan_target'].text,
            'bobot': item['bobot'].text,
          });
        }
      }

      // Build metode & tahapan
      List<String> metode = _metodeControllers
          .map((c) => c.text.trim())
          .where((t) => t.isNotEmpty)
          .toList();
      List<String> tahapan = _tahapanControllers
          .map((c) => c.text.trim())
          .where((t) => t.isNotEmpty)
          .toList();

      // Build request body
      Map<String, String> body = {
        'action': action,
        'nama_kegiatan': _namaKegiatanCtrl.text,
        'gambaran_umum': _gambaranUmumCtrl.text,
        'penerima_manfaat': _penerimManfaatCtrl.text,
        'strategi_pencapaian_keluaran': _strategiCtrl.text,
        'tanggal_mulai': _tanggalMulai!.toIso8601String().substring(0, 10),
        'tanggal_selesai': _tanggalSelesai!.toIso8601String().substring(0, 10),
      };

      if (widget.usulanId != null) {
        body['id'] = widget.usulanId.toString();
      }

      // Add array fields
      for (int i = 0; i < metode.length; i++) {
        body['metode[$i]'] = metode[i];
      }
      for (int i = 0; i < tahapan.length; i++) {
        body['tahapan[$i]'] = tahapan[i];
      }
      for (int i = 0; i < rabData.length; i++) {
        rabData[i].forEach((key, value) {
          body['rab_data[$i][$key]'] = value;
        });
      }
      for (int i = 0; i < ikuData.length; i++) {
        ikuData[i].forEach((key, value) {
          body['iku_data[$i][$key]'] = value;
        });
      }
      for (int i = 0; i < indikatorData.length; i++) {
        indikatorData[i].forEach((key, value) {
          body['indikator_kinerja[$i][$key]'] = value;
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resBody['message'] ?? 'Berhasil disimpan'),
            backgroundColor: response.statusCode == 200
                ? Colors.green
                : Colors.red,
          ),
        );
        if (response.statusCode == 200) {
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }

    setState(() => _isSubmitting = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Usulan Baru',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.indigo))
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
    final steps = ['Info Dasar', 'RAB', 'IKU & Submit'];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      color: Colors.white,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(steps.length * 2 - 1, (index) {
          // Jika index ganjil, buat garis penghubung
          if (index % 2 != 0) {
            int stepIndex = index ~/ 2;
            bool isDone = stepIndex < _currentStep;
            return Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.only(
                  top: 15,
                ), // Sejajarkan dengan tengah lingkaran
                color: isDone ? Colors.green : Colors.grey.shade300,
              ),
            );
          }

          // Jika index genap, buat lingkaran angka & teks
          int stepIndex = index ~/ 2;
          bool isActive = stepIndex == _currentStep;
          bool isDone = stepIndex < _currentStep;

          return SizedBox(
            width: 80, // Kunci lebar agar teks bisa center dan wrap ke bawah
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: isDone
                      ? Colors.green
                      : isActive
                      ? Colors.indigo
                      : Colors.grey.shade200,
                  child: isDone
                      ? const Icon(Icons.check, color: Colors.white, size: 16)
                      : Text(
                          '${stepIndex + 1}',
                          style: TextStyle(
                            color: isActive
                                ? Colors.white
                                : Colors.grey.shade600,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                ),
                const SizedBox(height: 8),
                Text(
                  steps[stepIndex],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.2,
                    color: isActive ? Colors.indigo : Colors.grey.shade500,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // ============ STEP 1 ============
  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCard('Informasi Kegiatan', [
            _buildTextField(
              _namaKegiatanCtrl,
              'Nama Kegiatan *',
              Icons.title,
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              _gambaranUmumCtrl,
              'Gambaran Umum *',
              Icons.description,
              maxLines: 4,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              _penerimManfaatCtrl,
              'Penerima Manfaat',
              Icons.people,
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              _strategiCtrl,
              'Strategi Pencapaian',
              Icons.flag,
              maxLines: 3,
            ),
          ]),
          const SizedBox(height: 12),
          _buildCard('Tanggal Pelaksanaan', [
            _buildDatePicker('Tanggal Mulai *', _tanggalMulai, (date) {
              setState(() => _tanggalMulai = date);
            }),
            const SizedBox(height: 12),
            _buildDatePicker('Tanggal Selesai *', _tanggalSelesai, (date) {
              setState(() => _tanggalSelesai = date);
            }),
          ]),
          const SizedBox(height: 12),
          _buildCard('Metode Pelaksanaan', [
            ..._metodeControllers.asMap().entries.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: e.value,
                        decoration: InputDecoration(
                          hintText: 'Metode ${e.key + 1}',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.all(12),
                        ),
                      ),
                    ),
                    if (_metodeControllers.length > 1)
                      IconButton(
                        icon: const Icon(
                          Icons.remove_circle,
                          color: Colors.red,
                        ),
                        onPressed: () =>
                            setState(() => _metodeControllers.removeAt(e.key)),
                      ),
                  ],
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () => setState(
                () => _metodeControllers.add(TextEditingController()),
              ),
              icon: const Icon(Icons.add, color: Colors.indigo),
              label: const Text(
                'Tambah Metode',
                style: TextStyle(color: Colors.indigo),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          _buildCard('Tahapan Pelaksanaan', [
            ..._tahapanControllers.asMap().entries.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: e.value,
                        decoration: InputDecoration(
                          hintText: 'Tahapan ${e.key + 1}',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.all(12),
                        ),
                      ),
                    ),
                    if (_tahapanControllers.length > 1)
                      IconButton(
                        icon: const Icon(
                          Icons.remove_circle,
                          color: Colors.red,
                        ),
                        onPressed: () =>
                            setState(() => _tahapanControllers.removeAt(e.key)),
                      ),
                  ],
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () => setState(
                () => _tahapanControllers.add(TextEditingController()),
              ),
              icon: const Icon(Icons.add, color: Colors.indigo),
              label: const Text(
                'Tambah Tahapan',
                style: TextStyle(color: Colors.indigo),
              ),
            ),
          ]),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  // ============ STEP 2 ============
  Widget _buildStep2() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.indigo.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.indigo.shade200),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total RAB:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Rp ${FormatHelper.rupiah(_hitungTotalRab())}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ..._rabItems.asMap().entries.map(
            (e) => _buildRabItemCard(e.key, e.value),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _addRabItem,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.indigo,
                side: const BorderSide(color: Colors.indigo),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Item RAB'),
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildRabItemCard(int index, Map<String, dynamic> item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Item ${index + 1}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
                if (_rabItems.length > 1)
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                    onPressed: () => _removeRabItem(index),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: item['deskripsi'],
              decoration: InputDecoration(
                labelText: 'Deskripsi Item *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.all(10),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<dynamic>(
              value: item['kategori_id'],
              decoration: InputDecoration(
                labelText: 'Kategori *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
              ),
              items: _masterKategori
                  .map(
                    (k) => DropdownMenuItem(
                      value: k['id'],
                      child: Text(
                        k['nama_kategori'] ?? '-',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (val) => setState(() => item['kategori_id'] = val),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: item['volume_factor_1'],
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Volume 1',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.all(10),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<dynamic>(
                    value: item['satuan_factor_1_id'],
                    decoration: InputDecoration(
                      labelText: 'Satuan 1',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                    ),
                    items: _masterSatuan
                        .map(
                          (s) => DropdownMenuItem(
                            value: s['id'],
                            child: Text(
                              s['nama_satuan'] ?? '-',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) =>
                        setState(() => item['satuan_factor_1_id'] = val),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: item['volume_factor_2'],
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Volume 2',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.all(10),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<dynamic>(
                    value: item['satuan_factor_2_id'],
                    decoration: InputDecoration(
                      labelText: 'Satuan 2',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                    ),
                    items: _masterSatuan
                        .map(
                          (s) => DropdownMenuItem(
                            value: s['id'],
                            child: Text(
                              s['nama_satuan'] ?? '-',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) =>
                        setState(() => item['satuan_factor_2_id'] = val),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: item['harga_satuan'],
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Harga Satuan (Rp) *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.all(10),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Subtotal:', style: TextStyle(fontSize: 12)),
                  Text(
                    FormatHelper.rupiahFull(
                      (double.tryParse(item['volume_factor_1'].text) ?? 0) *
                          (double.tryParse(item['volume_factor_2'].text) ?? 0) *
                          (double.tryParse(
                                item['harga_satuan'].text.replaceAll('.', ''),
                              ) ??
                              0),
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============ STEP 3 ============
  Widget _buildStep3() {
    int totalBobot = _hitungTotalBobot();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Indikator Kinerja
          _buildCard('Indikator Kinerja *', [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: totalBobot == 100
                    ? Colors.green.shade50
                    : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Bobot:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '$totalBobot%',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: totalBobot == 100 ? Colors.green : Colors.orange,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ..._indikatorItems.asMap().entries.map(
              (e) => _buildIndikatorRow(e.key, e.value),
            ),
            TextButton.icon(
              onPressed: () => setState(
                () => _indikatorItems.add({
                  'indikator': TextEditingController(),
                  'bulan_target': TextEditingController(),
                  'bobot': TextEditingController(),
                }),
              ),
              icon: const Icon(Icons.add, color: Colors.indigo),
              label: const Text(
                'Tambah Indikator',
                style: TextStyle(color: Colors.indigo),
              ),
            ),
          ]),
          const SizedBox(height: 12),

          // IKU
          if (_masterIku.isNotEmpty)
            _buildCard('IKU (Indikator Kinerja Utama)', [
              const Text(
                'Pilih IKU yang relevan:',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              ..._ikuItems.asMap().entries.map(
                (e) => _buildIkuRow(e.key, e.value),
              ),
            ]),
          const SizedBox(height: 12),

          // Summary
          _buildCard('Ringkasan', [
            _buildInfoRow(Icons.title, 'Nama Kegiatan', _namaKegiatanCtrl.text),
            _buildInfoRow(
              Icons.calendar_today,
              'Tanggal Mulai',
              _tanggalMulai?.toIso8601String().substring(0, 10) ?? '-',
            ),
            _buildInfoRow(
              Icons.calendar_today_outlined,
              'Tanggal Selesai',
              _tanggalSelesai?.toIso8601String().substring(0, 10) ?? '-',
            ),
            _buildInfoRow(
              Icons.attach_money,
              'Total RAB',
              FormatHelper.rupiahFull(_hitungTotalRab()),
            ),
            _buildInfoRow(
              Icons.list,
              'Jumlah Item RAB',
              '${_rabItems.length} item',
            ),
          ]),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildIndikatorRow(int index, Map<String, dynamic> item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.grey.shade50,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: item['indikator'],
                    decoration: InputDecoration(
                      labelText: 'Indikator ${index + 1}',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.all(8),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: TextField(
                    controller: item['bobot'],
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Bobot%',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.all(8),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                if (_indikatorItems.length > 1)
                  IconButton(
                    icon: const Icon(
                      Icons.remove_circle,
                      color: Colors.red,
                      size: 20,
                    ),
                    onPressed: () =>
                        setState(() => _indikatorItems.removeAt(index)),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            TextField(
              controller: item['bulan_target'],
              decoration: InputDecoration(
                labelText: 'Bulan Target (contoh: Januari 2025)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.all(8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIkuRow(int index, Map<String, dynamic> item) {
    return CheckboxListTile(
      value: item['selected'] ?? false,
      onChanged: (val) => setState(() => item['selected'] = val),
      title: Text(
        item['deskripsi'] ?? '-',
        style: const TextStyle(fontSize: 13),
      ),
      subtitle: item['selected'] == true
          ? TextField(
              controller: item['target'],
              decoration: InputDecoration(
                hintText: 'Target pencapaian...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                contentPadding: const EdgeInsets.all(8),
                isDense: true,
              ),
            )
          : null,
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
    );
  }

  // ============ HELPERS ============
  Widget _buildCard(String title, List<Widget> children) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.all(12),
      ),
    );
  }

  Widget _buildDatePicker(
    String label,
    DateTime? value,
    Function(DateTime) onPick,
  ) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        );
        if (picked != null) onPick(picked);
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, size: 20, color: Colors.indigo),
            const SizedBox(width: 12),
            Text(
              value != null ? value.toIso8601String().substring(0, 10) : label,
              style: TextStyle(
                color: value != null ? Colors.black : Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.indigo),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: _prevStep,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Kembali'),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: _currentStep < 2
                ? ElevatedButton(
                    onPressed: _nextStep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Lanjut',
                      style: TextStyle(fontWeight: FontWeight.bold),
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
                            foregroundColor: Colors.indigo,
                            side: const BorderSide(color: Colors.indigo),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text('Simpan Draft'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isSubmitting
                              ? null
                              : () => _submit('ajukan'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Ajukan',
                                  style: TextStyle(fontWeight: FontWeight.bold),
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
