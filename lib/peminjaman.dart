import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
// IMPOR FILE NOTIFIKASI KUSTOM
import 'notif-bar/notif.dart'; 

// -------------------------------------------------------------
// Model Peminjaman (Tidak Ada Perubahan)
// -------------------------------------------------------------
class Peminjaman {
  final int id;
  final int fasilitasId;
  final String barang;
  final int jumlahPinjam;
  final String peminjam;
  final String statusPeminjaman;
  final String tanggalMulai;
  final String tanggalSelesaiRencana;
  final String? tanggalKembaliAktual;
  final String? gambarUrl;
  final String alasan;

  Peminjaman({
    required this.id,
    required this.fasilitasId,
    required this.barang,
    required this.jumlahPinjam,
    required this.peminjam,
    required this.statusPeminjaman,
    required this.tanggalMulai,
    required this.tanggalSelesaiRencana,
    this.tanggalKembaliAktual,
    this.gambarUrl,
    required this.alasan,
  });

  factory Peminjaman.fromJson(Map<String, dynamic> json) {
    const String baseUrl =
        'https://administrative-morris-equal-joseph.trycloudflare.com';
    final fasilitas = json['fasilitas'];

    String? gambar;
    if (fasilitas != null &&
        fasilitas['gambar_url'] != null &&
        fasilitas['gambar_url'].toString().isNotEmpty) {
      gambar = fasilitas['gambar_url'].toString();

      // PERBAIKAN URL UNTUK MENAMBAH '/proxy-image/'
      if (!gambar.startsWith('http')) {
        // Hapus '/' di akhir baseUrl jika ada
        String cleanBaseUrl = baseUrl.endsWith('/')
            ? baseUrl.substring(0, baseUrl.length - 1)
            : baseUrl;
        // Hapus '/' di awal path gambar jika ada
        String cleanGambar =
            gambar.startsWith('/') ? gambar.substring(1) : gambar;

        // Gabungkan dengan penambahan /proxy-image/
        gambar = "$cleanBaseUrl/proxy-image/$cleanGambar";
      }
      // PERBAIKAN URL SELESAI
    }

    return Peminjaman(
      id: json['id'] as int,
      fasilitasId: json['fasilitas_id'] as int,
      barang: fasilitas['nama'] as String,
      jumlahPinjam: json['jumlah_pinjam'] as int,
      peminjam: json['nama_peminjam'] as String,
      statusPeminjaman: json['status_peminjaman'] as String,
      tanggalMulai: json['tanggal_pinjam'] as String,
      tanggalSelesaiRencana: json['tanggal_kembali_rencana'] as String,
      tanggalKembaliAktual: json['tanggal_kembali_aktual'] as String?,
      gambarUrl: gambar,
      alasan: json['alasan'] as String,
    );
  }
}

// -------------------------------------------------------------
// List Peminjaman Page
// -------------------------------------------------------------
class ListPeminjamanPage extends StatefulWidget {
  final String role;
  final String nama;

  const ListPeminjamanPage({
    super.key,
    required this.role,
    required this.nama,
  });

  @override
  State<ListPeminjamanPage> createState() => _ListPeminjamanPageState();
}

class _ListPeminjamanPageState extends State<ListPeminjamanPage> {
  final String baseUrl =
      'https://administrative-morris-equal-joseph.trycloudflare.com/api';

  Future<List<Peminjaman>>? _peminjamanFuture;
  int? userId;

  @override
  void initState() {
    super.initState();
    _loadUserIdAndFetch();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadUserIdAndFetch() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('userId');

    if (id != null) {
      setState(() {
        userId = id;
        _peminjamanFuture = fetchPeminjaman();
      });
    } else {
      // Ganti SnackBar dengan Dynamic Island Notif
      DynamicIslandNotification.show(
        context,
        "User ID tidak ditemukan di SharedPreferences",
        backgroundColor: Colors.red.shade700,
        icon: Icons.lock_open_rounded,
        duration: const Duration(seconds: 4),
      );
    }
  }

  Future<List<Peminjaman>> fetchPeminjaman() async {
    final roleLower = widget.role.toLowerCase();
    String endpoint;

    if (roleLower.contains("warga") && userId != null) {
      endpoint = '$baseUrl/peminjaman/user/$userId';
    } else {
      endpoint = '$baseUrl/peminjaman/';
    }

    final response = await http.get(
      Uri.parse(endpoint),
      headers: {
        'ngrok-skip-browser-warning': 'true',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      final List<dynamic> jsonList = decoded['data'] ?? [];
      return jsonList.map((e) => Peminjaman.fromJson(e)).toList();
    } else if (response.statusCode == 404) {
      return [];
    } else {
      throw Exception(
          'Gagal memuat data peminjaman. Status: ${response.statusCode}');
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _peminjamanFuture = fetchPeminjaman();
    });
  }

  Future<void> _aksiAPI(int id, String action, String successMessage) async {
    String endpoint;
    IconData icon = Icons.check_circle_outline;
    Color successColor = Colors.green.shade700;
    String actionName;

    switch (action) {
      case 'setujui':
        endpoint = '$baseUrl/peminjaman/setujui/$id';
        actionName = 'Persetujuan';
        icon = Icons.done_all;
        break;
      case 'tolak':
        endpoint = '$baseUrl/peminjaman/tolak/$id';
        actionName = 'Penolakan';
        successColor = Colors.red.shade700; // Penolakan dianggap "sukses" aksi
        icon = Icons.cancel;
        break;
      case 'serahkan':
        endpoint = '$baseUrl/peminjaman/serahkan/$id';
        actionName = 'Penyerahan';
        icon = Icons.send_time_extension;
        break;
      case 'kembalikan':
        endpoint = '$baseUrl/peminjaman/kembalikan/$id';
        actionName = 'Pengembalian';
        icon = Icons.history_toggle_off;
        break;
      default:
        throw Exception("Aksi tidak dikenal");
    }

    // Indikator Loading Dynamic Island
    DynamicIslandNotification.show(
      context,
      "Memproses $actionName...",
      backgroundColor: Colors.blue.shade700,
      icon: Icons.hourglass_top,
      duration: const Duration(hours: 1), // Tampilkan lebih lama, akan ditutup secara manual
    );
    await Future.delayed(const Duration(milliseconds: 500));
    
    // ✅ PERBAIKAN: Hapus loading overlay secara manual
    DynamicIslandNotification.dismiss();

    try {
      final response = await http.patch(
        Uri.parse(endpoint),
        headers: {
          'ngrok-skip-browser-warning': 'true',
          'Accept': 'application/json',
        },
      );

      final responseJson = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Ganti SnackBar Sukses dengan Dynamic Island Notif
        DynamicIslandNotification.show(
          context,
          successMessage,
          backgroundColor: successColor,
          icon: icon,
          duration: const Duration(seconds: 4),
        );
        _refreshData();
      } else {
        String errorMessage = responseJson['message'] ?? 'Gagal melakukan aksi.';
        // Ganti SnackBar Error dengan Dynamic Island Notif
        DynamicIslandNotification.show(
          context,
          errorMessage,
          backgroundColor: Colors.red.shade700,
          icon: Icons.error_outline,
          duration: const Duration(seconds: 5),
        );
      }
    } catch (e) {
      // Ganti SnackBar Koneksi Error dengan Dynamic Island Notif
      DynamicIslandNotification.show(
        context,
        'Error koneksi: Cek jaringan atau backend.',
        backgroundColor: Colors.red.shade700,
        icon: Icons.wifi_off_rounded,
        duration: const Duration(seconds: 5),
      );
    }
  }

  Color _getStatusColor(String status) {
    status = status.toLowerCase();
    if (status.contains("disetujui")) return Colors.blue.shade700;
    if (status.contains("diserahkan")) return Colors.green.shade700;
    if (status.contains("selesai") || status.contains("dikembalikan"))
      return Colors.grey.shade600;
    if (status.contains("ditolak")) return Colors.red.shade700;
    return Colors.orange.shade800;
  }

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '-';
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  Widget _placeholderImage() {
    return Container(
      width: 60,
      height: 60,
      color: Colors.grey.shade200,
      child: const Center(
        child: Icon(Icons.image_not_supported, size: 30, color: Colors.grey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final roleLower = widget.role.toLowerCase();
    final appBarTitle = (roleLower.contains("rtrw") || roleLower.contains("staff"))
        ? "Daftar Peminjaman"
        : "Status Peminjaman";

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(left: 10.0),
          child: Row(
            children: [
              InkWell(
                onTap: () => Navigator.pop(context),
                child: const Padding(
                  padding: EdgeInsets.only(right: 8.0),
                  child: Icon(Icons.arrow_back_ios, color: Colors.black, size: 24),
                ),
              ),
              Text(
                appBarTitle,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 23,
                ),
              ),
            ],
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const TextField(
                decoration: InputDecoration(
                  hintText: "Pencarian...",
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          Expanded(
            child: _peminjamanFuture == null
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _refreshData,
                    child: FutureBuilder<List<Peminjaman>>(
                      future: _peminjamanFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        } else if (snapshot.hasError) {
                          return Center(
                              child: Text(
                                  'Error memuat data: ${snapshot.error}. Cek koneksi & backend.'));
                        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return const Center(child: Text("Tidak ada riwayat peminjaman."));
                        } else {
                          final peminjamList = snapshot.data!;
                          return ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                            itemCount: peminjamList.length,
                            itemBuilder: (context, index) {
                              final item = peminjamList[index];
                              final roleLower = widget.role.toLowerCase();
                              if (roleLower.contains("warga") &&
                                  item.peminjam != widget.nama) {
                                return const SizedBox.shrink();
                              }
                              return _buildListItem(item: item, roleLower: roleLower);
                            },
                          );
                        }
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildListItem({required Peminjaman item, required String roleLower}) {
    final isRTRW = roleLower.contains("rtrw");
    final isStaff = roleLower.contains("staff");
    final status = item.statusPeminjaman;

    final canRTRWAct = isRTRW && status == "Diajukan";
    final canStaffSerahkan = isStaff && status == "Disetujui";
    final canStaffKembalikan =
        isStaff && status == "Diserahkan" && item.tanggalKembaliAktual == null;

    final statusColor = _getStatusColor(status);

    String detail1Text;
    String detail3Text;
    String detail4Text =
        "Rencana: ${_formatDate(item.tanggalMulai)} - ${_formatDate(item.tanggalSelesaiRencana)}";

    if (isRTRW || isStaff) {
      detail1Text = "Peminjam: ${item.peminjam}";
      detail3Text = "Alasan: ${item.alasan}";
    } else {
      detail1Text = "Status: $status";
      detail3Text = (item.tanggalKembaliAktual != null)
          ? "Dikembalikan: ${_formatDate(item.tanggalKembaliAktual)}"
          : "Dikembalikan: Belum";
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: (item.gambarUrl != null && item.gambarUrl!.isNotEmpty)
                      ? Image.network(
                          item.gambarUrl!,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              _placeholderImage(),
                        )
                      : _placeholderImage(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${item.barang} (${item.jumlahPinjam} unit)",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        detail1Text,
                        style: TextStyle(
                          fontSize: 13,
                          color:
                              isRTRW || isStaff ? Colors.black87 : statusColor,
                          fontWeight:
                              isRTRW || isStaff ? FontWeight.normal : FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (isRTRW || isStaff) ...[
                        Text("Status: $status",
                            style: TextStyle(
                                fontSize: 13,
                                color: statusColor,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(detail4Text,
                            style: const TextStyle(
                                fontSize: 13, color: Colors.black54)),
                        const SizedBox(height: 2),
                        Text(detail3Text,
                            style: const TextStyle(
                                fontSize: 13, color: Colors.black54)),
                      ] else ...[
                        Text(detail4Text,
                            style: const TextStyle(
                                fontSize: 13, color: Colors.black54)),
                        const SizedBox(height: 2),
                        Text(detail3Text,
                            style: const TextStyle(
                                fontSize: 13, color: Colors.blueGrey)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (canRTRWAct) _buildRTRWAksi(item),
            if (canStaffSerahkan) _buildStaffSerahkanButton(item),
            if (canStaffKembalikan) _buildStaffKembalikanButton(item),
          ],
        ),
      ),
    );
  }

  Widget _buildRTRWAksi(Peminjaman item) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () =>
                _aksiAPI(item.id, 'setujui', 'Pengajuan ${item.barang} disetujui.'),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                elevation: 0),
            child: const Text("Setuju"),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton(
            onPressed: () =>
                _aksiAPI(item.id, 'tolak', 'Pengajuan ${item.barang} ditolak.'),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                elevation: 0),
            child: const Text("Tolak"),
          ),
        ),
      ],
    );
  }

  Widget _buildStaffSerahkanButton(Peminjaman item) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => _aksiAPI(
            item.id, 'serahkan', 'Barang ${item.barang} berhasil diserahkan. Stok berkurang.'),
        icon: const Icon(Icons.send_time_extension),
        label: const Text("Serahkan Barang & Kurangi Stok"),
        style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue.shade700,
            foregroundColor: Colors.white,
            elevation: 0),
      ),
    );
  }

  Widget _buildStaffKembalikanButton(Peminjaman item) {
    final tanggalRencana = DateTime.parse(item.tanggalSelesaiRencana);
    final hariIni = DateTime.now();
    final bool isTanggalValid =
        hariIni.isAfter(tanggalRencana) || hariIni.isAtSameMomentAs(tanggalRencana);

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: isTanggalValid
            ? () => _aksiAPI(
                item.id, 'kembalikan', 'Pengembalian ${item.barang} dicatat. Stok bertambah.')
            : null,
        icon: const Icon(Icons.history_toggle_off),
        label: Text(
          isTanggalValid
              ? "Catat Pengembalian & Tambah Stok"
              : "Tgl. Pengembalian: ${_formatDate(item.tanggalSelesaiRencana)} (Disabled)",
          style: TextStyle(fontSize: isTanggalValid ? 14 : 12),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor:
              isTanggalValid ? Colors.green.shade700 : Colors.grey.shade400,
          foregroundColor:
              isTanggalValid ? Colors.white : Colors.black54,
          elevation: 0,
        ),
      ),
    );
  }
}