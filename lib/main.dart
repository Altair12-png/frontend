import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart'; // ✅ WAJIB DIIMPORT
import 'splash.dart';
import 'welcome_page.dart';
import 'login.dart';
import 'dashboard.dart';
import 'role_selection.dart';

// ✅ MENGUBAH FUNGSI main MENJADI ASYNC DAN MEMUAT .env
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env"); // Muat variabel environment
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fasikat - Aplikasi Warga',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.white,
      ),

      initialRoute: '/splash',

      routes: {
        '/splash': (context) => const SplashScreen(),
        '/welcome': (context) => const WelcomePage(),
        '/role_selection': (context) => const RoleSelectionPage(),
        '/login': (context) => const LoginPage(role: 'guest'),
        '/dashboard': (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return DashboardPage(
            role: args["role"],
            nama: args["nama"],
          );
        },
      },
    );
  }
}