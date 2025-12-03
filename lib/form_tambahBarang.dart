import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:path/path.dart' as path;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'listFasilitas.dart'; // Pastikan path ke ListFasilitasPage benar
import 'dart:typed_data'; // Import untuk Uint8List

class FormTambahBarangPage extends StatefulWidget {
  final String role;
  final String nama;

  const FormTambahBarangPage({
    super.key,
    required this.role,
    required this.nama,
  });

  @override
  State<FormTambahBarangPage> createState() => _FormTambahBarangPageState();
}

class _FormTambahBarangPageState extends State<FormTambahBarangPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaController;
  final TextEditingController _jumlahController = TextEditingController();
  final TextEditingController _deskripsiController = TextEditingController();

  // State untuk Mobile/Desktop
  File? _imageFile;
  // State untuk Web/Zapp Run (menyimpan data byte)
  Uint8List? _imageBytes; 
  // State BARU: Menyimpan nama file asli (penting untuk Web)
  String? _imageFileName; 

  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  final String baseUrl =
      'https://administrative-morris-equal-joseph.trycloudflare.com/api'; 

  final List<String> fasilitasTersedia = [
    'Proyektor',
    'Kursi Lipat',
    'Meja Rapat',
    'Sound System',
    'Kabel Roll',
  ];

  bool _showOptionsWhenEmpty = false;
  FocusNode? _attachedFocusNode;
  FocusNode _namaFocusNode = FocusNode(); 
  VoidCallback? _focusListener;
  bool _listenerAttached = false;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController();

    _focusListener = () {
        if (_namaFocusNode.hasFocus) {
          setState(() => _showOptionsWhenEmpty = true);
        } else {
          Future.delayed(const Duration(milliseconds: 100), () {
            if (mounted) setState(() => _showOptionsWhenEmpty = false);
          });
        }
      };
      _namaFocusNode.addListener(_focusListener!);
      _attachedFocusNode = _namaFocusNode;
      _listenerAttached = true;
  }

  // === FUNGSI NOTIFIKASI KUSTOM (DIALOG) ===
  void showCustomNotification(BuildContext context, bool success, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final icon = success ? Icons.check_circle_outline : Icons.error_outline;
        final color = success ? const Color(0xFF2E7D32) : Colors.red.shade700;
        final title = success ? "Sukses!" : "Gagal!";
        final buttonText = success ? "Lanjut" : "Tutup";

        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: success ? Colors.green.shade100 : Colors.red.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 40),
                ),
                const SizedBox(height: 15),
                Text(
                  title,
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold, color: color),
                ),
                const SizedBox(height: 10),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      if (success) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ListFasilitasPage(
                                role: widget.role, nama: widget.nama),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color, 
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      buttonText,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // === Ambil Gambar (MODIFIKASI UNTUK WEB/MOBILE & Simpan Nama File) ===
  Future<void> _pickImage() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      if (kIsWeb) {
        // Logika KHUSUS WEB/ZAPP RUN: Baca data file sebagai byte
        final bytes = await picked.readAsBytes();
        setState(() {
          _imageBytes = bytes;
          _imageFileName = picked.name; // <--- SIMPAN NAMA FILE ASLI
          _imageFile = null; // Kosongkan File natif
        });
      } else {
        // Logika MOBILE/DESKTOP: Simpan sebagai File (dart:io)
        setState(() {
          _imageFile = File(picked.path);
          _imageBytes = null; // Kosongkan byte
          _imageFileName = null; // Kosongkan nama file Web
        });
      }
    }
  }

  // === Kirim Data ke API (MODIFIKASI: Key 'gambar' untuk File/Bytes) ===
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      showCustomNotification(context, false, 'Mohon lengkapi semua bidang yang diperlukan.');
      return;
    }
    
    setState(() => _isLoading = true);

    try {
      final uri = Uri.parse('$baseUrl/fasilitas');
      var request = http.MultipartRequest('POST', uri);

      // Tambahkan field teks
      request.fields['nama'] = _namaController.text;
      request.fields['jumlah'] = _jumlahController.text;
      request.fields['deskripsi'] = _deskripsiController.text;

      // --- LOGIKA UPLOAD FILE BERDASARKAN PLATFORM (Key: 'gambar' Sesuai Brief Backend) ---
      if ((_imageBytes != null && kIsWeb) || (_imageFile != null && !kIsWeb)) {
        
        // Cek Web/Zapp Run
        if (_imageBytes != null && kIsWeb) {
          request.files.add(http.MultipartFile.fromBytes(
            'gambar', // Key harus 'gambar'
            _imageBytes!,
            // Menggunakan nama file asli, fallback jika nama file hilang
            filename: _imageFileName ?? path.basename(_namaController.text) + '.png',
          ));
        } 
        // Cek Mobile/Desktop
        else if (_imageFile != null) {
          request.files.add(await http.MultipartFile.fromPath(
            'gambar', // Key harus 'gambar'
            _imageFile!.path,
            filename: path.basename(_imageFile!.path),
          ));
        }
      }
      // ---------------------------------------------------------------------------------------

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();
      var jsonResponse = json.decode(responseBody);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Notifikasi SUKSES
        showCustomNotification(
          context,
          true,
          jsonResponse['message'] ?? 'Barang **${_namaController.text}** berhasil ditambahkan ke daftar fasilitas!',
        );

        // Reset form dan state gambar
        _formKey.currentState!.reset();
        _namaController.clear();
        _jumlahController.clear();
        _deskripsiController.clear();
        setState(() {
          _imageFile = null;
          _imageBytes = null; 
          _imageFileName = null; // Reset nama file juga
        });

      } else {
        // Notifikasi GAGAL
        String errorMessage = jsonResponse['message'] ?? 'Gagal menambah barang. Kode status: ${response.statusCode}. Silakan coba lagi.';
        
        if (jsonResponse['errors'] != null) {
          errorMessage += "\n\nDetail Error:\n";
          jsonResponse['errors'].forEach((key, value) {
            errorMessage += "- $key: ${value.join(', ')}\n";
          });
        }

        showCustomNotification(
          context,
          false,
          errorMessage,
        );
      }
    } catch (e) {
      // Notifikasi ERROR JARINGAN/SERVER
      showCustomNotification(
        context,
        false,
        'Terjadi kesalahan koneksi atau server: ${e.toString()}',
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    if (_listenerAttached &&
        _attachedFocusNode != null &&
        _focusListener != null) {
      _attachedFocusNode!.removeListener(_focusListener!);
    }
    _namaFocusNode.dispose();
    _namaController.dispose();
    _jumlahController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Widget _buildFieldTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    );
  }

  // === WIDGET: _buildFotoUploadArea() ===
  Widget _buildFotoUploadArea() {
    final isImageAvailable = _imageFile != null || _imageBytes != null;

    Widget imagePreview;
    if (_imageBytes != null && kIsWeb) {
      // Pratinjau untuk WEB/Zapp Run
      imagePreview = Image.memory(_imageBytes!, fit: BoxFit.cover, width: double.infinity);
    } else if (_imageFile != null) {
      // Pratinjau untuk MOBILE/DESKTOP
      imagePreview = Image.file(_imageFile!, fit: BoxFit.cover, width: double.infinity);
    } else {
      // Tampilan default jika tidak ada gambar
      imagePreview = Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.file_upload, size: 40, color: Colors.grey.shade600),
            const SizedBox(height: 8),
            Text('Upload Foto (Opsional)', 
                style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
          ],
        ),
      );
    }
    
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400, width: 1),
          borderRadius: BorderRadius.circular(8),
          color: Colors.grey[100],
        ),
        child: isImageAvailable
            ? Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: imagePreview,
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _imageFile = null;
                        _imageBytes = null;
                        _imageFileName = null; // Reset
                      }),
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(4),
                        child: const Icon(Icons.close, color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                ],
              )
            : imagePreview,
      ),
    );
  }

  // === WIDGET BUILD UTAMA ===
  @override
  Widget build(BuildContext context) {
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
              const Text(
                "Tambah Barang",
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
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    _buildFieldTitle('Nama Barang'),
                    Autocomplete<String>(
                      optionsBuilder: (TextEditingValue textEditingValue) {
                        final q = textEditingValue.text;
                        if (q.isEmpty) {
                          return _showOptionsWhenEmpty
                              ? fasilitasTersedia
                              : const Iterable<String>.empty();
                        }
                        return fasilitasTersedia.where((option) =>
                            option.toLowerCase().contains(q.toLowerCase()));
                      },
                      onSelected: (String selection) {
                        setState(() {
                          _namaController.text = selection;
                        });
                      },
                      fieldViewBuilder:
                          (context, textEditingController, focusNode, onFieldSubmitted) {
                        _namaController = textEditingController;
                        _namaFocusNode = focusNode; 

                        return TextFormField(
                          controller: textEditingController,
                          focusNode: focusNode,
                          decoration: InputDecoration(
                            hintText: 'Nama Barang Tersebut',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8)),
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 12, horizontal: 10),
                            suffixIcon: const Icon(Icons.arrow_drop_down),
                          ),
                          validator: (value) =>
                              value == null || value.isEmpty ? 'Nama barang harus diisi' : null,
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    _buildFieldTitle('Jumlah Barang'),
                    TextFormField(
                      controller: _jumlahController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Nominal',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 10),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Jumlah harus diisi';
                        }
                        if (int.tryParse(value) == null || int.parse(value) <= 0) {
                          return 'Jumlah harus berupa angka positif';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    _buildFieldTitle('Deskripsi (opsional)'),
                    TextFormField(
                      controller: _deskripsiController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: 'Tulis deskripsi singkat barang...',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 10),
                      ),
                    ),

                    const SizedBox(height: 16),

                    _buildFieldTitle('Foto Barang (Opsional)'),
                    _buildFotoUploadArea(),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(top: 8),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF388E3C),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Simpan Barang', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}