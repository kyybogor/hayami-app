import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class LaporanProduk extends StatefulWidget {
  const LaporanProduk({super.key});

  @override
  State<LaporanProduk> createState() => _LaporanProdukState();
}

class _LaporanProdukState extends State<LaporanProduk> {
  List<dynamic> produkList = [];
  List<dynamic> filteredList = [];
  bool isLoading = true;
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    fetchProduk();
  }

  Future<void> fetchProduk() async {
    final response = await http.get(
      Uri.parse("https://gmpack.id/cargozy.id/sistem_update/mobile_sks/produk.php"),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        produkList = data;
        filteredList = data;
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  // format angka ribuan (tanpa Rp)
  String formatAngka(String angka) {
    final number = double.tryParse(angka) ?? 0;
    return NumberFormat.decimalPattern('id').format(number);
  }

  void filterSearch(String query) {
    setState(() {
      searchQuery = query.toLowerCase();
      filteredList = produkList.where((item) {
        final nama = item['nm_produk'].toString().toLowerCase();
        return nama.contains(searchQuery);
      }).toList();
    });
  }

Widget buildRow({
  required String no,
  required String product,
  required String harga,
  required String stock,
  bool isHeader = false,
}) {
  final style = TextStyle(
    fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
    color: isHeader ? Colors.white : Colors.black,
  );

  return Container(
    decoration: BoxDecoration(
      gradient: isHeader
          ? const LinearGradient(
              colors: [Color(0xFF800000), Color(0xFF000000)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
          : null,
      border: Border(
        bottom: BorderSide(color: Colors.grey.shade400, width: 1),
      ),
    ),
    child: Row(
      children: [
        Expanded(
          flex: 1,
          child: Container(
            alignment: isHeader ? Alignment.center : Alignment.centerLeft,
            padding: const EdgeInsets.all(8),
            child: Text(no, style: style),
          ),
        ),
        Expanded(
          flex: 4,
          child: Container(
            alignment: isHeader ? Alignment.center : Alignment.centerLeft,
            padding: const EdgeInsets.all(8),
            child: Text(product, style: style),
          ),
        ),
        Expanded(
          flex: 2,
          child: Container(
            alignment: isHeader ? Alignment.center : Alignment.centerRight,
            padding: const EdgeInsets.all(8),
            child: Text(harga, style: style),
          ),
        ),
        Expanded(
          flex: 2,
          child: Container(
            alignment: isHeader ? Alignment.center : Alignment.centerRight,
            padding: const EdgeInsets.all(8),
            child: Text(stock, style: style),
          ),
        ),
      ],
    ),
  );
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Laporan Produk", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF800000),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Input Search
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: "Cari Produk",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: filterSearch,
                  ),
                ),

                // Tabel dengan garis nyambung
                Expanded(
                  child: Stack(
                    children: [
                      // garis vertikal nyambung
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final totalWidth = constraints.maxWidth;
                          final col1 = totalWidth * (1 / 9); // flex 1 dari total 9
                          final col2 = col1 + totalWidth * (4 / 9);
                          final col3 = col2 + totalWidth * (2 / 9);

                          return Column(
                            children: [
                              Expanded(
                                child: Stack(
                                  children: [
                                    Positioned(
                                      left: col1,
                                      top: 0,
                                      bottom: 0,
                                      child: Container(width: 1, color: Colors.grey.shade400),
                                    ),
                                    Positioned(
                                      left: col2,
                                      top: 0,
                                      bottom: 0,
                                      child: Container(width: 1, color: Colors.grey.shade400),
                                    ),
                                    Positioned(
                                      left: col3,
                                      top: 0,
                                      bottom: 0,
                                      child: Container(width: 1, color: Colors.grey.shade400),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),

                      // isi tabel
                      Column(
                        children: [
                          buildRow(no: "No", product: "Product", harga: "Harga", stock: "Stock", isHeader: true),
                          Expanded(
                            child: ListView.builder(
                              itemCount: filteredList.length,
                              itemBuilder: (context, index) {
                                final item = filteredList[index];
                                return buildRow(
                                  no: "${index + 1}",
                                  product: item['nm_produk'],
                                  harga: formatAngka(item['harga']),
                                  stock: item['qty'],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
