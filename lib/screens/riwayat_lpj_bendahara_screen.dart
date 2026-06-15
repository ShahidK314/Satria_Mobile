import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/format_helper.dart';
import 'usulan_detail_screen.dart';

class RiwayatLpjBendaharaScreen extends StatefulWidget {
  const RiwayatLpjBendaharaScreen({super.key});

  @override
  State<RiwayatLpjBendaharaScreen> createState() =>
      _RiwayatLpjBendaharaScreenState();
}

class _RiwayatLpjBendaharaScreenState extends State<RiwayatLpjBendaharaScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

  List<dynamic> _listRiwayat = [];
  bool _isLoading = true;
  bool _isFetchingMore = false; // Penanda saat loading halaman berikutnya
  String _errorMessage = '';

  // Variabel Paginasi
  int _currentPage = 1;
  int _totalPages = 1;

  @override
  void initState() {
    super.initState();
    _loadData(page: 1);
    // Menambahkan listener untuk mendeteksi saat user scroll sampai bawah
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Jika scroll sudah mencapai paling bawah (selisih 50 pixel)
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 50) {
      // Pastikan sedang tidak loading dan masih ada halaman berikutnya
      if (!_isLoading && !_isFetchingMore && _currentPage < _totalPages) {
        _loadData(page: _currentPage + 1);
      }
    }
  }

  Future<void> _loadData({required int page, bool isRefresh = false}) async {
    if (page == 1) {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });
    } else {
      setState(() => _isFetchingMore = true);
    }

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      // Meminta data dengan mengirimkan parameter halaman (page)
      final url = Uri.parse(
        'http://10.0.2.2:8000/api/lpj/riwayat?search=${_searchCtrl.text}&page=$page',
      );

      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);

        dynamic rawData = body['data'];
        List<dynamic> parsedList = [];

        if (rawData is Map<String, dynamic>) {
          parsedList = rawData['riwayat'] ?? [];

          // Mengambil info paginasi dari Laravel
          final pagination = rawData['pagination'] ?? {};
          if (pagination.isNotEmpty) {
            _currentPage =
                int.tryParse(pagination['current']?.toString() ?? '1') ?? 1;
            _totalPages =
                int.tryParse(pagination['total_pages']?.toString() ?? '1') ?? 1;
          }
        } else if (rawData is List) {
          parsedList = rawData;
        }

        setState(() {
          if (page == 1 || isRefresh) {
            _listRiwayat = parsedList;
          } else {
            // Gabungkan data baru ke daftar yang sudah ada
            _listRiwayat.addAll(parsedList);
          }
          _isLoading = false;
          _isFetchingMore = false;
        });
      } else {
        setState(() {
          _errorMessage =
              'Gagal mengambil data. Status: ${response.statusCode}';
          _isLoading = false;
          _isFetchingMore = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Koneksi error.\nDetail: $e';
        _isLoading = false;
        _isFetchingMore = false;
      });
    }
  }

  Future<void> _lihatPdfFinal(dynamic usulanId, String namaKegiatan) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final String baseUrl = 'http://10.0.2.2:8000/api';
      final String pdfUrl =
          '$baseUrl/pdf/berita_acara?id=$usulanId&token=$token';

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                PdfPreviewScreen(title: 'Berita Acara / Final', pdfUrl: pdfUrl),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal membuka preview PDF.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Riwayat LPJ Disetujui',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.indigo,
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
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Arsip Laporan Pertanggungjawaban yang telah selesai diverifikasi.',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Cari nama kegiatan...',
                    prefixIcon: const Icon(Icons.search, color: Colors.indigo),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              _loadData(page: 1, isRefresh: true);
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  onSubmitted: (_) => _loadData(page: 1, isRefresh: true),
                ),
              ],
            ),
          ),

          Expanded(
            child: _isLoading && _currentPage == 1
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.indigo),
                  )
                : _errorMessage.isNotEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        _errorMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  )
                : _listRiwayat.isEmpty
                ? _buildEmpty()
                : RefreshIndicator(
                    onRefresh: () => _loadData(page: 1, isRefresh: true),
                    child: ListView.builder(
                      controller:
                          _scrollController, // Pasang ScrollController di sini
                      padding: const EdgeInsets.all(16),
                      itemCount:
                          _listRiwayat.length + (_isFetchingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        // Jika ini adalah item paling bawah dan sedang mengambil data
                        if (index == _listRiwayat.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.0),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Colors.indigo,
                              ),
                            ),
                          );
                        }
                        return _buildCard(_listRiwayat[index]);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.indigo.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.history_outlined,
              size: 64,
              color: Colors.indigo.shade300,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Belum Ada Riwayat',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Data arsip LPJ yang disetujui akan muncul di sini.',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(dynamic item) {
    final String tglDisetujui =
        item['tgl_disetujui'] ?? item['updated_at'] ?? '-';
    final String namaKegiatan =
        item['nama_kegiatan'] ?? 'Nama Kegiatan Tidak Diketahui';
    final String username = item['username'] ?? 'pengusul';
    final String namaJurusan =
        item['nama_jurusan'] ?? 'TEKNIK INFORMATIKA (TIK)';
    final dynamic totalDana =
        item['nominal_pencairan'] ?? item['total_dana'] ?? 0;
    final dynamic targetId = item['usulan_id'] ?? item['id'];

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      tglDisetujui.split(' ')[0],
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 12,
                        color: Colors.green.shade700,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'DISETUJUI',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Text(
              namaKegiatan,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.person, size: 16, color: Colors.indigo.shade300),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        username,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        namaJurusan,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Dana',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      Text(
                        FormatHelper.rupiahFull(totalDana),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Colors.green,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () => _lihatPdfFinal(targetId, namaKegiatan),
                  icon: const Icon(Icons.picture_as_pdf, size: 16),
                  label: const Text('PDF FINAL'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigoAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
