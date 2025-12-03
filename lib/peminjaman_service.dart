import 'dart:convert';
import 'package:http/http.dart' as http;
import 'fasilitas_model.dart';

// GANTI DENGAN URL API BACKEND ANDA
const String baseUrl = 'http://alamat.ip.anda/api'; 

class PeminjamanService {

  // Fungsi untuk mengajukan peminjaman (POST Request)
  Future<bool> ajukanPeminjaman({
    required int fasilitasId,
    required String namaPeminjam, 
    required int jumlah,
    required DateTime tglPinjam,
    required DateTime tglKembali, // tglKembali ini akan dikirim sebagai 'tanggal_kembali_rencana'
    required String alasan,
  }) async {
    // ASUMSI: Endpoint untuk menyimpan peminjaman adalah /api/peminjaman
    final url = Uri.parse('$baseUrl/peminjaman'); 
    
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          // Tambahkan header otorisasi (Bearer Token) jika diperlukan
        },
        body: jsonEncode({
          'fasilitas_id': fasilitasId,
          'nama_peminjam': namaPeminjam,
          'jumlah_pinjam': jumlah,
          'tanggal_pinjam': tglPinjam.toIso8601String().split('T')[0], 
          
          // --- PERBAIKAN DI SINI ---
          'tanggal_kembali_rencana': tglKembali.toIso8601String().split('T')[0], // Menggunakan nama kolom backend
          // --------------------------
          
          'alasan': alasan,
          // Anda mungkin ingin menyertakan status default di sini, 
          // atau biarkan backend yang mengisinya (misal: 'status_peminjaman': 'pending')
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        // Berhasil dibuat/disimpan
        return true;
      } else {
        print('Gagal mengajukan peminjaman: ${response.statusCode}');
        print('Response body: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error koneksi saat mengajukan peminjaman: $e');
      return false;
    }
  }

  // --- Tambahkan Fungsi Get List di sini ---
  /*
  Future<List<Peminjaman>> getListPeminjaman() async {
    final url = Uri.parse('$baseUrl/peminjaman');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      // Logic parsing JSON ke List<Peminjaman>
    }
    return [];
  }
  */
}