import 'dart:convert';
import 'package:http/http.dart' as http;
import '../fasilitas_model.dart';

const String baseUrl = 'https://administrative-morris-equal-joseph.trycloudflare.com/api';

class PeminjamanService {
  Future<String> ajukanPeminjaman({
    required int fasilitasId,
    required int userId,
    required String namaPeminjam,
    required int jumlah,
    required DateTime tglPinjam,
    required DateTime tglKembali,
    required String alasan,
  }) async {
    final url = Uri.parse('$baseUrl/peminjaman/ajukan');

    final String formattedTglPinjam = tglPinjam.toIso8601String().split('T')[0];
    final String formattedTglKembali =
        tglKembali.toIso8601String().split('T')[0];

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'fasilitas_id': fasilitasId,
          'user_id': userId,
          'nama_peminjam': namaPeminjam,
          'jumlah_pinjam': jumlah,
          'tanggal_pinjam': formattedTglPinjam,
          'tanggal_kembali_rencana': formattedTglKembali,
          'alasan': alasan,
        }),
      );

      // --- Penanganan Respons ---
      if (response.statusCode >= 200 && response.statusCode < 300) {
        try {
          final data = jsonDecode(response.body);
          if (data is Map && data.containsKey('message')) {
            return "SUCCESS: ${data['message']}";
          }
          return "SUCCESS: ${response.body}";
        } catch (_) {
          return "SUCCESS: ${response.body}";
        }
      } else {
        try {
          final Map<String, dynamic> errorData = jsonDecode(response.body);
          if (response.statusCode == 422 && errorData.containsKey('errors')) {
            final firstError =
                errorData['errors'].values.first.first.toString();
            return "Validasi Gagal: $firstError";
          } else if (errorData.containsKey('message')) {
            return "Error ${response.statusCode}: ${errorData['message']}";
          } else {
            return "Error ${response.statusCode}: ${response.body}";
          }
        } catch (e) {
          return "Error ${response.statusCode}: Tidak dapat membaca respons backend.\nBody: ${response.body}";
        }
      }
    } catch (e) {
      return "Error Koneksi: ${e.toString()}";
    }
  }
}
