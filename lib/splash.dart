import 'dart:async';
import 'package:flutter/material.dart';
import 'welcome_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const WelcomePage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Warna dasar hijau
          Container(
            color: const Color(0xFF4CAF50), // hijau utama (latar belakang)
          ),

          // Lapisan gelombang pertama (lebih besar)
          ClipPath(
            clipper: TopWaveClipper(),
            child: Container(
              color: const Color(0xFF388E3C), // hijau tua
            ),
          ),

          // Lapisan gelombang kedua (lebih kecil di tengah)
          ClipPath(
            clipper: MiddleWaveClipper(),
            child: Container(
              color: const Color(0xFF2E7D32), // lebih tua lagi, di tengah
            ),
          ),

          // Logo & teks
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/frame1.png',
                  width: 160,
                  height: 160,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ClipPath 1: bentuk besar seperti di bawah gambar
class TopWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.moveTo(0, size.height * 0.3);
    path.quadraticBezierTo(
      size.width / 2, size.height * 0.15, size.width, size.height * 0.3);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

// ClipPath 2: bentuk kecil di tengah
class MiddleWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.moveTo(0, size.height * 0.5);
    path.quadraticBezierTo(
      size.width / 2, size.height * 0.35, size.width, size.height * 0.5);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
