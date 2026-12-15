import 'package:flutter/material.dart';

class DetailAbsen extends StatelessWidget {
  final Map<String, dynamic> item;

  const DetailAbsen({Key? key, required this.item}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final baseUrl = "http://meroketbossku.com/sistem/uploads/absen/";

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A152A),
        title: const Text(
          "Detail Absen",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card Foto Masuk
            Card(
              color: const Color(0xFF1E1A2E),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Cabang: ${item["id_cabang"] ?? "-"}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text("Masuk: ${item["absen_masuk"] ?? "-"}",
                        style: const TextStyle(color: Colors.white)),
                    Text("Gaya Masuk: ${item["gaya_masuk"] ?? "-"}",
                        style: const TextStyle(color: Colors.white)),
                    const SizedBox(height: 10),
                    if (item["foto"] != null && item["foto"].toString().isNotEmpty)
                      AspectRatio(
                        aspectRatio: 3 / 4, // jaga proporsi supaya tidak gepeng
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            "$baseUrl${item["foto"]}",
                            fit: BoxFit.contain, // tampilkan utuh tanpa terpotong
                            errorBuilder: (context, error, stackTrace) =>
                                const Center(
                                  child: Text(
                                    "Gagal memuat foto masuk",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Card Foto Keluar
            Card(
              color: const Color(0xFF1E1A2E),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Keluar: ${item["absen_keluar"] ?? "-"}",
                        style: const TextStyle(color: Colors.white)),
                    Text("Gaya Keluar: ${item["gaya_keluar"] ?? "-"}",
                        style: const TextStyle(color: Colors.white)),
                    const SizedBox(height: 10),
                    if (item["foto_keluar"] != null &&
                        item["foto_keluar"].toString().isNotEmpty)
                      AspectRatio(
                        aspectRatio: 3 / 4,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            "$baseUrl${item["foto_keluar"]}",
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const Center(
                                  child: Text(
                                    "Gagal memuat foto keluar",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
