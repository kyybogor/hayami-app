import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hayami_app/barang-keluar-sks/listbarang.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

String jenisLabel(String jenis) {
  return jenis.toUpperCase() == "PT" ? "P" : "N";
}

String cleanProductName(String name) {
  return name.replaceAll(RegExp(r'\s*\([NP]\)\s*$'), '').trim();
}
class InputPenjualanPage extends StatefulWidget {
  const InputPenjualanPage({Key? key}) : super(key: key);

  @override
  State<InputPenjualanPage> createState() => _InputPenjualanPageState();
}

class _InputPenjualanPageState extends State<InputPenjualanPage> {
  String? selectedCustomer;
  String? selectedProduct;
  String? selectedCustomerP; // dari Pilih Customer P
String? selectedCustomerN; // dari Pilih Customer N
  bool isSubmitting = false;
  String? fUser;
  List<Map<String, dynamic>> customersN = [];
List<Map<String, dynamic>> customersP = [];
  List<Map<String, dynamic>> products = [];
  List<Map<String, dynamic>> transaksiList = [];
  final TextEditingController lastPriceController = TextEditingController();
  final TextEditingController qtyController = TextEditingController();
  final TextEditingController hargaController = TextEditingController();
  final TextEditingController produkController = TextEditingController();
  final TextEditingController keteranganController = TextEditingController();
  int maxQty = 0;
  TextEditingController? produkAutoController;
  final TextEditingController lastDateController = TextEditingController();
  String? selectedJenis;
  final formatCurrency =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
  super.initState();
  getSession();
  fetchCustomersN();
  fetchCustomersP();
  fetchProducts();
}

Future<void> fetchCustomersN() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? idUser = prefs.getString("id_user");

  final response = await http.get(
    Uri.parse("https://gmpack.id/cargozy.id/sistem_update/mobile_sks/customer.php"),
  );

  if (response.statusCode == 200) {
    List<dynamic> allCustomers = jsonDecode(response.body);

    List<Map<String, dynamic>> filtered = allCustomers
    .where((cust) => cust["nm_sales"].toString() == idUser)
    .map<Map<String, dynamic>>((cust) => Map<String, dynamic>.from(cust))
    .toList();

setState(() {
  customersN = filtered;
});
  }
}
Future<void> fetchCustomersP() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? idUser = prefs.getString("id_user");

  final response = await http.get(
    Uri.parse("https://gmpack.id/cargozy.id/sistem_update/mobile_sks/customer_pt.php"),
  );

  if (response.statusCode == 200) {
    List<dynamic> allCustomers = jsonDecode(response.body);

    List<Map<String, dynamic>> filtered = allCustomers
    .where((cust) => cust["nm_sales"].toString() == idUser)
    .map<Map<String, dynamic>>((cust) => Map<String, dynamic>.from(cust))
    .toList();

setState(() {
  customersP = filtered;
});
  }
}
Future<void> getSession() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();

  setState(() {
    fUser = prefs.getString("f_user");
  });
}
Future<void> fetchLastPrice() async {
  final customerCode = selectedCustomerP ?? selectedCustomerN;
  if (customerCode == null || selectedProduct == null) return;

  try {
    final response = await http.get(
      Uri.parse("https://gmpack.id/cargozy.id/sistem_update/mobile_sks/get_last_price.php"),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final rawProductName = products
    .firstWhere((p) => p["id_produk"].toString() == selectedProduct)["nm_produk"]
    .toString();

final productName = cleanProductName(rawProductName);

      if (data[productName] != null) {
        final match = (data[productName] as List).firstWhere(
          (item) => item["f_cuscode"] == customerCode,
          orElse: () => null,
        );

        if (match != null) {
          setState(() {
            double lastPrice =
                double.tryParse(match["f_price"].toString()) ?? 0;
            lastPriceController.text =
                formatCurrency.format(lastPrice);

            DateTime parsed =
                DateTime.tryParse(match["f_date"].toString()) ??
                    DateTime(2000);
            lastDateController.text =
                DateFormat("dd-MM-yyyy").format(parsed);
          });
        }
      }
    }
  } catch (_) {
    lastPriceController.text = formatCurrency.format(0);
  }
}

Future<void> fetchProducts() async {
  final response = await http.get(
    Uri.parse("https://gmpack.id/cargozy.id/sistem_update/mobile_sks/produk.php"),
  );

  if (response.statusCode == 200) {
    final List data = jsonDecode(response.body);

    setState(() {
      products = data.cast<Map<String, dynamic>>();
    });
  }
}

void tambahTransaksi() {
  // Cek customer sudah dipilih minimal salah satu
  if ((selectedCustomerP == null || selectedCustomerP!.isEmpty) &&
      (selectedCustomerN == null || selectedCustomerN!.isEmpty)) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Peringatan"),
        content: const Text("Mohon pilih customer terlebih dahulu"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("OK"),
          ),
        ],
      ),
    );
    return;
  }

  // Cek produk, qty, harga
  if (selectedProduct == null ||
      qtyController.text.isEmpty ||
      hargaController.text.isEmpty) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Peringatan"),
        content: const Text("Mohon lengkapi produk, qty, dan harga"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("OK"),
          ),
        ],
      ),
    );
    return;
  }

  // Ambil data produk
  final produk = products.firstWhere(
    (element) =>
        element["id_produk"].toString() == selectedProduct &&
        element["jenis"].toString() == selectedJenis,
  );

  int qtyAsli = int.tryParse(qtyController.text) ?? 0; // qty input user
  int konversi = int.tryParse(produk["konversi"].toString()) ?? 1;
  int qtyFinal = qtyAsli * konversi; // qty setelah konversi

  String hargaClean = hargaController.text
      .replaceAll("Rp", "")
      .replaceAll(".", "")
      .trim();
  int harga = int.tryParse(hargaClean) ?? 0;

  int total = harga * qtyFinal;

setState(() {
  transaksiList.add({
    "produk": produk["nm_produk"],
    "jenis": produk["jenis"],
    "qty_asli": qtyAsli,
    "qty": qtyFinal,
    "pack": konversi,
    "harga": harga,
    "total": total,
  });

  // Reset input
  selectedProduct = null;
  selectedJenis = null;
  qtyController.clear();
  hargaController.clear();
  produkController.clear();
  produkAutoController?.clear();
  lastPriceController.clear();
  lastDateController.clear();
  maxQty = 0;
});
}

  void hapusTransaksi(int index) {
    setState(() {
      transaksiList.removeAt(index);
    });
  }

Future<void> inputPesanan() async {
  if (isSubmitting) return;
if (transaksiList.isEmpty ||
    ((selectedCustomerP == null || selectedCustomerP!.isEmpty) &&
     (selectedCustomerN == null || selectedCustomerN!.isEmpty))) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text("Peringatan"),
      content: const Text("Mohon lengkapi transaksi terlebih dahulu"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text("OK"),
        ),
      ],
    ),
  );
  return;
}

bool adaPT =
    transaksiList.any((trx) => trx["jenis"].toString().toUpperCase() == "PT");

bool adaNonPT =
    transaksiList.any((trx) => trx["jenis"].toString().toUpperCase() != "PT");

// Jika ada barang PT tapi customer P tidak dipilih
if (adaPT && (selectedCustomerP == null || selectedCustomerP!.isEmpty)) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text("Peringatan"),
      content: const Text(
          "Barang PT hanya boleh untuk Customer P"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text("OK"),
        ),
      ],
    ),
  );
  return;
}

if (adaNonPT && (selectedCustomerN == null || selectedCustomerN!.isEmpty)) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text("Peringatan"),
      content: const Text(
          "Barang NON PT hanya boleh untuk Customer N"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text("OK"),
        ),
      ],
    ),
  );
  return;
}

showDialog(
  context: context,
  builder: (ctx) => Dialog(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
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
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start, // judul kiri
        children: [
  const Text(
    "Konfirmasi",
    style: TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
  ),
  const SizedBox(height: 12),

  const Text(
    "Apakah Anda yakin ingin menginput transaksi ini?",
    style: TextStyle(color: Colors.white, fontSize: 16),
  ),

  const SizedBox(height: 16),

  TextField(
    controller: keteranganController,
    maxLines: 2,
    style: const TextStyle(color: Colors.white),
    decoration: InputDecoration(
      hintText: "Masukkan keterangan pesanan...",
      hintStyle: const TextStyle(color: Colors.white70),
      filled: true,
      fillColor: Colors.white.withOpacity(0.1),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.white),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.white),
      ),
    ),
  ),

  const SizedBox(height: 20),

  Row(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      TextButton(
        onPressed: () => Navigator.pop(ctx),
        child: const Text(
          "Batal",
          style: TextStyle(color: Colors.white),
        ),
      ),
      const SizedBox(width: 8),
      TextButton(
  onPressed: isSubmitting
      ? null
      : () async {
          setState(() => isSubmitting = true);

          Navigator.pop(ctx);

          try {
            SharedPreferences prefs =
                await SharedPreferences.getInstance();
            String? idUser = prefs.getString("id_user");

            if (idUser == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("ID User tidak ditemukan")),
              );
              setState(() => isSubmitting = false);
              return;
            }

            final data = {
              "customerP": selectedCustomerP,
              "customerN": selectedCustomerN,
              "id_user": idUser,
              "f_user": fUser,
              "keterangan": keteranganController.text,
              "transaksi": transaksiList,
            };

            final response = await http.post(
              Uri.parse(
                  "https://gmpack.id/cargozy.id/sistem_update/mobile_sks/barang_keluar.php"),
              headers: {"Content-Type": "application/json"},
              body: jsonEncode(data),
            );

            if (response.statusCode == 200) {
              final result = jsonDecode(response.body);

              if (result["status"] == "success") {
                final transaksiSelesai =
                    List<Map<String, dynamic>>.from(transaksiList);

                setState(() {
                  transaksiList.clear();
                  keteranganController.clear();
                });

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ListBarangPage(
                      transaksi: transaksiSelesai,
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Gagal: ${result["message"]}")),
                );
              }
            }
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Error: $e")),
            );
          }

          setState(() => isSubmitting = false);
        },
  child: isSubmitting
      ? const SizedBox(
          height: 16,
          width: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.yellowAccent,
          ),
        )
      : const Text(
          "Ya",
          style: TextStyle(color: Colors.yellowAccent),
        ),
),
    ],
  ),
],
      ),
    ),
  ),
);
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: const Color(0xFF800000),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Input Penjualan",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dropdown Customer
Autocomplete<Map<String, dynamic>>(
  optionsBuilder: (TextEditingValue textEditingValue) {
    if (textEditingValue.text.isEmpty) return const Iterable<Map<String, dynamic>>.empty();
    return customersP.where((cust) => cust["nm_cust"].toString().toLowerCase().contains(textEditingValue.text.toLowerCase()));
  },
  displayStringForOption: (cust) => cust["nm_cust"].toString(),
  onSelected: (cust) {
    setState(() {
      selectedCustomerP = cust["id_cust"].toString().trim();
    });
    fetchLastPrice();
  },
  fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      readOnly: selectedCustomerP != null && selectedCustomerP!.isNotEmpty, // ❌ jadi readonly setelah pilih
      decoration: InputDecoration(
        labelText: "Pilih Customer P",
        border: const OutlineInputBorder(),
        suffixIcon: selectedCustomerP != null && selectedCustomerP!.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  setState(() {
                    selectedCustomerP = null;
                    controller.clear();
                  });
                  fetchLastPrice(); // update harga terakhir jika perlu
                },
              )
            : null,
      ),
    );
  },
),
              const SizedBox(height: 16),
Autocomplete<Map<String, dynamic>>(
  optionsBuilder: (TextEditingValue textEditingValue) {
    if (textEditingValue.text.isEmpty) return const Iterable<Map<String, dynamic>>.empty();
    return customersN.where((cust) => cust["nm_cust"].toString().toLowerCase().contains(textEditingValue.text.toLowerCase()));
  },
  displayStringForOption: (cust) => cust["nm_cust"].toString(),
  onSelected: (cust) {
    setState(() {
      selectedCustomerN = cust["id_cust"].toString().trim();
    });
    fetchLastPrice();
  },
  fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      readOnly: selectedCustomerN != null && selectedCustomerN!.isNotEmpty, // ❌ readonly setelah pilih
      decoration: InputDecoration(
        labelText: "Pilih Customer N",
        border: const OutlineInputBorder(),
        suffixIcon: selectedCustomerN != null && selectedCustomerN!.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  setState(() {
                    selectedCustomerN = null;
                    controller.clear();
                  });
                  fetchLastPrice();
                },
              )
            : null,
      ),
    );
  },
),
              const SizedBox(height: 16),

Autocomplete<Map<String, dynamic>>(
  optionsBuilder: (TextEditingValue textEditingValue) {
    if (textEditingValue.text.isEmpty) {
      return const Iterable<Map<String, dynamic>>.empty();
    }

    return products.where((prod) {
      final jenis = prod["jenis"].toString();
      final label =
          "${prod["nm_produk"]} (${jenisLabel(jenis)})".toLowerCase();

      return label.contains(textEditingValue.text.toLowerCase());
    });
  },

  displayStringForOption: (Map<String, dynamic> prod) {
    final jenis = prod["jenis"].toString();
    return "${prod["nm_produk"]} (${jenisLabel(jenis)})";
  },

  onSelected: (Map<String, dynamic> prod) {
    setState(() {
      selectedProduct = prod["id_produk"].toString();
      selectedJenis = prod["jenis"].toString(); // nilai asli tetap disimpan

      maxQty = int.tryParse(prod["qty"].toString()) ?? 0;
      qtyController.clear();

      double hargaRaw = double.tryParse(prod["harga"].toString()) ?? 0;
      hargaController.text = formatCurrency.format(hargaRaw);

      produkController.text =
          "${prod["nm_produk"]} (${jenisLabel(prod["jenis"].toString())})";
    });

    fetchLastPrice();
  },

  fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
    produkAutoController = controller;
    return TextField(
      controller: controller,
      focusNode: focusNode,
      decoration: const InputDecoration(
        labelText: "Pilih Produk",
        border: OutlineInputBorder(),
      ),
    );
  },
),
              const SizedBox(height: 16),
Row(
  crossAxisAlignment: CrossAxisAlignment.start, // sejajarkan bagian atas
  children: [
    // Input Qty
    Expanded(
      flex: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: qtyController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: "Qty",
              border: const OutlineInputBorder(),
            ),
            onChanged: (val) {
              if (val.isNotEmpty) {
                int inputQty = int.tryParse(val) ?? 0;
                if (inputQty > maxQty) {
                  qtyController.text = maxQty.toString();
                  qtyController.selection = TextSelection.fromPosition(
                    TextPosition(offset: qtyController.text.length),
                  );
                }
              }
            },
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(
              "Max $maxQty",
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        ],
      ),
    ),
    const SizedBox(width: 8),

    // Harga Terakhir (read-only)
    Expanded(
  flex: 2,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextFormField(
        controller: lastPriceController,
        readOnly: true,
        decoration: InputDecoration(
          labelText: "Harga Terakhir",
          border: OutlineInputBorder(),
        ),
      ),
      SizedBox(height: 4),
      Text(
        lastDateController.text,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey,
        ),
      ),
    ],
  ),
),
  ],
),


const SizedBox(height: 16),

// Baris Harga + Tombol Add
Row(
  crossAxisAlignment: CrossAxisAlignment.end,
  children: [
    Expanded(
      flex: 3,
      child: TextFormField(
        controller: hargaController,
        keyboardType: TextInputType.number,
        style: const TextStyle(fontSize: 16),
        decoration: const InputDecoration(
          labelText: "Harga",
          border: OutlineInputBorder(),
        ),
      ),
    ),
    const SizedBox(width: 10),
    ElevatedButton(
      onPressed: tambahTransaksi,
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
      ),
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF800000),
              Color(0xFF000000),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          alignment: Alignment.center,
          child: const Text(
            "Add",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    ),
  ],
),
              const SizedBox(height: 20),

              // List transaksi
              Column(
  children: transaksiList
      .asMap()
      .entries
      .map((entry) {
        int index = entry.key;
        var trx = entry.value;
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Stack(
              children: [
                // Isi utama
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
  "${trx["produk"]} (${trx["jenis"]})",
  style: const TextStyle(fontWeight: FontWeight.bold),
),
                          const SizedBox(height: 4),
                          Text(
                              "Qty: ${trx["qty"]} | Harga: ${formatCurrency.format(trx["harga"])}"),
                        ],
                      ),
                    ),
                    Text(
                      formatCurrency.format(trx["total"]),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),

                // Tombol X rapat di pojok kanan atas
                Positioned(
                  top: -4, // tarik lebih ke atas
                  right: -4, // tarik lebih ke kanan
                  child: InkWell(
                    onTap: () => hapusTransaksi(index),
                    child: const Icon(
                      Icons.close,
                      color: Colors.red,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      })
      .toList(),
),

              const SizedBox(height: 30),

              // Tombol Input Pesanan (posisi bawah tapi ikut scroll)
              SizedBox(
  width: double.infinity,
  child: ElevatedButton(
    onPressed: inputPesanan,
    style: ElevatedButton.styleFrom(
      padding: EdgeInsets.zero, // biar gradient full area
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
    child: Ink(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF800000), // maroon
            Color(0xFF000000), // hitam
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        child: const Text(
          "Input Pesanan",
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ),
  ),
),
            ],
          ),
        ),
      ),
    );
  }
}