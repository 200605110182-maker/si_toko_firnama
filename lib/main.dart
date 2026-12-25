import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens.dart';

void main() {
  runApp(const TokoFirmanaApp());
}

class TokoFirmanaApp extends StatelessWidget {
  const TokoFirmanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SI Toko Firmana',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E293B)),
        fontFamily: GoogleFonts.poppins().fontFamily,
        useMaterial3: true,
      ),
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(builder: (_) => const SplashScreen());
          case '/login':
            return MaterialPageRoute(builder: (_) => const LoginScreen());
          case '/register':
            return MaterialPageRoute(builder: (_) => const RegisterScreen());
          case '/dashboard':
            final user = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => DashboardScreen(user: user),
            );
          case '/barang':
            final user = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => BarangScreen(user: user),
            );
          case '/detail-barang':
            final barang = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => DetailBarangScreen(barang: barang),
            );
          case '/transaksi':
            final user = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => TransaksiScreen(user: user),
            );
          case '/laporan':
            return MaterialPageRoute(builder: (_) => const LaporanScreen());
          case '/notifikasi':
            final notifs = settings.arguments as List;
            return MaterialPageRoute(
              builder: (_) => NotifikasiScreen(notifs: notifs),
            );
          case '/profil':
            final user = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => ProfilScreen(user: user),
            );
          default:
            return MaterialPageRoute(builder: (_) => const LoginScreen());
        }
      },
    );
  }
}
