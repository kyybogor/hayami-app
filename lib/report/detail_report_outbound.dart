import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DetailReportOutbound extends StatefulWidget {
  final Map<String, dynamic> item;
  const DetailReportOutbound({super.key, required this.item});

  @override
  State<DetailReportOutbound> createState() => _DetailReportOutboundState();
}

class _DetailReportOutboundState extends State<DetailReportOutbound> {
  String formatRupiah(String value) {
    final number = int.tryParse(value) ?? 0;
    return NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(number);
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> barangList = widget.item["barang"] ?? [];

    // ✅ Hitung total keseluruhan
    final int totalKeseluruhan = barangList.fold(0, (sum, item) {
      final total = int.tryParse(item["total"].toString()) ?? 0;
      return sum + total;
    });

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A152A),
        title: const Text(
          "Detail Laporan Barang Keluar",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          // Daftar barang
          ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: barangList.length,
            itemBuilder: (context, index) {
              final barang = barangList[index];
              return Card(
                color: const Color(0xFF1E1A2E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                elevation: 6,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // kiri
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              barang["nm_product"] ?? "",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "Total: ${formatRupiah(barang["total"]?.toString() ?? '0')}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // kanan (qty + satuan)
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF3A2D5E),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "${barang["qty"]} ${barang["satuan"]}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // ✅ Label total keseluruhan (fixed di kanan bawah)
          Positioned(
            right: 16,
            bottom: 50,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1A152A),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                "Total Keseluruhan: ${formatRupiah(totalKeseluruhan.toString())}",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
