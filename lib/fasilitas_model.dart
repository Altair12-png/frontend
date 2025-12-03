class Fasilitas {
  final int id;
  final String nama;
  final String deskripsi;
  final int jumlah;
  final String gambarUrl; // ✅ camelCase

  Fasilitas({
    required this.id,
    required this.nama,
    required this.deskripsi,
    required this.jumlah,
    required this.gambarUrl,
  });

  factory Fasilitas.fromJson(Map<String, dynamic> json) {
    const String baseUrl = "https://administrative-morris-equal-joseph.trycloudflare.com/proxy-image";
    final String? gambarFile = json['gambar_url'] as String?;

    String fullImageUrl;

    if (gambarFile == null || gambarFile.isEmpty || gambarFile == 'null') {
      fullImageUrl = "$baseUrl/no-image.png";
    } else if (gambarFile.startsWith('http')) {
      final fileName = gambarFile.split('/').last;
      fullImageUrl = "$baseUrl/$fileName";
    } else {
      fullImageUrl = "$baseUrl/$gambarFile";
    }

    print("🖼️ Gambar fasilitas: $fullImageUrl"); // log debugging

    return Fasilitas(
      id: json['id'] ?? 0,
      nama: json['nama'] ?? 'N/A',
      deskripsi: json['deskripsi'] ?? 'Tidak ada deskripsi',
      jumlah: json['jumlah'] ?? 0,
      gambarUrl: fullImageUrl,
    );
  }
}
