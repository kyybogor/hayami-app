import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hayami_app/barangkeluarbaru/detail_keluar_rokok.dart';
import 'package:http/http.dart' as http;
import 'package:dropdown_button2/dropdown_button2.dart';

class BarangKeluarRokok extends StatefulWidget {
  @override
  State<BarangKeluarRokok> createState() => _BarangKeluarRokokState();
}

class _BarangKeluarRokokState extends State<BarangKeluarRokok> {
  String? selectedGudang;
  List<String> gudangList = [];

Future<List<dynamic>> fetchData() async {
  final url = Uri.https("meroketbossku.com", "/sistem/mobile/barang_keluar_rokok.php");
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

    // Filter gudang jika dipilih
    var filteredData = items;
    if (selectedGudang != null) {
      filteredData = items
          .where((item) => item["id_cabang"].toString() == selectedGudang)
          .toList();
    }

    // Urutkan data:
    filteredData.sort((a, b) {
      // Step 1: Prioritaskan Not Approve (status_tr != "a")
      if (a["status_tr"] == "a" && b["status_tr"] != "a") return 1;
      if (a["status_tr"] != "a" && b["status_tr"] == "a") return -1;

      // Step 2: Kalau sama-sama approve atau sama-sama not approve,
      // urutkan berdasarkan tgl_so terbaru
      final dateA = DateTime.tryParse(a["tgl_so"].toString()) ?? DateTime(1970);
      final dateB = DateTime.tryParse(b["tgl_so"].toString()) ?? DateTime(1970);
      return dateB.compareTo(dateA);
    });

    return filteredData;
  } else {
    throw Exception("Gagal ambil data. Status ${response.statusCode}");
  }
}


// Future<void> fetchGudang() async {
//   final url = Uri.http("192.168.1.3", "/nindo/mobile/gudang.php");
//   final response = await http.get(url);

//   if (response.statusCode == 200) {
//     final data = json.decode(response.body);

//     final List<dynamic> gudang;
//     if (data is List) {
//       gudang = data;
//     } else if (data is Map) {
//       gudang = [data];
//     } else {
//       gudang = [];
//     }

//     setState(() {
//       gudangList = gudang.map((e) => e["id_cabang"].toString()).toList();
//     });
//   } else {
//     throw Exception("Gagal ambil data. Status ${response.statusCode}");
//   }
// }


  String getStatusLabel(String status) {
    if (status == "a") return "Approve";
    return "Not Approve";
  }

  Color getStatusColor(String status) {
    if (status == "a") return Colors.green;
    return Colors.red;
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
        backgroundColor: const Color(0xFF1A152A),
        title: const Text(
          "Barang Keluar",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // dropdown filter gudang
          // Padding(
          //   padding: const EdgeInsets.all(12),
          //   child: DropdownButtonHideUnderline(
          //     child: DropdownButton2<String>(
          //       isExpanded: true,
          //       hint: const Text("Pilih Gudang"),
          //       value: selectedGudang,
          //       items: gudangList.map((gudang) {
          //         return DropdownMenuItem(
          //           value: gudang,
          //           child: Text(gudang),
          //         );
          //       }).toList(),
          //       onChanged: (value) {
          //         setState(() {
          //           selectedGudang = value;
          //         });
          //       },
          //       buttonStyleData: ButtonStyleData(
          //         height: 50,
          //         padding: const EdgeInsets.symmetric(horizontal: 16),
          //         decoration: BoxDecoration(
          //           borderRadius: BorderRadius.circular(12),
          //           border: Border.all(color: Colors.grey.shade300),
          //           color: Colors.white,
          //         ),
          //         elevation: 2,
          //       ),
          //       dropdownStyleData: DropdownStyleData(
          //         maxHeight: 200, // maksimal tinggi dropdown (scroll kalau lebih)
          //         decoration: BoxDecoration(
          //           borderRadius: BorderRadius.circular(12),
          //           color: Colors.white,
          //         ),
          //         elevation: 4,
          //       ),
          //     ),
          //   ),
          // ),
          // list data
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
      builder: (_) => DetailKeluarRokok(item: item),
    ),
  );
  if (result == true) {
    setState(() {}); // trigger FutureBuilder build ulang, fetchData dipanggil lagi
  }
},

                        title: Text(
                          "ID SO: ${item["id_so1"] ?? ""}",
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
                              "Tanggal: ${item["tgl_so"]}",
                              style: const TextStyle(color: Colors.white),
                            ),
                            Text(
                              "Dibuat oleh: ${item["id_cabang"]}",
                              style: const TextStyle(color:  Colors.white),
                            ),
                            Text(
                              "Dikirim ke: ${item["nm_supp"]}",
                              style: const TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: getStatusColor(item["status_tr"]),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            getStatusLabel(item["status_tr"]),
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
