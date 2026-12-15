import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hayami_app/report/detail_report_outbound.dart';
import 'package:http/http.dart' as http;
import 'package:dropdown_button2/dropdown_button2.dart';

class ReportOutbound extends StatefulWidget {
  @override
  State<ReportOutbound> createState() => _ReportOutboundState();
}

class _ReportOutboundState extends State<ReportOutbound> {
  String? selectedGudang;
  List<String> gudangList = [];
  late Future<List<dynamic>> futureReport; // simpan Future biar bisa di-refresh

  Future<List<dynamic>> fetchData() async {
    final url = Uri.https("meroketbossku.com", "/sistem/mobile/report_outbound.php");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      final List<dynamic> report;
      if (data is List) {
        report = data;
      } else if (data is Map) {
        report = [data];
      } else {
        report = [];
      }

      if (selectedGudang != null && selectedGudang!.isNotEmpty) {
        final selected = selectedGudang!.toLowerCase().trim();
        return report.where((item) {
          final idCabang = (item["id_cabang"] ?? '').toString().toLowerCase().trim();
          return idCabang.contains(selected);
        }).toList();
      }

      return report;
    } else {
      throw Exception("Gagal ambil data. Status ${response.statusCode}");
    }
  }

  Future<void> fetchGudang() async {
    final url = Uri.https("meroketbossku.com", "/sistem/mobile/gudang.php");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      final List<dynamic> gudang;
      if (data is List) {
        gudang = data;
      } else if (data is Map) {
        gudang = [data];
      } else {
        gudang = [];
      }

      setState(() {
        gudangList = gudang.map((e) => e["id_cabang"].toString()).toList();
      });
    } else {
      throw Exception("Gagal ambil data. Status ${response.statusCode}");
    }
  }

  @override
  void initState() {
    super.initState();
    fetchGudang();
    futureReport = fetchData(); // panggil pertama kali
  }

  Future<void> refreshData() async {
    setState(() {
      futureReport = fetchData(); // panggil ulang fetchData
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A152A),
        title: const Text(
          "Laporan Barang Keluar",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: refreshData, // tombol refresh manual
          ),
        ],
      ),
      body: Column(
        children: [
          // Dropdown filter gudang
          Padding(
            padding: const EdgeInsets.all(12),
            child: DropdownButtonHideUnderline(
              child: DropdownButton2<String>(
                isExpanded: true,
                hint: const Text("Pilih Gudang"),
                value: selectedGudang,
                items: gudangList.map((gudang) {
                  return DropdownMenuItem(
                    value: gudang,
                    child: Text(gudang),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedGudang = value;
                    futureReport = fetchData(); // refresh otomatis saat filter berubah
                  });
                },
                buttonStyleData: ButtonStyleData(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                    color: Colors.white,
                  ),
                  elevation: 2,
                ),
                dropdownStyleData: DropdownStyleData(
                  maxHeight: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white,
                  ),
                  elevation: 4,
                ),
              ),
            ),
          ),

          // List data laporan
          Expanded(
            child: RefreshIndicator(
              onRefresh: refreshData, // tarik untuk refresh
              child: FutureBuilder<List<dynamic>>(
                future: futureReport,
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
                                builder: (_) => DetailReportOutbound(item: item),
                              ),
                            );
                            if (result == true) {
                              refreshData(); // refresh setelah kembali dari detail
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
                                "Customer: ${item["nm_supp"]}",
                                style: const TextStyle(color: Colors.white),
                              ),
                              Text(
                                "Cabang: ${item["id_cabang"]}",
                                style: const TextStyle(color: Colors.white),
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
          ),
        ],
      ),
    );
  }
}
