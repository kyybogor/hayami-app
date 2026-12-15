import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:intl/intl.dart';

class ProductRokokPage extends StatefulWidget {
  const ProductRokokPage({super.key});

  @override
  State<ProductRokokPage> createState() => _ProductRokokPageState();
}

class _ProductRokokPageState extends State<ProductRokokPage> {
  String? selectedCabang;
  List<String> cabangList = [];
  List<dynamic> products = [];
  bool isLoading = false; // ✅ indikator loading

  Future<void> fetchCabang() async {
    final url = Uri.https("meroketbossku.com", "/sistem/mobile/gudang.php");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> cabangData =
          data is List ? data : (data is Map ? [data] : []);
      final allCabang =
          cabangData.map((p) => p["id_cabang"].toString()).toSet().toList();

      setState(() {
        cabangList = allCabang;
      });
    } else {
      throw Exception("Gagal ambil data cabang");
    }
  }

  Future<void> fetchProducts() async {
    if (selectedCabang == null) return;

    setState(() {
      isLoading = true; // ✅ mulai loading
    });

    try {
      final url =
          Uri.https("meroketbossku.com", "/sistem/mobile/product_rokok.php");
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> allProducts =
            data is List ? data : (data is Map ? [data] : []);

        setState(() {
          products = allProducts.where((p) {
            final idCabang = p["id_cabang"].toString().toLowerCase().trim();
            final selected = selectedCabang!.toLowerCase().trim();
            return selected.contains(idCabang);
          }).toList();
        });
      } else {
        throw Exception("Gagal ambil data produk (${response.statusCode})");
      }
    } catch (e) {
      debugPrint("Error fetchProducts: $e");
    } finally {
      setState(() {
        isLoading = false; // ✅ selesai loading
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchCabang();
  }

  // Detail produk jadi satu baris
  String _buildDetail(dynamic p) {
    List<String> details = [];
    if (p["total_dus"] != null && p["total_dus"] != 0) {
      details.add("${p["total_dus"]} Dus");
    }
    if (p["total_slop"] != null && p["total_slop"] != 0) {
      details.add("${p["total_slop"]} Slop");
    }
    if (p["pcs"] != null && p["pcs"] != 0) {
      details.add("${p["pcs"]} Pcs");
    }
    return details.join("  ");
  }

  // Hitung total assets
  double _calculateTotalAssets(dynamic p) {
    final totalPcs = double.tryParse(p["qty"].toString()) ?? 0;
    final price = double.tryParse(p["price"].toString()) ?? 0;
    final hargaModal = double.tryParse(p["harga_modal"].toString()) ?? 0;

    if (p["id_cabang"] == "gudang-utama") {
      return totalPcs * hargaModal;
    } else {
      return totalPcs * price;
    }
  }

  // Format ke Rupiah
  String formatRupiah(double value) {
    final formatter =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);
    return formatter.format(value);
  }

  // Hitung total semua assets
  double getTotalAssetsAll() {
    double total = 0;
    for (var p in products) {
      total += _calculateTotalAssets(p);
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final totalAllAssets = getTotalAssetsAll();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A152A),
        title: const Text(
          "List Produk",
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
              // Dropdown filter cabang
              Padding(
                padding: const EdgeInsets.all(12),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton2<String>(
                    isExpanded: true,
                    hint: const Text("Pilih Cabang"),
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
                        products = [];
                      });
                      fetchProducts();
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

              // Data Table + Loading + Refresh
              Expanded(
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF1E1A2E),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: fetchProducts, // ✅ refresh data
                        color: const Color(0xFF1E1A2E),
                        child: products.isEmpty
                            ? ListView(
                                children: [
                                  SizedBox(height: 200),
                                  Center(
                                      child: Text(
                                          "Pilih cabang untuk menampilkan data")),
                                ],
                              )
                            : SingleChildScrollView(
                                scrollDirection: Axis.vertical,
                                child: DataTable(
                                  columnSpacing: 10,
                                  dataRowMinHeight: 36,
                                  dataRowMaxHeight: 48,
                                  headingRowHeight: 42,
                                  dividerThickness: 1,
                                  border: TableBorder.all(
                                    color: Colors.grey.shade400,
                                    width: 1,
                                  ),
                                  headingRowColor:
                                      MaterialStateColor.resolveWith(
                                          (states) =>
                                              const Color(0xFF1E1A2E)),
                                  headingTextStyle: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                  columns: const [
                                    DataColumn(
                                      label: Center(child: Text("No")),
                                    ),
                                    DataColumn(
                                      label: Center(child: Text("Product Name")),
                                    ),
                                    DataColumn(
                                      label: Center(child: Text("Pcs")),
                                    ),
                                    DataColumn(
                                      label: Center(child: Text("Assets")),
                                    ),
                                  ],
                                  rows: List.generate(products.length, (index) {
                                    final p = products[index];
                                    final totalAssets =
                                        _calculateTotalAssets(p);

                                    return DataRow(
                                      color:
                                          MaterialStateColor.resolveWith((_) {
                                        return index % 2 == 0
                                            ? Colors.grey.shade100
                                            : Colors.white;
                                      }),
                                      cells: [
                                        DataCell(Center(
                                          child: Text(
                                            "${index + 1}",
                                            style:
                                                const TextStyle(fontSize: 12),
                                          ),
                                        )),
                                        DataCell(
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                p["nm_product"] ?? "",
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 10,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                _buildDetail(p),
                                                style: const TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        DataCell(Center(
                                          child: Text(
                                            p["qty"].toString(),
                                            style:
                                                const TextStyle(fontSize: 12),
                                          ),
                                        )),
                                        DataCell(Align(
                                          alignment: Alignment.centerRight,
                                          child: Text(
                                            formatRupiah(totalAssets),
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        )),
                                      ],
                                    );
                                  }),
                                ),
                              ),
                      ),
              ),
            ],
          ),

          // Total Assets di kiri bawah
          if (products.isNotEmpty && !isLoading)
            Positioned(
              left: 16,
              bottom: 16,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1A2E),
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 5,
                      offset: const Offset(2, 3),
                    ),
                  ],
                ),
                child: Text(
                  "Assets: ${formatRupiah(totalAllAssets)}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
