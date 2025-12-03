import 'package:flutter/material.dart';
import 'listFasilitas.dart';
import 'form_peminjaman.dart' as FormPeminjaman;
import 'peminjaman.dart';
import 'form_tambahBarang.dart';
import 'welcome_page.dart';
import 'listFasilitas.dart' as FasilitasList;
import 'fasilitas_model.dart'; // ✅ Import model Fasilitas

// Ekstensi kapitalisasi string
extension CapitalizeExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1).toLowerCase();
  }
}

class DashboardPage extends StatelessWidget {
  final String role;
  final String nama;

  const DashboardPage({
    super.key,
    required this.role,
    required this.nama,
    // Menambahkan key untuk dialog
  });

  // =========================================================
  // === FUNGSI MODIFIKASI: Pop-up Notifikasi yang Modern ===
  // =========================================================
  void showModernPeminjamanNotification(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          // Menggunakan ClipRRect untuk border radius pada Dialog
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Ikon Notifikasi
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.info_outline,
                    color: Color(0xFF2E7D32),
                    size: 40,
                  ),
                ),
                const SizedBox(height: 15),

                // Judul
                const Text(
                  "Info Peminjaman",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87),
                ),
                const SizedBox(height: 10),

                // Konten Pesan
                const Text(
                  "Untuk melakukan peminjaman, silakan pilih barang yang ingin dipinjam melalui menu 'List Fasilitas' terlebih dahulu. Form peminjaman langsung hanya untuk barang yang sudah dipilih.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 20),

                // Tombol Aksi (Menggunakan ElevatedButton untuk menekankan aksi utama)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      // Langsung arahkan ke List Fasilitas
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ListFasilitasPage(
                            role: role,
                            nama: nama,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32), // Warna Hijau Utama
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Buka List Fasilitas",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Tombol Tutup (Menggunakan TextButton)
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text(
                    "Tutup",
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // =========================================================
  // === WIDGET UTAMA (build) - Diubah menjadi ListView ===
  // =========================================================
  @override
  Widget build(BuildContext context) {
    final normalizedRole = role.trim().toLowerCase();
    final isStaff = normalizedRole == "staff";
    final isRTRW = normalizedRole == "rtrw";
    final headerText = "Selamat Datang ${role.capitalize()}";

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        // 🚨 MODIFIKASI: Mengganti SingleChildScrollView + Column menjadi ListView
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            const SizedBox(height: 20),
            // ================= HEADER =================
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const WelcomePage(),
                      ),
                    );
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: Colors.green.shade200, width: 1),
                    ),
                    child: const Icon(Icons.arrow_back,
                        color: Colors.green, size: 24),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                          children: [
                            TextSpan(
                                text: headerText
                                    .split(' ')
                                    .sublist(0, 2)
                                    .join(' ')),
                            TextSpan(
                              text: " ${role.capitalize()}",
                              style: const TextStyle(
                                  color: Color(0xFF2E7D32)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        "Aplikasi Peminjaman Fasilitas RT/RW",
                        style: TextStyle(
                            fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            // ================= MENU =================
            if (isRTRW)
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  buildMenuItem(
                    context,
                    label: "List Fasilitas",
                    imagePath: "assets/listFasilitas.png",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ListFasilitasPage(
                              role: role, nama: nama),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 20),
                  buildMenuItem(
                    context,
                    label: "Status Peminjaman",
                    imagePath: "assets/statusPeminjaman.png",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ListPeminjamanPage(
                              role: role, nama: nama),
                        ),
                      );
                    },
                  ),
                ],
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Center(
                      child: buildMenuItem(
                        context,
                        label: "List Fasilitas",
                        imagePath: "assets/listFasilitas.png",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ListFasilitasPage(
                                  role: role, nama: nama),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: buildMenuItem(
                        context,
                        label: isStaff
                            ? "Tambah Barang"
                            : "Form Peminjaman",
                        imagePath: isStaff
                            ? "assets/addIcon.png"
                            : "assets/formPeminjaman.png",
                        onTap: () {
                          if (isStaff) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    FormTambahBarangPage(
                                        role: role, nama: nama),
                              ),
                            );
                          } else {
                            // === PANGGIL FUNGSI MODIFIKASI DISINI ===
                            showModernPeminjamanNotification(context);
                          }
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: buildMenuItem(
                        context,
                        label: "Status Peminjaman",
                        imagePath: "assets/statusPeminjaman.png",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ListPeminjamanPage(
                                      role: role, nama: nama),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 25),

            // ================= BANNER =================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                  horizontal: 18, vertical: 18),
              decoration: BoxDecoration(
                color: const Color(0xFF2E7D32),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Seluruh Kebutuhan Fasilitas Ada di Fasikat!",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          "Seluruh peminjaman akan menjadi lebih mudah saat menggunakan Fasikat.",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 1,
                    child: Image.asset(
                      "assets/dashboard1.png",
                      fit: BoxFit.contain,
                      height: 80,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 17),

            // ================= REKOMENDASI TITLE =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      "Rekomendasi Barang Peminjaman",
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () {
                      // Aksi untuk tombol More: navigasi ke ListFasilitasPage
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ListFasilitasPage(
                              role: role, nama: nama),
                        ),
                      );
                    },
                    child: const Text(
                      "More",
                      style: TextStyle(
                          fontSize: 13, color: Colors.green),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ===== FIXED REKOMENDASI FUTUREBUILDER =====
            FutureBuilder<List<Fasilitas>>(
              future:
                  FasilitasList.ListFasilitasPage.getRekomendasi(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                      child: Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(
                              color: Colors.green)));
                }

                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Gagal memuat data. Periksa koneksi atau server: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Tidak ada rekomendasi fasilitas saat ini.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  );
                }

                final fasilitasList = snapshot.data!;

                return GridView.builder(
                  shrinkWrap: true, // WAJIB ada di dalam ListView
                  physics: const NeverScrollableScrollPhysics(), // WAJIB ada di dalam ListView
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio:
                        0.85, 
                  ),
                  itemCount: fasilitasList.length,
                  itemBuilder: (context, index) {
                    final fasilitas = fasilitasList[index];

                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 5,
                            offset: const Offset(2, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(14)),
                            child: Image.network(
                              fasilitas.gambarUrl, // ✅ pakai langsung dari model
                              height: 120,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.broken_image, color: Colors.grey),
                            ),

                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  fasilitas.nama,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  fasilitas.deskripsi,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      const TextStyle(fontSize: 11),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Available: ${fasilitas.jumlah} Barang",
                                  style: const TextStyle(
                                      color: Colors.green,
                                      fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget buildMenuItem(BuildContext context,
      {required String label,
      required String imagePath,
      required VoidCallback onTap}) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(14),
            child: Image.asset(imagePath, fit: BoxFit.contain),
          ),
        ),
        const SizedBox(height: 6),
        Text(label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
      ],
    );
  }
}