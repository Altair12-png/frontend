import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'form_peminjaman.dart';
import 'fasilitas_model.dart';

class ListFasilitasPage extends StatefulWidget {
  final String role;
  final String nama;

  const ListFasilitasPage({
    super.key,
    required this.role,
    required this.nama,
  });

  // ---- FUNGSI FETCH UNTUK DASHBOARD DAN HALAMAN INI ----
  static Future<List<Fasilitas>> getRekomendasi() async {
    const url = 'https://administrative-morris-equal-joseph.trycloudflare.com/api/fasilitas';
    print('Fetching from: $url');

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      print('STATUS CODE: ${response.statusCode}');

      // Hindari error substring jika body pendek
      final preview = response.body.length > 200
          ? response.body.substring(0, 200)
          : response.body;
      print('BODY PREVIEW: $preview');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is Map && decoded.containsKey('data')) {
          final List<dynamic> jsonList = decoded['data'];
          
          // 🔍 Tambahan debug: print semua URL dari API
          final fasilitasList = jsonList.map((e) {
            final fasilitas = Fasilitas.fromJson(e);
            print('✅ Gambar URL dari API: ${fasilitas.gambarUrl}');
            return fasilitas;
          }).toList();
          
          return fasilitasList;

        } else if (decoded is List) {
          return decoded.map((e) {
            final fasilitas = Fasilitas.fromJson(e);
            print('✅ Gambar URL dari API: ${fasilitas.gambarUrl}');
            return fasilitas;
          }).toList();
        } else {
          throw Exception('Format JSON tidak sesuai');
        }
      } else {
        throw Exception('Gagal memuat fasilitas. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      print('Terjadi error: $e');
      throw Exception('Gagal memuat data: $e');
    }
  }

  @override
  State<ListFasilitasPage> createState() => _ListFasilitasPageState();
}

class _ListFasilitasPageState extends State<ListFasilitasPage> {
  late Future<List<Fasilitas>> _fasilitasFuture;

  @override
  void initState() {
    super.initState();
    _fasilitasFuture = ListFasilitasPage.getRekomendasi();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text("List Fasilitas", style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Pencarian...',
                    border: InputBorder.none,
                    icon: Icon(Icons.search),
                  ),
                ),
              ),
            ),
          ),

          // FutureBuilder untuk menampilkan daftar fasilitas
          Expanded(
            child: FutureBuilder<List<Fasilitas>>(
              future: _fasilitasFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("Tidak ada fasilitas tersedia."));
                }

                final fasilitasList = snapshot.data!;
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  itemCount: fasilitasList.length,
                  itemBuilder: (context, index) {
                    final fasilitas = fasilitasList[index];
                    final bool isImageAvailable =
                        fasilitas.gambarUrl.isNotEmpty && fasilitas.gambarUrl != 'null';

                    // 🔍 Tambahan debug di UI
                    print('🖼️ Menampilkan gambar: ${fasilitas.gambarUrl}');

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 3,
                            offset: const Offset(1, 1),
                          ),
                        ],
                      ),
                      child: Padding(  
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Gambar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: isImageAvailable
                                  ? (fasilitas.gambarUrl.startsWith('http')
                                      ? Image.network(
                                          fasilitas.gambarUrl,
                                          width: 65,
                                          height: 65,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            print('❌ ERROR muat gambar: $error');
                                            return _placeholderImage();
                                          },
                                        )


                                      : Image.asset(
                                          fasilitas.gambarUrl,
                                          width: 65,
                                          height: 65,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) =>
                                              _placeholderImage(),
                                        ))
                                  : _placeholderImage(),
                            ),
                            const SizedBox(width: 12),

                            // Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    fasilitas.nama,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    fasilitas.deskripsi,
                                    style: const TextStyle(fontSize: 13),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "Jumlah Barang: ${fasilitas.jumlah}",
                                    style: const TextStyle(
                                      color: Colors.blue,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  if (widget.role == "warga") ...[
                                    const SizedBox(height: 8),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: TextButton(
                                        style: TextButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 18, vertical: 8),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                        ),
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => PeminjamanPage(
                                                role: widget.role,
                                                nama: widget.nama,
                                                fasilitas: fasilitas,
                                              ),
                                            ),
                                          );
                                        },
                                        child: const Text(
                                          'Pinjam Barang',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ]
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Widget placeholder gambar
  Widget _placeholderImage() {
    return Container(
      width: 65,
      height: 65,
      color: Colors.grey.shade200,
      child: const Center(
        child: Icon(Icons.image_not_supported, size: 30, color: Colors.grey),
      ),
    );
  }
}
