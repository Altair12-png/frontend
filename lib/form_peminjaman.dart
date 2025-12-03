import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'peminjaman.dart';
import 'fasilitas_model.dart';
import 'services/peminjaman_service.dart';

class PeminjamanPage extends StatefulWidget {
  final String role;
  final String nama;
  final Fasilitas fasilitas;

  const PeminjamanPage({
    super.key,
    required this.role,
    required this.nama,
    required this.fasilitas,
  });

  @override
  State<PeminjamanPage> createState() => _PeminjamanPageState();
}

class _PeminjamanPageState extends State<PeminjamanPage> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _alasanController = TextEditingController();
  final TextEditingController _jumlahController = TextEditingController();

  DateTime? _tanggalPinjam;
  DateTime? _tanggalKembali;

  // Instance Service API
  final PeminjamanService _peminjamanService = PeminjamanService();

  // Controller untuk Animasi Notifikasi Dynamic Island
  late AnimationController _animationController;
  late Animation<double> _animation;
  OverlayEntry? _overlayEntry;

  @override
  void initState() {
    super.initState();
    // Inisialisasi Animation Controller
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300), // Durasi animasi masuk/keluar
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _alasanController.dispose();
    _jumlahController.dispose();
    _animationController.dispose(); // Jangan lupa dispose controller
    _overlayEntry?.remove(); // Pastikan overlay dihapus jika widget dibuang
    super.dispose();
  }

  // --- FUNGSI PEMILIH TANGGAL (Tetap Sama) ---
  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime now = DateTime.now();

    DateTime initialDate = now;
    if (!isStart && _tanggalPinjam != null) {
      initialDate = _tanggalPinjam!;
    } else if (isStart && _tanggalPinjam != null) {
      initialDate = _tanggalPinjam!;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: isStart ? now : _tanggalPinjam ?? now,
      lastDate: DateTime(now.year + 2),
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _tanggalPinjam = picked;
          if (_tanggalKembali != null && picked.isAfter(_tanggalKembali!)) {
            _tanggalKembali = null;
          }
        } else {
          _tanggalKembali = picked;
        }
      });
    }
  }
  // ------------------------------------------

  // --- FUNGSI NOTIFIKASI DYNAMIC ISLAND CUSTOM ---
  void _showDynamicIslandNotification(String message, {Color color = Colors.black, IconData icon = Icons.info_outline, Duration duration = const Duration(seconds: 3)}) {
    // Hapus notifikasi yang sedang aktif
    _overlayEntry?.remove();
    _overlayEntry = null;

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 10, // Posisi di bawah status bar
        left: 20,
        right: 20,
        child: FadeTransition(
          opacity: _animation,
          child: ScaleTransition(
            scale: _animation,
            child: Material( // Penting untuk mencegah rendering error di atas Scaffold
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min, // Membuat lebar seperlunya
                  children: [
                    Icon(icon, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        message,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // Tampilkan Overlay
    Overlay.of(context).insert(_overlayEntry!);

    // Jalankan animasi masuk
    _animationController.forward(from: 0.0);

    // Atur timer untuk menghapus Overlay
    Future.delayed(duration, () {
      if (!mounted) return;
      // Jalankan animasi keluar sebelum menghapus
      _animationController.reverse().then((_) {
        _overlayEntry?.remove();
        _overlayEntry = null;
      });
    });
  }
  // -----------------------------------------------------

  void _submitForm() async {
    // 1. Validasi Form
    if (!_formKey.currentState!.validate() ||
        _tanggalPinjam == null ||
        _tanggalKembali == null) {
      _showDynamicIslandNotification(
        "Lengkapi semua data termasuk tanggal dan alasan",
        color: Colors.orange,
        icon: Icons.warning_amber_rounded,
        duration: const Duration(seconds: 4),
      );
      return;
    }

    final int? jumlahPinjam = int.tryParse(_jumlahController.text);

    if (jumlahPinjam == null || jumlahPinjam <= 0) {
      _showDynamicIslandNotification(
        "Jumlah pinjam tidak valid.",
        color: Colors.orange,
        icon: Icons.warning_amber_rounded,
      );
      return;
    }

    // 2. Ambil userId dari SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final int? userId = prefs.getInt('userId');

    if (userId == null) {
      _showDynamicIslandNotification(
        "User ID tidak ditemukan. Silakan login ulang.",
        color: Colors.red.shade700,
        icon: Icons.lock_open_rounded,
        duration: const Duration(seconds: 5),
      );
      return;
    }

    // 3. Indikator loading
    _showDynamicIslandNotification(
      "Sedang mengajukan peminjaman...",
      color: Colors.blue.shade700,
      icon: Icons.hourglass_top,
      duration: const Duration(hours: 1), // Tahan lama sampai ada hasil
    );
    await Future.delayed(const Duration(milliseconds: 500)); // Delay sedikit untuk animasi loading

    // 4. Kirim data ke API
    final String resultMessage = await _peminjamanService.ajukanPeminjaman(
      fasilitasId: widget.fasilitas.id,
      namaPeminjam: widget.nama,
      jumlah: jumlahPinjam,
      tglPinjam: _tanggalPinjam!,
      tglKembali: _tanggalKembali!,
      alasan: _alasanController.text,
      userId: userId,
    );

    // Hapus snackBar loading Dynamic Island
    _overlayEntry?.remove();
    _overlayEntry = null;

    // 5. Tampilkan hasil
    if (resultMessage.toLowerCase().contains("success")) {
      // ✅ Jika sukses
      final String successMsg = resultMessage.replaceAll('SUCCESS:', '').trim();
      _showDynamicIslandNotification(
        "Peminjaman berhasil: $successMsg",
        color: Colors.green.shade700,
        icon: Icons.check_circle_outline,
        duration: const Duration(seconds: 4),
      );

      // Arahkan ke halaman daftar peminjaman setelah 2 detik
      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ListPeminjamanPage(
              role: widget.role,
              nama: widget.nama,
            ),
          ),
        );
      });
    } else {
      // ❌ Jika gagal
      _showDynamicIslandNotification(
        "Gagal mengajukan: $resultMessage",
        color: Colors.red.shade700,
        icon: Icons.error_outline,
        duration: const Duration(seconds: 5),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    // ... (Konten build method tetap sama, karena perubahan ada di fungsi notifikasi)
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(left: 10.0),
          child: Row(
            children: [
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: const Padding(
                  padding: EdgeInsets.only(right: 8.0),
                  child:
                      Icon(Icons.arrow_back_ios, color: Colors.black, size: 24),
                ),
              ),
              const Text(
                "Detail Sewa",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 21,
                ),
              ),
            ],
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // --- Produk Informasi ---
              const Text("Produk Informasi",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: widget.fasilitas.gambarUrl.startsWith('http')
                    ? Image.network(
                        widget.fasilitas.gambarUrl,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          print('❌ Gagal memuat gambar di form peminjaman: $error');
                          return Container(
                            width: 80,
                            height: 80,
                            color: Colors.grey.shade200,
                            child: const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
                          );
                        },
                      )
                    : Image.asset(
                        widget.fasilitas.gambarUrl,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          print('❌ Gagal load asset: ${widget.fasilitas.gambarUrl}');
                          return Container(
                            width: 80,
                            height: 80,
                            color: Colors.grey.shade200,
                            child: const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
                          );
                        },
                      ),
              ),

                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.fasilitas.nama,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.fasilitas.deskripsi,
                          style: const TextStyle(
                              fontSize: 14, color: Colors.black54),
                        ),
                        Text(
                          "Available Sisa: ${widget.fasilitas.jumlah} Barang",
                          style: const TextStyle(
                              fontSize: 14, color: Color(0xFF388E3C)),
                        ),
                      ],
                    ),
                  )
                ],
              ),
              const SizedBox(height: 24),

              // --- Waktu Pinjam & Kembali ---
                Row(
                children: [
                  Expanded(
                    child: Text("Waktu Pinjam",
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  Expanded(
                    child: Text("Waktu Pengembalian",
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Row(
                children: [
                  // Tanggal Pinjam
                  Expanded(
                    child: TextFormField(
                      readOnly: true, // TIDAK BISA DIKETIK
                      onTap: () =>
                          _selectDate(context, true), // MEMANGGIL DATE PICKER
                      decoration: InputDecoration(
                        hintText: "DD/MM/YYYY",
                        border: const OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey)),
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 10),
                        suffixIcon: Icon(Icons.calendar_today_outlined,
                            color: Colors.grey.shade600, size: 20),
                      ),
                      controller: TextEditingController(
                        text: _tanggalPinjam == null
                            ? ''
                            : DateFormat('dd/MM/yyyy')
                                .format(_tanggalPinjam!),
                      ),
                      validator: (value) => _tanggalPinjam == null
                          ? "Pilih tanggal pinjam"
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Tanggal Kembali
                  Expanded(
                    child: TextFormField(
                      readOnly: true, // TIDAK BISA DIKETIK
                      onTap: () =>
                          _selectDate(context, false), // MEMANGGIL DATE PICKER
                      decoration: InputDecoration(
                        hintText: "DD/MM/YYYY",
                        border: const OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey)),
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 10),
                        suffixIcon: Icon(Icons.calendar_today_outlined,
                            color: Colors.grey.shade600, size: 20),
                      ),
                      controller: TextEditingController(
                        text: _tanggalKembali == null
                            ? ''
                            : DateFormat('dd/MM/yyyy')
                                .format(_tanggalKembali!),
                      ),
                      validator: (value) => _tanggalKembali == null
                          ? "Pilih tanggal kembali"
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // --- Jumlah Barang Dibutuhkan ---
              const Text("Jumlah Barang Dibutuhkan",
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _jumlahController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding:
                      EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Jumlah tidak boleh kosong";
                  }
                  if (int.tryParse(value) == null || int.parse(value) <= 0) {
                    return "Jumlah harus angka positif";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // --- Alasan Menggunakan Barang ---
              const Text("Alasan Menggunakan Barang",
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _alasanController,
                maxLines: 4,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding:
                      EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                ),
                validator: (value) =>
                    value!.isEmpty ? "Alasan tidak boleh kosong" : null,
              ),
              const SizedBox(height: 40),

              // --- Tombol Ajukan ---
              ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF388E3C), // Hijau
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  "Ajukan",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}