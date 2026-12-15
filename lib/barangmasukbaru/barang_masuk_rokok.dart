import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hayami_app/barangmasukbaru/detail_masuk_rokok.dart';
import 'package:http/http.dart' as http;
import 'package:dropdown_button2/dropdown_button2.dart';

class BarangMasukRokok extends StatefulWidget {
  @override
  State<BarangMasukRokok> createState() => _BarangMasukRokokState();
}

class _BarangMasukRokokState extends State<BarangMasukRokok> {
  String? selectedGudang;
  List<String> gudangList = [];

Future<List<dynamic>> fetchData() async {
  final url = Uri.https("meroketbossku.com", "/sistem/mobile/barang_masuk_rokok.php");
  final response = await http.get(url);

  if (response.statusCode == 200) {
    final data = json.decode(response.body);

    final List<dynamic> items;
    if (data is List) {
      items = data;
    } else if (data is Map) {
      items = [data];
    } else {
      items = [];
    }

    // Filter sesuai gudang jika dipilih
    var filteredData = items;
    if (selectedGudang != null) {
      filteredData = items
          .where((item) => item["dibuat_oleh"].toString() == selectedGudang)
          .toList();
    }

    // Urutkan data
    filteredData.sort((a, b) {
      // Step 1: Prioritaskan Not Approve (status != "a")
      if (a["status"] == "a" && b["status"] != "a") return 1;
      if (a["status"] != "a" && b["status"] == "a") return -1;

      // Step 2: Kalau sama-sama Approve / sama-sama Not Approve
      final dateA = DateTime.tryParse(a["tgl_po"].toString()) ?? DateTime(1970);
      final dateB = DateTime.tryParse(b["tgl_po"].toString()) ?? DateTime(1970);
      return dateB.compareTo(dateA); // descending
    });

    return filteredData;
  } else {
    throw Exception("Gagal ambil data. Status ${response.statusCode}");
  }
}

  String getStatusLabel(String status) {
    if (status == 'a') return 'Approve';
    return 'Not Approve';
  }

  @override
  void initState() {
    super.initState();
    // fetchGudang();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A152A), // hitam keunguan tua
        title: const Text(
          "Barang Masuk",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: fetchData(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("Tidak ada data"));
                }

                final data = snapshot.data!;

                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    final item = data[index];

                    return Card(
                      color: const Color(0xFF1E1A2E),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                      elevation: 6,
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailMasukRokok(item: item),
                            ),
                          );

                          if (result == true) {
                            setState(() {});
                          }
                        },
                        title: Text(
                          item["id_po1"] ?? "",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 6),
                            Text(
                              "Customer: ${item["nm_supp"]}",
                              style: const TextStyle(color: Colors.white),
                            ),
                            Text(
                              "Tanggal: ${item["tgl_po"]}",
                              style: const TextStyle(color: Colors.white),
                            ),
                            Text(
                              "Dibuat oleh: ${item["dibuat_oleh"]}",
                              style: const TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: item["status"] == "a" ? Colors.green : Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            getStatusLabel(item["status"]),
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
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
}