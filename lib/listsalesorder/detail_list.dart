import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DetailListPage extends StatelessWidget {
  final List<dynamic> detailData;

  const DetailListPage({super.key, required this.detailData});

  // Fungsi format angka dengan separator ribuan
  String formatAngka(String angka) {
    final number = double.tryParse(angka) ?? 0;
    return NumberFormat.decimalPattern('id').format(number);
  }

  // Hitung total semua jumlah
  double getTotalAmount() {
    double total = 0;
    for (var item in detailData) {
      total += double.tryParse(item['F_AMOUNT'].toString()) ?? 0;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final total = getTotalAmount();

    return Scaffold(
      backgroundColor: Colors.white, // background putih
      appBar: AppBar(
        centerTitle: true,
  title: const Text(
    "Detail Barang",
    style: TextStyle(color: Colors.white),
  ),
  backgroundColor: const Color(0xFF800000),
  iconTheme: const IconThemeData(
    color: Colors.white, // warna icon back jadi putih
  ),
),
      body: Column(
        children: [
          Expanded(
  child: ListView.builder(
    itemCount: detailData.length,
    itemBuilder: (context, index) {
      final item = detailData[index];
      return Card(
  elevation: 3,
  shadowColor: Colors.black.withOpacity(0.1),
  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(10),
    side: BorderSide(
      color: Colors.grey.withOpacity(0.25),
      width: 1,
    ),
  ),
  child: Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      gradient: LinearGradient(
        colors: [
          Colors.white,
          Colors.grey.shade100,
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: ListTile(
      title: Text(
        item['F_PRONAME'],
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        "Qty: ${item['F_QTY']} ${item['F_UNIT']}\nHarga: ${formatAngka(item['F_PRICE'])}",
        style: const TextStyle(
          color: Colors.black87,
        ),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: Colors.grey.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Text(
          formatAngka(item['F_AMOUNT']),
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ),
  ),
);
    },
  ),
),
          // Bagian total di bawah
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xFF800000),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                "TOTAL: ${formatAngka(total.toString())}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
