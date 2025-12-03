import 'package:flutter/material.dart';

// Widget Notifikasi Kustom (Pill/Toast)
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

  // Variabel untuk melacak overlay yang sedang aktif (tetap private)
  static OverlayEntry? _currentOverlay; 

  static void show(BuildContext context, String message, {
    Color backgroundColor = Colors.green,
    IconData icon = Icons.check_circle_outline,
    Duration duration = const Duration(seconds: 3),
  }) {
    // Hapus overlay yang sedang aktif (jika ada)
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
        _currentOverlay?.remove();
        _currentOverlay = null;
      }
    });
  }
  
  // 🔥 FUNGSI BARU UNTUK MENUTUP SECARA MANUAL 🔥
  static void dismiss() {
    if (_currentOverlay != null) {
      // Menjalankan animasi reverse (jika ada) di stateful widget 
      // adalah kompleks. Untuk kesederhanaan, kita langsung hapus overlay.
      _currentOverlay?.remove();
      _currentOverlay = null;
    }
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
      begin: const Offset(0.0, -1.0), // Mulai dari atas
      end: Offset.zero, // Berakhir di posisi 0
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
          decoration: BoxDecoration(
            color: widget.backgroundColor,
            borderRadius: BorderRadius.circular(30), // Bentuk Pill
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 10,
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
                   style: const TextStyle(
                       color: Colors.white, 
                        fontWeight: FontWeight.w200, 
                        fontSize: 14,
                        fontFamily: 'Roboto', // <--- TAMBAHKAN FONT FAMILY DI SINI
                        ),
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