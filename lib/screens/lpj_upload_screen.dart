import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../services/lpj_service.dart';
import '../utils/format_helper.dart';

class LpjUploadScreen extends StatefulWidget {
  final int lpjId;
  const LpjUploadScreen({super.key, required this.lpjId});

  @override
  State<LpjUploadScreen> createState() => _LpjUploadScreenState();
}

class _LpjUploadScreenState extends State<LpjUploadScreen> {
  final LpjService _lpjService = LpjService();

  Map<String, dynamic>? _lpjInfo;
  List<dynamic> _rabItems = [];
  bool _isLoading = true;
  bool _isSubmitting = false;

  final Map<int, TextEditingController> _nominalControllers = {};
  final Map<int, TextEditingController> _keteranganControllers = {};

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  @override
  void dispose() {
    for (var ctrl in _nominalControllers.values) {
      ctrl.dispose();
    }
    for (var ctrl in _keteranganControllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  Future<void> _loadDetail() async {
    setState(() => _isLoading = true);
    final result = await _lpjService.fetchUploadDetail(widget.lpjId);

    if (mounted) {
      if (result['status'] == 'success') {
        final data = result['data'];
        setState(() {
          _lpjInfo = data['lpj_info'];
          _rabItems = data['rab_items'] ?? [];

          for (var item in _rabItems) {
            int rabId = item['rab_id'];

            double realisasiValue = 0;
            if (item['total_realisasi'] != null) {
              realisasiValue =
                  double.tryParse(item['total_realisasi'].toString()) ?? 0;
            }

            _nominalControllers[rabId] = TextEditingController(
              text: realisasiValue > 0 ? realisasiValue.toInt().toString() : '',
            );

            _keteranganControllers[rabId] = TextEditingController(
              text: item['keterangan'] ?? '',
            );
          }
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

  // 👇 FUNGSI OCR YANG SUDAH DISEMPURNAKAN (ULTIMATE SMART ALGORITHM) 👇
  Future<void> _scanStrukWithOCR(int rabId) async {
    final ImagePicker picker = ImagePicker();

    final XFile? image = await showDialog<XFile?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pilih Sumber Foto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.teal),
              title: const Text('Ambil dari Kamera'),
              onTap: () async {
                Navigator.pop(
                  ctx,
                  await picker.pickImage(source: ImageSource.camera),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.teal),
              title: const Text('Pilih dari Galeri'),
              onTap: () async {
                Navigator.pop(
                  ctx,
                  await picker.pickImage(source: ImageSource.gallery),
                );
              },
            ),
          ],
        ),
      ),
    );

    if (image != null) {
      setState(() => _isLoading = true);
      try {
        final inputImage = InputImage.fromFilePath(image.path);
        final textRecognizer = TextRecognizer(
          script: TextRecognitionScript.latin,
        );

        final RecognizedText recognizedText = await textRecognizer.processImage(
          inputImage,
        );
        String fullText = recognizedText.text;

        // 🔥 ALGORITMA PENYARINGAN 3 TAHAP (ANTI-NOMOR HP) 🔥
        List<int> validNumbers = [];

        // TAHAP 1: Cari angka yang didahului "Rp" atau "Rp." (Paling Akurat)
        RegExp rpRegExp = RegExp(
          r'rp\s*\.?\s*(\d{1,3}(?:[.,]\d{3})*(?:[.,]\d{1,2})?|\d+)',
          caseSensitive: false,
        );
        for (final match in rpRegExp.allMatches(fullText)) {
          String cleanNumStr = match.group(1)!;
          // Hapus desimal koma nol nol (,00) di belakang
          cleanNumStr = cleanNumStr.replaceAll(RegExp(r'[.,]\d{1,2}$'), '');
          // Hapus sisa titik dan koma ribuan
          cleanNumStr = cleanNumStr.replaceAll(RegExp(r'[.,]'), '');

          int? val = int.tryParse(cleanNumStr);
          if (val != null && val >= 1000) validNumbers.add(val);
        }

        // TAHAP 2: Jika "Rp" tidak ada, cari angka dengan format titik (Misal: 70.000)
        if (validNumbers.isEmpty) {
          RegExp formattedMoneyRegExp = RegExp(r'\b\d{1,3}(?:[.,]\d{3})+\b');
          for (final match in formattedMoneyRegExp.allMatches(fullText)) {
            String cleanNumStr = match.group(0)!;
            cleanNumStr = cleanNumStr.replaceAll(RegExp(r'[.,]'), '');
            int? val = int.tryParse(cleanNumStr);
            if (val != null && val >= 1000) validNumbers.add(val);
          }
        }

        // TAHAP 3: Fallback (Struk kotor/pudar). Cari angka gabung 4-8 digit.
        // SYARAT MUTLAK: Tidak boleh diawali angka 0 agar nomor telepon terblokir.
        if (validNumbers.isEmpty) {
          RegExp fallbackRegExp = RegExp(r'\b[1-9]\d{3,7}\b');
          for (final match in fallbackRegExp.allMatches(fullText)) {
            int? val = int.tryParse(match.group(0)!);
            if (val != null) validNumbers.add(val);
          }
        }

        if (validNumbers.isNotEmpty) {
          // Urutkan angka yang ditemukan dari terkecil ke terbesar
          validNumbers.sort();

          // Nilai paling besar di dalam struk belanja biasanya adalah Grand Total
          String detectedTotal = validNumbers.last.toString();

          setState(() {
            _nominalControllers[rabId]?.text = detectedTotal;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '✨ Berhasil! Terdeteksi Nominal: Rp ${FormatHelper.rupiahFull(detectedTotal).replaceAll("Rp ", "")}',
              ),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Nominal uang tidak ditemukan. Silakan ketik manual.',
              ),
              backgroundColor: Colors.orange,
            ),
          );
        }

        textRecognizer.close();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membaca gambar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }
  // 👆 ============================================ 👆

  Future<void> _pickAndUploadFile(Map<String, dynamic> item) async {
    int rabId = item['rab_id'];
    int katId = item['kategori_id'];
    String nominalStr =
        _nominalControllers[rabId]?.text.replaceAll('.', '') ?? '0';
    String keterangan = _keteranganControllers[rabId]?.text ?? '';

    if (nominalStr.isEmpty || nominalStr == '0') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi nominal realisasi terlebih dahulu!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    FilePickerResult? result = await FilePicker.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['png', 'jpg', 'jpeg', 'pdf'],
    );

    if (result != null) {
      setState(() => _isLoading = true);
      List<File> files = result.paths.map((path) => File(path!)).toList();

      final uploadResult = await _lpjService.prosesUploadItem(
        lpjId: widget.lpjId,
        rabId: rabId,
        kategoriId: katId,
        nominal: nominalStr,
        keterangan: keterangan,
        files: files,
      );

      if (mounted) {
        if (uploadResult['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Bukti berhasil diunggah & disimpan'),
              backgroundColor: Colors.green,
            ),
          );
          _loadDetail();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(uploadResult['message']),
              backgroundColor: Colors.red,
            ),
          );
          setState(() => _isLoading = false);
        }
      }
    }
  }

  Future<void> _submitFinal() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finalisasi LPJ'),
        content: const Text(
          'Pastikan semua realisasi telah diisi dan bukti transaksi sudah diunggah. Yakin ingin mengajukan LPJ ini ke Bendahara?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
            ),
            child: const Text('Ya, Ajukan'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isSubmitting = true);

    final result = await _lpjService.submitLpj(widget.lpjId);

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
        Navigator.pop(context, true);
      } else {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Upload Detail LPJ',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _rabItems.length,
                    itemBuilder: (context, index) =>
                        _buildRabItemCard(_rabItems[index]),
                  ),
                ),
                _buildBottomBar(),
              ],
            ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _lpjInfo?['nama_kegiatan'] ?? '-',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pencairan:',
                style: TextStyle(color: Colors.grey),
              ),
              Text(
                FormatHelper.rupiahFull(
                  _lpjInfo?['nominal_dicairkan_akumulasi'],
                ),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRabItemCard(Map<String, dynamic> item) {
    int rabId = item['rab_id'];
    List<dynamic> files = item['uploaded_files'] ?? [];

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item['deskripsi'] ?? '-',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            Text(
              item['nama_kategori'] ?? '-',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Alokasi RAB:'),
                Text(
                  FormatHelper.rupiahFull(item['nominal_rab']),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _nominalControllers[rabId],
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Nominal Realisasi (Rp)',
                prefixIcon: const Icon(Icons.payments, size: 20),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.document_scanner, color: Colors.teal),
                  tooltip: 'Scan Struk (OCR)',
                  onPressed: () => _scanStrukWithOCR(rabId),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),

            const SizedBox(height: 12),
            TextField(
              controller: _keteranganControllers[rabId],
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Keterangan (Opsional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
            const SizedBox(height: 16),

            if (files.isNotEmpty) ...[
              const Text(
                'Bukti Terunggah:',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              ...files.map(
                (file) => Container(
                  margin: const EdgeInsets.only(bottom: 4),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        size: 16,
                        color: Colors.teal,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          file['name'] ?? 'Dokumen',
                          style: const TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _pickAndUploadFile(item),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.teal,
                  side: const BorderSide(color: Colors.teal),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.upload_file, size: 18),
                label: Text(
                  files.isNotEmpty
                      ? 'Tambah Bukti Lainnya'
                      : 'Upload Bukti / Nota',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          onPressed: _isSubmitting ? null : _submitFinal,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          icon: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Icon(Icons.send),
          label: Text(
            _isSubmitting ? 'Memproses...' : 'Final Submit LPJ',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
