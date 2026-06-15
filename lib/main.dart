import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  // Wajib dipanggil jika kita ingin menjalankan kode 'await' sebelum runApp
  WidgetsFlutterBinding.ensureInitialized();

  // Menyalakan brankas dan memuat file .env ke memori
  await dotenv.load(fileName: ".env");

  runApp(const SatriaApp());
}

class SatriaApp extends StatelessWidget {
  const SatriaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SATRIA Mobile',
      debugShowCheckedModeBanner: false,

      // 👇 SUNTIKAN TEMA GLOBAL PREMIUM (MATERIAL 3) 👇
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        scaffoldBackgroundColor:
            Colors.grey[50], // Latar belakang aplikasi lebih bersih (Off-white)
        // 1. SKEMA WARNA UTAMA (Warna PNJ / SATRIA)
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          primary: Colors.indigo,
          secondary: Colors.blueAccent,
          surface: Colors.white,
        ),

        // 2. STANDARDISASI APP BAR
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
          elevation: 0, // Dibuat flat agar modern
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontFamily: 'Inter',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),

        // 3. STANDARDISASI KARTU (CARD)
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 1, // Bayangan halus
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12), // Melengkung rapi
            side: BorderSide(
              color: Colors.grey.shade200,
              width: 1,
            ), // Garis pinggir tipis yang elegan
          ),
        ),

        // 4. STANDARDISASI TOMBOL UTAMA (ELEVATED BUTTON)
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            elevation: 0, // Tanpa bayangan untuk gaya flat design
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                10,
              ), // Sudut tombol melengkung
            ),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              fontFamily: 'Inter',
            ),
          ),
        ),

        // 5. STANDARDISASI TOMBOL KEDUA (OUTLINED BUTTON)
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.indigo,
            side: const BorderSide(color: Colors.indigo, width: 1.5),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              fontFamily: 'Inter',
            ),
          ),
        ),

        // 6. STANDARDISASI KOLOM INPUT (TEXT FIELD)
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 16,
          ),
          labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: 14),
          prefixIconColor: Colors.grey.shade600,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: Colors.indigo,
              width: 2,
            ), // Berubah biru saat diklik
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.red, width: 1),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
