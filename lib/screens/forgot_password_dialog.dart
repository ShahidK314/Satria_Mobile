import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ForgotPasswordDialog extends StatefulWidget {
  final String baseUrl; // Contoh: 'http://10.0.2.2:8000/api' untuk emulator

  const ForgotPasswordDialog({Key? key, required this.baseUrl})
    : super(key: key);

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  bool _isCheckingStatus =
      false; // Mode: false = Minta Tiket, true = Cek Status
  bool _isLoading = false;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _ticketController = TextEditingController();

  Future<void> _submitRequest() async {
    if (_emailController.text.isEmpty) {
      _showSnackBar('Email tidak boleh kosong!');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse('${widget.baseUrl}/forgot-password/request'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': _emailController.text}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        _showSuccessDialog(
          'Tiket Berhasil Dibuat!',
          'Harap simpan Kode Lacak ini:\n\n${data['kode_lacak']}\n\nGunakan kode ini untuk mengecek status password baru Anda nanti.',
        );
      } else {
        _showSnackBar(data['message'] ?? 'Gagal memproses permintaan.');
      }
    } catch (e) {
      _showSnackBar('Terjadi kesalahan jaringan.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _checkStatus() async {
    if (_emailController.text.isEmpty || _ticketController.text.isEmpty) {
      _showSnackBar('Email dan Kode Lacak wajib diisi!');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse('${widget.baseUrl}/forgot-password/check'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': _emailController.text,
          'kode_lacak': _ticketController.text,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (data['status'] == 'pending') {
          _showSnackBar(data['message'], color: Colors.orange);
        } else if (data['status'] == 'rejected') {
          _showSnackBar(data['message'], color: Colors.red);
        } else {
          // Sukses / Selesai
          _showSuccessDialog(
            'Password Baru Anda!',
            'Admin telah memproses permintaan Anda.\n\nPassword sementara Anda:\n${data['password_sementara']}\n\nHarap login dan segera ganti password ini di menu Profil.',
          );
        }
      } else {
        _showSnackBar(data['message'] ?? 'Data tidak ditemukan.');
      }
    } catch (e) {
      _showSnackBar('Terjadi kesalahan jaringan.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, {Color color = Colors.red}) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  void _showSuccessDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: SelectableText(
          content,
        ), // Selectable agar user bisa copy kodenya
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx); // Tutup dialog sukses
              Navigator.pop(context); // Tutup dialog utama
            },
            child: const Text('TUTUP'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        _isCheckingStatus ? 'Cek Status Reset' : 'Minta Reset Password',
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _isCheckingStatus
                ? 'Masukkan Email dan Kode Lacak (Tiket) yang telah diberikan sebelumnya.'
                : 'Masukkan Email Anda. Sistem akan membuatkan Tiket Lacak untuk diproses oleh Admin.',
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Email Akun',
              prefixIcon: Icon(Icons.email),
              border: OutlineInputBorder(),
            ),
          ),
          if (_isCheckingStatus) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _ticketController,
              decoration: const InputDecoration(
                labelText: 'Kode Lacak (Contoh: RST-1234)',
                prefixIcon: Icon(Icons.confirmation_number),
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ],
      ),
      actions: [
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: CircularProgressIndicator(),
          )
        else ...[
          TextButton(
            onPressed: () {
              setState(() {
                _isCheckingStatus = !_isCheckingStatus;
              });
            },
            child: Text(
              _isCheckingStatus ? 'Belum punya tiket?' : 'Sudah punya tiket?',
              style: const TextStyle(color: Colors.blueGrey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
            onPressed: _isCheckingStatus ? _checkStatus : _submitRequest,
            child: Text(
              _isCheckingStatus ? 'CEK STATUS' : 'MINTA TIKET',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ],
    );
  }
}
