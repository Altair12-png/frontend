import 'package:flutter/material.dart';
import 'role_selection.dart';


class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Ilustrasi
            Image.asset(
              'assets/vector.png',
              height: 200,
            ),
            const SizedBox(height: 30),

            // Judul
            RichText(
              textAlign: TextAlign.center,
              text: const TextSpan(
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
                children: [
                  TextSpan(
                      text: 'Fasikat',
                      style: TextStyle(color: Color(0xFF2E7D32))),
                  TextSpan(text: ' – Peminjaman '),
                  TextSpan(
                      text: 'Fasilitas',
                      style: TextStyle(color: Color(0xFF2E7D32))),
                  TextSpan(text: ' untuk '),
                  TextSpan(
                      text: 'Warga Masyarakat!',
                      style: TextStyle(color: Color(0xFF2E7D32))),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Deskripsi
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                'Selamat Datang di Aplikasi Fasikat, seluruh kebutuhan barang yang anda inginkan bisa dipinjamkan, dan pencatatan otomatis yang bikin lebih mudah.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.black87),
              ),
            ),
            const SizedBox(height: 35),

            // Tombol lanjut ke pemilihan role
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF43A047),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 3,
                ),
                onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RoleSelectionPage()),
                );
              },

                child: const Text(
                  'Lanjut',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
