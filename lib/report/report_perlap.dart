import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:dropdown_button2/dropdown_button2.dart';

class LaporanPerlap extends StatefulWidget {
  const LaporanPerlap({super.key});

  @override
  State<LaporanPerlap> createState() => _LaporanPerlapState();
}

class _LaporanPerlapState extends State<LaporanPerlap> {
  String? selectedCabang;
  List<String> cabangList = [];
  DateTime startDate = DateTime.now().subtract(const Duration(days: 7));
  DateTime endDate = DateTime.now();

  String formatRupiah(dynamic value) {
    final number = int.tryParse(value.toString()) ?? 0;
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return formatCurrency.format(number);
  }

  Future<List<dynamic>> fetchLaporan() async {
    final url =
        Uri.https("meroketbossku.com", "/sistem/mobile/laporan-harian.php");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> laporan = data["data_perlap"] ?? [];

      final filteredTanggal = laporan.where((p) {
        final tgl = DateTime.tryParse(p["tgl_so"].toString());
        if (tgl == null) return false;
        return tgl.isAfter(startDate.subtract(const Duration(days: 1))) &&
            tgl.isBefore(endDate.add(const Duration(days: 1)));
      }).toList();

      if (selectedCabang != null && selectedCabang!.isNotEmpty) {
        final selected = selectedCabang!.toLowerCase().trim();
        final idCabangSelected = selected.split(" - ").first;
        return filteredTanggal.where((p) {
          final idCabangData =
              (p["id_cabang"] ?? "").toString().toLowerCase().trim();
          return idCabangData.contains(idCabangSelected);
        }).toList();
      }

      return filteredTanggal;
    } else {
      throw Exception("Gagal ambil data. Status ${response.statusCode}");
    }
  }

  Future<void> fetchCabang() async {
    final url = Uri.https("meroketbossku.com", "/sistem/mobile/gudang.php");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> cabang =
          data is List ? data : (data is Map ? [data] : []);
      setState(() {
        cabangList = cabang
            .map((e) => e["id_cabang"].toString())
            .where((id) => id.contains("perlap"))
            .toList();
      });
    } else {
      throw Exception("Gagal ambil data cabang. Status ${response.statusCode}");
    }
  }

  @override
  void initState() {
    super.initState();
    fetchCabang();
  }

  Future<void> pickStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime(2024, 1),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != startDate) {
      setState(() {
        startDate = picked;
      });
    }
  }

  Future<void> pickEndDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: endDate,
      firstDate: DateTime(2024, 1),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != endDate) {
      setState(() {
        endDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = const TextStyle(fontSize: 12);
    final headingStyle = const TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
      fontSize: 12,
    );

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A152A),
        title: const Text(
          "Laporan Penjualan Perlap",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton2<String>(
                          isExpanded: true,
                          hint: const Text("Cabang"),
                          value: selectedCabang,
                          items: cabangList.map((cabang) {
                            return DropdownMenuItem(
                              value: cabang,
                              child: Text(cabang),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedCabang = value;
                            });
                          },
                          buttonStyleData: ButtonStyleData(
                            height: 45,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade300),
                              color: Colors.white,
                            ),
                          ),
                          dropdownStyleData: DropdownStyleData(
                            maxHeight: 200,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A152A),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: const Icon(Icons.date_range, size: 10),
                        label: Text(
                          DateFormat('dd/MM/yyyy').format(startDate),
                          style:
                              const TextStyle(color: Colors.white, fontSize: 10),
                        ),
                        onPressed: () => pickStartDate(context),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A152A),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: const Icon(Icons.date_range, size: 10),
                        label: Text(
                          DateFormat('dd/MM/yyyy').format(endDate),
                          style:
                              const TextStyle(color: Colors.white, fontSize: 10),
                        ),
                        onPressed: () => pickEndDate(context),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<List<dynamic>>(
                  future: fetchLaporan(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(child: Text("Error: ${snapshot.error}"));
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text("Tidak ada data"));
                    }

                    final data = snapshot.data!;
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.topCenter,
                        child: DataTable(
                          dataRowMinHeight: 45,
                          dataRowMaxHeight: 55,
                          dividerThickness: 1,
                          border: TableBorder.all(
                            color: Colors.grey.shade400,
                            width: 1,
                          ),
                          headingRowColor: MaterialStateColor.resolveWith(
                            (states) => const Color(0xFF1E1A2E),
                          ),
                          headingTextStyle: headingStyle,
                          columns: const [
                            DataColumn(label: Text("No")),
                            DataColumn(label: Text("Tgl & User")),
                            DataColumn(label: Text("Total (Rp)")),
                          ],
                          rows: List.generate(data.length, (index) {
                            final item = data[index];
                            return DataRow(
                              color: MaterialStateColor.resolveWith((states) {
                                return index.isEven
                                    ? Colors.grey.shade100
                                    : Colors.white;
                              }),
                              cells: [
                                DataCell(Text("${index + 1}", style: textStyle)),
                                DataCell(
  Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(item["tgl_so"] ?? "", style: textStyle),
      const SizedBox(height: 2),
      Text(item["id_cabang"] ?? "", style: textStyle),
    ],
  ),
),
                                DataCell(Text(formatRupiah(item["total_harian"]),
                                    style: textStyle)),
                              ],
                            );
                          }),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          Positioned(
            right: 16,
            bottom: 90,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF1A152A),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black26, offset: Offset(0, 2), blurRadius: 5)
                ],
              ),
              child: FutureBuilder<List<dynamic>>(
                future: fetchLaporan(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Text(
                      "Total: Rp 0",
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    );
                  }

                  final total = snapshot.data!.fold<int>(
                      0,
                      (sum, item) =>
                          sum +
                          (int.tryParse(item["total_harian"].toString()) ?? 0));

                  return Text(
                    "Total: ${formatRupiah(total)}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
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
