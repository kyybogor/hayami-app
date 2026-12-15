import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hayami_app/report/detail_report_inbound.dart';
import 'package:http/http.dart' as http;
import 'package:dropdown_button2/dropdown_button2.dart';

class ReportInbound extends StatefulWidget {
  @override
  State<ReportInbound> createState() => _ReportInboundState();
}

class _ReportInboundState extends State<ReportInbound> {
  String? selectedGudang;
  List<String> gudangList = [];
  bool isRefreshing = false; // ✅ untuk kontrol loading refresh

  // Ambil data laporan
  Future<List<dynamic>> fetchData() async {
    final url =
        Uri.https("meroketbossku.com", "/sistem/mobile/report_inbound.php");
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

      // Filter berdasarkan cabang yang dipilih
      if (selectedGudang != null && selectedGudang!.isNotEmpty) {
        final selected = selectedGudang!.toLowerCase().trim();
        return report.where((item) {
          final idCabang =
              (item["id_cabang"] ?? '').toString().toLowerCase().trim();
          return selected.contains(idCabang);
        }).toList();
      }

      return report;
    } else {
      throw Exception("Gagal ambil data. Status ${response.statusCode}");
    }
  }

  // Ambil daftar gudang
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

  // ✅ Fungsi refresh
  Future<void> _refreshData() async {
    setState(() {
      isRefreshing = true;
    });
    await fetchGudang();
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      isRefreshing = false;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchGudang();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A152A),
        title: const Text(
          "Laporan Barang Masuk",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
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

          // Daftar laporan inbound + refresh
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshData, // ✅ tarik ke bawah untuk refresh
              color: const Color(0xFF1A152A),
              child: FutureBuilder<List<dynamic>>(
                future: fetchData(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !isRefreshing) {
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
                        margin: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 4),
                        elevation: 6,
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          onTap: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailReportInbound(item: item),
                              ),
                            );

                            if (result == true) {
                              setState(() {}); // refresh setelah approve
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
                              Text(
                                "Id Cabang: ${item["id_cabang"]}",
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
