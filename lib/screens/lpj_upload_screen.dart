import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    for (var ctrl in _nominalControllers.values) ctrl.dispose();
    for (var ctrl in _keteranganControllers.values) ctrl.dispose();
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

  // ALGORITMA AI OCR 100% DIPERTAHANKAN
  Future<void> _scanStrukWithOCR(int rabId) async {
    HapticFeedback.lightImpact();
    final ImagePicker picker = ImagePicker();
    final XFile? image = await showDialog<XFile?>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Pilih Foto Nota',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: Colors.blueAccent,
                ),
              ),
              title: const Text(
                'Kamera Langsung',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              onTap: () async => Navigator.pop(
                ctx,
                await picker.pickImage(source: ImageSource.camera),
              ),
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.purple.shade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.photo_library_rounded,
                  color: Colors.purpleAccent,
                ),
              ),
              title: const Text(
                'Pilih dari Galeri',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              onTap: () async => Navigator.pop(
                ctx,
                await picker.pickImage(source: ImageSource.gallery),
              ),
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

        List<int> validNumbers = [];
        RegExp rpRegExp = RegExp(
          r'rp\s*\.?\s*(\d{1,3}(?:[.,]\d{3})*(?:[.,]\d{1,2})?|\d+)',
          caseSensitive: false,
        );
        for (final match in rpRegExp.allMatches(fullText)) {
          String cleanNumStr = match.group(1)!;
          cleanNumStr = cleanNumStr.replaceAll(RegExp(r'[.,]\d{1,2}$'), '');
          cleanNumStr = cleanNumStr.replaceAll(RegExp(r'[.,]'), '');
          int? val = int.tryParse(cleanNumStr);
          if (val != null && val >= 1000) validNumbers.add(val);
        }

        if (validNumbers.isEmpty) {
          RegExp formattedMoneyRegExp = RegExp(r'\b\d{1,3}(?:[.,]\d{3})+\b');
          for (final match in formattedMoneyRegExp.allMatches(fullText)) {
            String cleanNumStr = match.group(0)!;
            cleanNumStr = cleanNumStr.replaceAll(RegExp(r'[.,]'), '');
            int? val = int.tryParse(cleanNumStr);
            if (val != null && val >= 1000) validNumbers.add(val);
          }
        }

        if (validNumbers.isEmpty) {
          RegExp fallbackRegExp = RegExp(r'\b[1-9]\d{3,7}\b');
          for (final match in fallbackRegExp.allMatches(fullText)) {
            int? val = int.tryParse(match.group(0)!);
            if (val != null) validNumbers.add(val);
          }
        }

        if (validNumbers.isNotEmpty) {
          validNumbers.sort();
          String detectedTotal = validNumbers.last.toString();
          HapticFeedback.heavyImpact();
          setState(() => _nominalControllers[rabId]?.text = detectedTotal);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '✨ Berhasil Terdeteksi: Rp ${FormatHelper.rupiahFull(detectedTotal).replaceAll("Rp ", "")}',
              ),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Nominal gagal dibaca otomatis. Silakan ketik manual.',
              ),
              backgroundColor: Colors.orange,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        textRecognizer.close();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error baca gambar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _pickAndUploadFile(Map<String, dynamic> item) async {
    HapticFeedback.mediumImpact();
    int rabId = item['rab_id'];
    int katId = item['kategori_id'];
    String nominalStr =
        _nominalControllers[rabId]?.text.replaceAll('.', '') ?? '0';
    String keterangan = _keteranganControllers[rabId]?.text ?? '';

    if (nominalStr.isEmpty || nominalStr == '0') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi nominal realisasi dulu sebelum unggah bukti!'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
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
              behavior: SnackBarBehavior.floating,
            ),
          );
          _loadDetail();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(uploadResult['message']),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
          setState(() => _isLoading = false);
        }
      }
    }
  }

  Future<void> _submitFinal() async {
    HapticFeedback.lightImpact();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.send_rounded, color: Colors.teal),
            SizedBox(width: 8),
            Text('Kirim LPJ', style: TextStyle(fontWeight: FontWeight.w900)),
          ],
        ),
        content: const Text(
          'Pastikan semua form realisasi telah diisi dan kuitansi terunggah dengan benar. Yakin ingin mengajukan dokumen LPJ ini ke Bendahara?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Ya, Ajukan Final',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    setState(() => _isSubmitting = true);
    final result = await _lpjService.submitLpj(widget.lpjId);

    if (mounted) {
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: result['status'] == 'success'
              ? Colors.green
              : Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      if (result['status'] == 'success')
        Navigator.pop(context, true);
      else
        setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Lengkapi LPJ',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
        ),
        backgroundColor: const Color(0xFF0F766E), // Teal 700
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF0F766E)),
            )
          : Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    itemCount: _rabItems.length,
                    itemBuilder: (context, index) =>
                        _buildRabItemCard(_rabItems[index], index + 1),
                  ),
                ),
                _buildBottomBar(),
              ],
            ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_long_rounded, color: Colors.teal.shade700),
              const SizedBox(width: 8),
              const Text(
                'REKAPITULASI KEGIATAN',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: Colors.grey,
                  fontSize: 11,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _lpjInfo?['nama_kegiatan'] ?? '-',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0F172A),
              height: 1.3,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.teal.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.teal.shade200),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Dana Cair:',
                  style: TextStyle(
                    color: Colors.teal.shade800,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Text(
                  FormatHelper.rupiahFull(
                    _lpjInfo?['nominal_dicairkan_akumulasi'],
                  ),
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Colors.teal.shade900,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRabItemCard(Map<String, dynamic> item, int index) {
    int rabId = item['rab_id'];
    List<dynamic> files = item['uploaded_files'] ?? [];
    bool isCompleted =
        files.isNotEmpty && _nominalControllers[rabId]!.text.isNotEmpty;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isCompleted ? Colors.green.shade300 : Colors.grey.shade300,
          width: isCompleted ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? Colors.green.shade600
                        : const Color(0xFF0F766E),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$index',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['deskripsi'] ?? '-',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: Color(0xFF0F172A),
                          height: 1.3,
                        ),
                      ),
                      Text(
                        item['nama_kategori'] ?? '-',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(height: 1, color: Color(0xFFF1F5F9)),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Estimasi Anggaran (RAB)',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  FormatHelper.rupiahFull(item['nominal_rab']),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF312E81),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // INPUT NOMINAL DENGAN TOMBOL OCR
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nominalControllers[rabId],
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Realisasi Uang (Rp)',
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      prefixText: 'Rp ',
                      prefixStyle: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Colors.black87,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: Colors.teal,
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => _scanStrukWithOCR(rabId),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 55,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.orange.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.document_scanner_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'AI SCAN',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _keteranganControllers[rabId],
              maxLines: 2,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                labelText: 'Keterangan Pengeluaran (Opsional)',
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.teal, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (files.isNotEmpty) ...[
              const Text(
                'Kuitansi Terlampir:',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              ...files.map(
                (file) => Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        size: 16,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          file['name'] ?? 'Dokumen',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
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
                  foregroundColor: const Color(0xFF0F766E),
                  side: const BorderSide(color: Color(0xFF0F766E), width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: Icon(
                  files.isNotEmpty
                      ? Icons.add_photo_alternate_rounded
                      : Icons.cloud_upload_rounded,
                  size: 18,
                ),
                label: Text(
                  files.isNotEmpty
                      ? 'Tambah Bukti Lainnya'
                      : 'Unggah Bukti Nota / Kuitansi',
                  style: const TextStyle(fontWeight: FontWeight.w800),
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
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          onPressed: _isSubmitting ? null : _submitFinal,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0F766E),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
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
              : const Icon(Icons.send_rounded),
          label: Text(
            _isSubmitting ? 'Memproses...' : 'Kirim LPJ Final',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}
