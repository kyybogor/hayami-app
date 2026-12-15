import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class DetailKeluarRokok extends StatefulWidget {
  final Map<String, dynamic> item;
  const DetailKeluarRokok({super.key, required this.item});

  @override
  State<DetailKeluarRokok> createState() => _DetailKeluarRokokState();
}

class _DetailKeluarRokokState extends State<DetailKeluarRokok> {
  bool _isLoading = false;
  bool _approved = false;

  @override
  void initState() {
    super.initState();
    // set awal apakah sudah approve
    _approved = widget.item["status_tr"] == "a";
  }

  String formatRupiah(String value) {
    final number = int.tryParse(value) ?? 0;
    return NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(number);
  }

  Future<void> approveTransaksi(BuildContext context, String idSo1) async {
  setState(() {
    _isLoading = true;
  });

  final url = Uri.https(
    "meroketbossku.com",
    "/sistem/mobile/approve_so_mobile.php",
    {"id_so1": idSo1},
  );

  try {
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data is Map && data["success"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Berhasil approve")),
        );
        setState(() {
          _approved = true; // update lokal
        });
        await Future.delayed(const Duration(seconds: 1));
        if (context.mounted) {
          Navigator.pop(context, true); // balik dengan status berhasil
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Gagal approve")),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error ${response.statusCode}")),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Terjadi error: $e")),
    );
  } finally {
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }
}

int getTotalSemua(List barangList) {
  int total = 0;
  for (var barang in barangList) {
    final nilai = int.tryParse(barang["total"].toString()) ?? 0;
    total += nilai;
  }
  return total;
}

  void showConfirmDialog(BuildContext context, String idSo1) {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) {
          return AlertDialog(
            title: const Text("Konfirmasi"),
            content: const Text("Apakah Anda yakin ingin approve transaksi ini?"),
            actions: [
              TextButton(
                onPressed: _isLoading ? null : () => Navigator.pop(ctx),
                child: const Text("Batal"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3A2D5E),
                ),
                onPressed: _isLoading
                    ? null
                    : () {
                        Navigator.pop(ctx);
                        approveTransaksi(context, idSo1);
                      },
                child: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text("OK",
                        style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> barangList = widget.item["barang"] ?? [];
    final String idSo1 = widget.item["id_so1"].toString();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A152A),
        title: const Text(
          "Detail Barang Keluar",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
  padding: const EdgeInsets.all(8),
  children: [
    // Header detail transaksi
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
              "ID SO: ${widget.item["id_so1"] ?? ""}",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Tanggal: ${widget.item["tgl_so"] ?? "-"}",
              style: const TextStyle(color: Colors.white),
            ),
            Text(
              "Dibuat oleh: ${widget.item["id_cabang"] ?? "-"}",
              style: const TextStyle(color: Colors.white),
            ),
            Text(
              "Dikirim ke: ${widget.item["nm_supp"] ?? "-"}",
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    ),

    // List barang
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
    }).toList(),
  ],
),
      // tampilkan tombol hanya kalau belum approve
      bottomNavigationBar: SafeArea(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      // "Tombol" dummy untuk total (selalu tampil)
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Container(
          width: double.infinity,
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF3A2D5E), // sama warna seperti tombol approve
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

      // Tombol approve (hanya kalau belum approve)
      if (!_approved)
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
              onPressed:
                  _isLoading ? null : () => showConfirmDialog(context, idSo1),
              child: _isLoading
                  ? const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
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
