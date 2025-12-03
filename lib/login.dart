import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart'; // Import untuk .env (jika digunakan)
import 'package:shared_preferences/shared_preferences.dart'; // SharedPreferences
import 'dashboard.dart'; // Ganti dengan path ke DashboardPage Anda

// =========================================================================
// 1. WIDGET NOTIFIKASI CUSTOM (DYNAMIC ISLAND / PILL)
// =========================================================================

class DynamicIslandNotification extends StatefulWidget {
  final String message;
  final Color backgroundColor;
  final IconData icon;

  const DynamicIslandNotification({
    super.key,
    required this.message,
    required this.backgroundColor,
    required this.icon,
  });

  @override
  State<DynamicIslandNotification> createState() => _DynamicIslandNotificationState();

  // Fungsi statis untuk menampilkan overlay notifikasi
  static OverlayEntry? _currentOverlay;

  static void show(BuildContext context, String message, {
    Color backgroundColor = Colors.green,
    IconData icon = Icons.check_circle_outline,
    Duration duration = const Duration(seconds: 3),
  }) {
    // Hapus overlay yang sedang aktif (jika ada) sebelum menampilkan yang baru
    _currentOverlay?.remove();
    _currentOverlay = null;

    final overlay = OverlayEntry(
      builder: (context) => Positioned(
        top: 0,
        width: MediaQuery.of(context).size.width,
        child: Material(
          color: Colors.transparent,
          child: SafeArea(
            child: DynamicIslandNotification(
              message: message,
              backgroundColor: backgroundColor,
              icon: icon,
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(overlay);
    _currentOverlay = overlay;

    // Hapus overlay setelah durasi tertentu
    Future.delayed(duration, () {
      if (overlay == _currentOverlay) {
        // Gunakan Future.delayed lagi untuk memberi waktu animasi keluar (opsional)
        // Untuk contoh ini, kita langsung menghapus setelah delay.
        _currentOverlay?.remove();
        _currentOverlay = null;
      }
    });
  }
}

class _DynamicIslandNotificationState extends State<DynamicIslandNotification>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0.0, -1.0), // Mulai dari atas (di luar layar)
      end: Offset.zero, // Berakhir di posisi nol (top screen)
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    // Mulai animasi masuk
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _offsetAnimation,
      child: Container(
        alignment: Alignment.topCenter,
        margin: const EdgeInsets.only(top: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          // Styling menyerupai 'pill' atau Dynamic Island
          decoration: BoxDecoration(
            color: widget.backgroundColor,
            borderRadius: BorderRadius.circular(30), 
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  widget.message,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =========================================================================
// 2. WIDGET LOGIN PAGE UTAMA
// =========================================================================

class LoginPage extends StatefulWidget {
  final String role; // role dari RoleSelectionPage

  const LoginPage({super.key, required this.role});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final String _baseUrl = "https://administrative-morris-equal-joseph.trycloudflare.com/"; 

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login(BuildContext context) async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    final selectedRole = widget.role.toLowerCase();

    if (username.isEmpty || password.isEmpty) {
      // ✅ Menggunakan Notifikasi Kustom (Error)
      DynamicIslandNotification.show(
        context,
        'Username dan password wajib diisi.',
        backgroundColor: Colors.red.shade700,
        icon: Icons.error_outline,
      );
      return;
    }

    try {
      String url = _baseUrl;
      if (url.endsWith('/')) {
        url = url.substring(0, url.length - 1);
      }

      final response = await http.post(
        Uri.parse('$url/api/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
          'role': selectedRole,
        }),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final userData = responseData['user'] as Map<String, dynamic>?;

        if (userData == null) {
          // ✅ Menggunakan Notifikasi Kustom (Error Server)
          DynamicIslandNotification.show(
            context,
            "Server mengembalikan data user yang kosong.",
            backgroundColor: Colors.red.shade700,
            icon: Icons.error_outline,
          );
          return;
        }

        final int userId = userData['id'] ?? 0;
        final String userName = userData['nama'] ?? 'Pengguna';
        final String userRole = userData['role'] ?? selectedRole;

        // ✅ Simpan ke SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('userId', userId);
        await prefs.setString('userName', userName);
        await prefs.setString('userRole', userRole);

        // ✅ Menggunakan Notifikasi Kustom (Sukses)
        DynamicIslandNotification.show(
          context,
          'Login berhasil! Selamat datang, $userName',
          backgroundColor: Colors.green,
          icon: Icons.check_circle_outline,
        );

        // Pindah ke Dashboard
        // Delay singkat untuk memberikan waktu notifikasi muncul
        Future.delayed(const Duration(milliseconds: 500), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => DashboardPage(
                role: userRole,
                nama: userName,
              ),
            ),
          );
        });
        
      } else {
        String message =
            responseData['message'] ?? 'Terjadi kesalahan. Status: ${response.statusCode}';
        
        Color bgColor = (response.statusCode == 401) ? Colors.red.shade600 : Colors.orange.shade700;
        IconData icon = (response.statusCode == 401) ? Icons.lock_outline : Icons.warning_amber_rounded;

        // ✅ Menggunakan Notifikasi Kustom (Gagal/Peringatan)
        DynamicIslandNotification.show(
          context,
          message,
          backgroundColor: bgColor,
          icon: icon,
        );
      }
    } catch (e) {
      // ✅ Menggunakan Notifikasi Kustom (Koneksi Error)
      DynamicIslandNotification.show(
        context,
        'Gagal terhubung ke server. Cek koneksi Anda. Detail: $e',
        backgroundColor: Colors.red.shade700,
        icon: Icons.signal_wifi_off_rounded,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: true,
        title: const Text(
          "Masuk Akun",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Masuk sebagai ${widget.role.toUpperCase()}. Masukkan username dan password.",
              style: const TextStyle(
                fontSize: 18,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              "Username",
              style: TextStyle(fontSize: 15, color: Colors.black87, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _usernameController,
              decoration: InputDecoration(
                hintText: "Masukkan username",
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Password",
              style: TextStyle(fontSize: 15, color: Colors.black87, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                hintText: "Masukkan password",
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () => _login(context),
                child: const Text(
                  "Login",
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