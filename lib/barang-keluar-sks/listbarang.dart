import 'package:flutter/material.dart';
import 'package:hayami_app/barang-keluar-sks/barang_keluar_sks.dart';
import 'package:intl/intl.dart';

class ListBarangPage extends StatelessWidget {
  final List<Map<String, dynamic>> transaksi;
  final formatCurrency =
      NumberFormat.currency(locale: 'id_ID', symbol: '', decimalDigits: 0);

  ListBarangPage({Key? key, required this.transaksi}) : super(key: key);

  int getTotalKeseluruhan() {
    return transaksi.fold(0, (sum, trx) => sum + (trx["total"] as int));
  }

  @override
  Widget build(BuildContext context) {
    int totalKeseluruhan = getTotalKeseluruhan();

    return Scaffold(
      appBar: AppBar(
  centerTitle: true,
  backgroundColor: const Color(0xFF800000),
  iconTheme: const IconThemeData(color: Colors.white), // ikon back putih
  title: const Text(
    "Detail Barang",
    style: TextStyle(color: Colors.white),
  ),
  leading: IconButton(
    icon: const Icon(Icons.arrow_back),
    onPressed: () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const InputPenjualanPage(),
        ),
      );
    },
  ),
),
      body: ListView.builder(
        itemCount: transaksi.length,
        itemBuilder: (context, index) {
          var trx = transaksi[index];
          return Card(
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  ),
  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  child: Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [
          Color(0xFF800000), // maroon
          Color(0xFF000000), // hitam
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
    padding: const EdgeInsets.all(12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Info produk di kiri
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                trx["produk"],
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Qty: ${trx["qty"]}",
                style: const TextStyle(color: Colors.white),
              ),
              Text(
                "Harga: ${formatCurrency.format(trx["harga"])}",
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        // Total per item di kanan
        Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            formatCurrency.format(trx["total"]),
            style: const TextStyle(
              color: Color(0xFF800000),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    ),
  ),
);

        },
      ),
      // Total keseluruhan ngambang bawah
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
        decoration: BoxDecoration(
          color: const Color(0xFF800000),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 6,
              offset: const Offset(0, 3),
            )
          ],
        ),
        child: Text(
          "TOTAL: ${formatCurrency.format(totalKeseluruhan)}",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
