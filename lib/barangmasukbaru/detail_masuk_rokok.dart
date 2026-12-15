import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class DetailMasukRokok extends StatefulWidget {
  final Map<String, dynamic> item;
  const DetailMasukRokok({super.key, required this.item});

  @override
  State<DetailMasukRokok> createState() => _DetailMasukRokokState();
}

class _DetailMasukRokokState extends State<DetailMasukRokok> {
  bool _isLoading = false;
  bool _isApproved = false; // flag status

  @override
  void initState() {
    super.initState();
    // cek status awal dari item
    _isApproved = widget.item["status"] == "a";
  }

  String formatRupiah(String value) {
    final number = int.tryParse(value) ?? 0;
    return NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(number);
  }

Future<void> approveTransaksi(BuildContext context) async {
  final idPo = widget.item["id_po1"].toString();
  final url = Uri.https(
    "meroketbossku.com",
    "/sistem/mobile/approve_po_mobile.php",
    {"id_po1": idPo},
  );

  setState(() {
    _isLoading = true;
  });

  try {
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is Map && result.containsKey("message")) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result["message"])),
        );

        if (result["success"] == true) {
          setState(() {
            _isApproved = true;
          });
          Navigator.pop(context, true);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Respon server tidak valid")),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal koneksi. Status ${response.statusCode}")),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Error: $e")),
    );
  } finally {
    setState(() {
      _isLoading = false;
    });
  }
}

  void showConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Konfirmasi"),
        content: const Text("Apakah Anda yakin ingin approve transaksi ini?"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
            },
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3A2D5E),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              approveTransaksi(context);
            },
            child: const Text("OK", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
int getTotalSemua(List barangList) {
  int total = 0;
  for (var barang in barangList) {
    final nilai = int.tryParse(barang["total"].toString()) ?? 0;
    total += nilai;
  }
  return total;
}
  @override
  Widget build(BuildContext context) {
    final List<dynamic> barangList = widget.item["barang"] ?? [];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A152A),
        title: const Text(
          "Detail Barang Masuk",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
  padding: const EdgeInsets.all(8),
  children: [
    // header info
    Card(
      color: const Color(0xFF1E1A2E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
  "${widget.item["id_po1"] ?? ''}",
  style: const TextStyle(
    color: Colors.white,
    fontSize: 18, // gedein ukuran
    fontWeight: FontWeight.bold, // bikin bold
  ),
),
            const SizedBox(height: 6),
            Text(
              "Customer: ${widget.item["nm_supp"] ?? ''}",
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 6),
            Text(
              "Tanggal: ${widget.item["tgl_po"] ?? ''}",
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 6),
            Text(
              "Dibuat oleh: ${widget.item["dibuat_oleh"] ?? ''}",
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    ),

    // daftar barang (mapping dari barangList)
    ...barangList.map((barang) {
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
                      "Total: ${formatRupiah(barang["total"] ?? '0')}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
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
            ],
          ),
        ),
      );
    }).toList(),
  ],
),
      // tombol approve hanya muncul kalau belum approved
      bottomNavigationBar: SafeArea(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      // kotak total (selalu tampil)
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Container(
          width: double.infinity,
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF3A2D5E),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            formatRupiah(getTotalSemua(barangList).toString()),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),

      // tombol approve hanya muncul kalau belum approved
      if (!_isApproved)
        Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3A2D5E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _isLoading ? null : () => showConfirmDialog(context),
              child: _isLoading
                  ? const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    )
                  : const Text(
                      "Approve",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
            ),
          ),
        ),
    ],
  ),
),

    );
  }
}
