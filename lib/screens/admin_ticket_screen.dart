import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AdminTicketScreen extends StatefulWidget {
  const AdminTicketScreen({super.key});

  @override
  State<AdminTicketScreen> createState() => _AdminTicketScreenState();
}

class _AdminTicketScreenState extends State<AdminTicketScreen> {
  List<dynamic> _tickets = [];
  bool _isLoading = true;
  final String _baseUrl = 'http://10.0.2.2:8000/api';

  @override
  void initState() {
    super.initState();
    _fetchTickets();
  }

  Future<void> _fetchTickets() async {
    setState(() => _isLoading = true);
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.get(
        Uri.parse('$_baseUrl/admin/reset-requests'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        setState(() {
          _tickets = data['data'];
        });
      } else {
        _showSnackBar(data['message'] ?? 'Gagal mengambil data tiket.');
      }
    } catch (e) {
      _showSnackBar('Kesalahan jaringan: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _processTicket(int id, String aksi) async {
    // aksi: 'setuju' atau 'tolak'
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => const Center(child: CircularProgressIndicator()),
      );

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.post(
        Uri.parse('$_baseUrl/admin/reset-requests/process'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'id': id, 'aksi': aksi}),
      );

      Navigator.pop(context); // Tutup loading

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        _showSnackBar(data['message'], isSuccess: true);
        _fetchTickets(); // Refresh data
      } else {
        _showSnackBar(data['message'] ?? 'Gagal memproses tiket.');
      }
    } catch (e) {
      Navigator.pop(context); // Tutup loading
      _showSnackBar('Kesalahan jaringan: $e');
    }
  }

  void _showSnackBar(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isSuccess ? Colors.green : Colors.red,
      ),
    );
  }

  void _confirmAction(int id, String email, String aksi) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(aksi == 'setuju' ? 'Setujui Tiket?' : 'Tolak Tiket?'),
        content: Text(
          aksi == 'setuju'
              ? 'Anda akan membuat password sementara untuk akun $email. Lanjutkan?'
              : 'Anda yakin ingin menolak permintaan dari $email?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: aksi == 'setuju' ? Colors.green : Colors.red,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _processTicket(id, aksi);
            },
            child: Text(
              'Ya, $aksi',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Tiket Reset'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tickets.isEmpty
          ? const Center(
              child: Text(
                'Belum ada permintaan reset password.',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _tickets.length,
              itemBuilder: (context, index) {
                final ticket = _tickets[index];
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              ticket['kode_lacak'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.blueAccent,
                              ),
                            ),
                            Text(
                              ticket['created_at'].toString().substring(0, 10),
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const Divider(),
                        Text('Nama: ${ticket['nama']}'),
                        Text('Email: ${ticket['email']}'),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                              icon: const Icon(Icons.close, size: 18),
                              label: const Text('Tolak'),
                              onPressed: () => _confirmAction(
                                ticket['id'],
                                ticket['email'],
                                'tolak',
                              ),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.check, size: 18),
                              label: const Text('Setujui'),
                              onPressed: () => _confirmAction(
                                ticket['id'],
                                ticket['email'],
                                'setuju',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
