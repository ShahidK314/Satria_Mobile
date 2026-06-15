import 'dart:convert';
import 'dart:ui'; // 👇 TAMBAHAN UNTUK EFEK BLUR (GLOW)
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'dashboard_screen.dart';
import 'forgot_password_dialog.dart';
import 'welcome_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  // Senjata baru untuk Biometrik & Keamanan
  final LocalAuthentication _auth = LocalAuthentication();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  bool _canCheckBiometrics = false;
  bool _hasSavedCredentials = false;

  @override
  void initState() {
    super.initState();
    _checkBiometricSetup();
  }

  // Cek apakah HP mendukung sidik jari dan apakah ada kredensial tersimpan
  Future<void> _checkBiometricSetup() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isDeviceSupported = await _auth.isDeviceSupported();
      final savedUsername = await _secureStorage.read(key: 'secure_username');
      final savedPassword = await _secureStorage.read(key: 'secure_password');

      setState(() {
        _canCheckBiometrics = canCheck && isDeviceSupported;
        _hasSavedCredentials = savedUsername != null && savedPassword != null;
      });
    } catch (e) {
      debugPrint("Error checking biometrics: $e");
    }
  }

  // Fungsi Login Biometrik
  Future<void> _loginWithBiometrics() async {
    try {
      final authenticated = await _auth.authenticate(
        localizedReason:
            'Gunakan sidik jari atau Face ID untuk masuk ke SATRIA',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      if (authenticated) {
        // Tarik data dari brankas rahasia
        final savedUsername = await _secureStorage.read(key: 'secure_username');
        final savedPassword = await _secureStorage.read(key: 'secure_password');

        if (savedUsername != null && savedPassword != null) {
          _usernameController.text = savedUsername;
          _passwordController.text = savedPassword;
          _login(); // Eksekusi login API
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Autentikasi biometrik dibatalkan/gagal.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Fungsi Login Google (Mock-up)
  void _showGoogleLoginMock() {
    final List<Map<String, String>> dummyGoogleAccounts = [
      {'nama': 'Administrator', 'email': 'admin@pnj.ac.id'},
      {'nama': 'Verifikator', 'email': 'verifikator_demo@pnj.ac.id'},
      {'nama': 'Wakil Direktur 2', 'email': 'wd2_demo@pnj.ac.id'},
      {'nama': 'PPK', 'email': 'ppk_demo@pnj.ac.id'},
      {'nama': 'Bendahara', 'email': 'bendahara_demo@pnj.ac.id'},
      {'nama': 'Direktur', 'email': 'direktur_demo@pnj.ac.id'},
      {'nama': 'Teknik Informatika (TIK)', 'email': 'pengusul_tik@pnj.ac.id'},
      {'nama': 'Teknik Sipil', 'email': 'pengusul_ts@pnj.ac.id'},
      {'nama': 'Teknik Mesin', 'email': 'pengusul_tm@pnj.ac.id'},
      {'nama': 'Teknik Elektro', 'email': 'pengusul_te@pnj.ac.id'},
      {'nama': 'Akuntansi', 'email': 'pengusul_ak@pnj.ac.id'},
      {'nama': 'Administrasi Niaga', 'email': 'pengusul_an@pnj.ac.id'},
      {
        'nama': 'Teknik Grafika Penerbitan (TGP)',
        'email': 'pengusul_tgp@pnj.ac.id',
      },
      {'nama': 'Pascasarjana', 'email': 'pengusul_pas@pnj.ac.id'},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (_, controller) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding: const EdgeInsets.only(
                top: 16.0,
                left: 16.0,
                right: 16.0,
              ),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Image.network(
                    'https://img.icons8.com/color/48/000000/google-logo.png',
                    height: 40,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.g_mobiledata,
                        color: Colors.blueAccent,
                        size: 40,
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Pilih akun untuk melanjutkan ke SATRIA',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  Expanded(
                    child: ListView.builder(
                      controller: controller,
                      itemCount: dummyGoogleAccounts.length,
                      itemBuilder: (context, index) {
                        final akun = dummyGoogleAccounts[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blueAccent,
                            child: Text(
                              akun['nama']![0],
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            akun['nama']!,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(akun['email']!),
                          onTap: () {
                            Navigator.pop(context);
                            _processGoogleLogin(akun['email']!);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _processGoogleLogin(String email) async {
    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/api/login/google'),
        headers: {'Accept': 'application/json'},
        body: {'email': email},
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        String token = data['token'];
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        await prefs.setString('role', data['user']['role']);
        await prefs.setString('nama', data['user']['nama']);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Login Google Berhasil!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const DashboardScreen()),
            (Route<dynamic> route) => false,
          );
        }
      } else {
        _showErrorSnackBar(data['message'] ?? 'Gagal login via Google');
      }
    } catch (e) {
      _showErrorSnackBar('Terjadi kesalahan jaringan.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _login() async {
    setState(() => _isLoading = true);

    try {
      final url = Uri.parse('http://10.0.2.2:8000/api/login');
      final response = await http.post(
        url,
        headers: {'Accept': 'application/json'},
        body: {
          'username': _usernameController.text,
          'password': _passwordController.text,
        },
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        String token = data['token'];

        // 1. Simpan Token biasa (untuk API)
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        await prefs.setString('role', data['user']['role']);
        await prefs.setString('nama', data['user']['nama']);

        // 2. Simpan Kredensial ke Secure Storage untuk Biometrik nanti
        await _secureStorage.write(
          key: 'secure_username',
          value: _usernameController.text,
        );
        await _secureStorage.write(
          key: 'secure_password',
          value: _passwordController.text,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Login Berhasil!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const DashboardScreen()),
            (Route<dynamic> route) => false,
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(data['message'] ?? 'Login Gagal'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tidak dapat terhubung ke server: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 👇 MENGGUNAKAN BACKGROUND GELAP ALA SPLASH SCREEN 👇
      backgroundColor: const Color(0xFF020617),
      extendBodyBehindAppBar: true, // Membiarkan konten menembus bawah AppBar

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.white,
          ), // Berubah jadi putih
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const WelcomeScreen()),
              (route) => false,
            );
          },
        ),
      ),

      body: Stack(
        children: [
          // --- EFEK GLOWING BACKGROUND ---
          Positioned(
            top: -100,
            left: -100,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 120, sigmaY: 120),
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.blue.withValues(alpha: 0.2),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 50,
            right: -50,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF10B981).withValues(alpha: 0.15),
                ),
              ),
            ),
          ),

          // --- KONTEN UTAMA ---
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 8.0,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Ikon mirip di Splash Screen
                    Container(
                      width: 90,
                      height: 90,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.blue.withValues(alpha: 0.3),
                          width: 2,
                        ),
                      ),
                      child: Image.asset('assets/logo_pnj.png'),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'SATRIA Mobile',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white, // Berubah jadi putih
                      ),
                    ),
                    const Text(
                      'Sistem Pengajuan & Keuangan',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white54,
                      ), // Berubah jadi putih pudar
                    ),
                    const SizedBox(height: 40),

                    // TEXTFIELD TEMA GELAP (GLASSMORPHISM)
                    TextField(
                      controller: _usernameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.05),
                        labelText: 'Username',
                        labelStyle: const TextStyle(color: Colors.white54),
                        prefixIcon: const Icon(
                          Icons.person,
                          color: Colors.white54,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.blueAccent,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.05),
                        labelText: 'Password',
                        labelStyle: const TextStyle(color: Colors.white54),
                        prefixIcon: const Icon(
                          Icons.lock,
                          color: Colors.white54,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.white54,
                          ),
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.blueAccent,
                          ),
                        ),
                      ),
                    ),

                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return const ForgotPasswordDialog(
                                baseUrl: 'http://10.0.2.2:8000/api',
                              );
                            },
                          );
                        },
                        child: const Text(
                          'Lupa Password?',
                          style: TextStyle(
                            color: Colors.blueAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    SizedBox(
                      height: 50,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: const LinearGradient(
                            colors: [Colors.blue, Colors.blueAccent],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withValues(alpha: 0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _isLoading ? null : _login,
                          child: _isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text(
                                  'LOGIN',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                    SizedBox(
                      height: 50,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _isLoading ? null : _showGoogleLoginMock,
                        icon: Image.network(
                          'https://img.icons8.com/color/48/000000/google-logo.png',
                          height: 24,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.g_mobiledata,
                              color: Colors.white,
                              size: 28,
                            );
                          },
                        ),
                        label: const Text(
                          'Login dengan Google',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white, // Berubah jadi putih
                          ),
                        ),
                      ),
                    ),

                    if (_canCheckBiometrics && _hasSavedCredentials) ...[
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.0),
                            child: Text(
                              'ATAU',
                              style: TextStyle(
                                color: Colors.white54,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Center(
                        child: InkWell(
                          onTap: _isLoading ? null : _loginWithBiometrics,
                          borderRadius: BorderRadius.circular(50),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.05),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.1),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.fingerprint,
                              size: 40,
                              color: Colors.blueAccent, // Warna biru cerah
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Login dengan Sidik Jari',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
