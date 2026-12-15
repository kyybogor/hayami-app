import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hayami_app/Login/loginScreen.dart';
import 'package:hayami_app/barang-keluar-sks/barang_keluar_sks.dart';
import 'package:hayami_app/listproduksks/laporan_produk.dart';
import 'package:hayami_app/listsalesorder/list_sales_order.dart';
import 'package:hayami_app/user/list_user.dart';

void main() {
  runApp(const MyApp());
}

class MenuItem {
  final IconData icon;
  final String label;
  final Widget? destination;

  MenuItem({
    required this.icon,
    required this.label,
    this.destination,
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dashboard',
      theme: ThemeData(
        primaryColor: const Color(0xFF800000),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
      ),
      home: const DashboardScreenSks(),
    );
  }
}

class DashboardScreenSks extends StatefulWidget {
  const DashboardScreenSks({super.key});

  @override
  State<DashboardScreenSks> createState() => _DashboardScreenSksState();
}

class _DashboardScreenSksState extends State<DashboardScreenSks> {
  List<dynamic> promoList = [];
  List<dynamic> produkList = [];
  List<dynamic> filteredProduk = [];
  String? userGroup;

  @override
  void initState() {
    super.initState();
    loadUserGroup();
    fetchPromo();
  }

  // ===================== GET PROMO API =====================
  Future<void> loadUserGroup() async {
  final prefs = await SharedPreferences.getInstance();
  setState(() {
    userGroup = prefs.getString('grup');   // contoh nilai: SUPERADMIN
  });
}

  
  Future<void> fetchPromo() async {
    try {
      final response = await http.get(
        Uri.parse("https://gmpack.id/cargozy.id/sistem_update/mobile_sks/promo.php"),
      );

      if (response.statusCode == 200) {
        setState(() {
          promoList = jsonDecode(response.body);
        });
      }
    } catch (e) {
      debugPrint("Error Promo: $e");
    }
  }

  Future<void> fetchProduk() async {
  try {
    final response = await http.get(
      Uri.parse("https://gmpack.id/cargozy.id/sistem_update/mobile_sks/produk.php"),
    );

    if (response.statusCode == 200) {
      setState(() {
        produkList = jsonDecode(response.body);
        filteredProduk = produkList;
      });
    }
  } catch (e) {
    debugPrint("Error Produk: $e");
  }
}

Future<void> sendPromo(
  String procode,
  String proname,
  String jenis,
  String deskripsi,
) async {
  try {
    final response = await http.post(
      Uri.parse("https://gmpack.id/cargozy.id/sistem_update/mobile_sks/send_promo.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "procode": procode,
        "proname": proname,
        "jenis": jenis,
        "deskripsi": deskripsi
      }),
    );

    final data = jsonDecode(response.body);

    if (data["status"] == "success") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Promo berhasil disimpan")),
      );
      await fetchPromo();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["message"] ?? "Gagal")),
      );
    }
  } catch (e) {
    debugPrint("Error: $e");
  }
}

Future<void> deletePromo(
  String procode,
  String proname,
  String jenis,
) async {
  try {
    final response = await http.post(
      Uri.parse("https://gmpack.id/cargozy.id/sistem_update/mobile_sks/delete_promo.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "procode": procode,
        "proname": proname,
        "jenis": jenis,
      }),
    );

    final data = jsonDecode(response.body);

    if (data["status"] == "success") {
      await fetchPromo();
    }
  } catch (e) {
    debugPrint("Error: $e");
  }
}

void showAddPromoPopup() async {
  await fetchProduk();

  TextEditingController barangController = TextEditingController();
  TextEditingController deskripsiController = TextEditingController();

  List<dynamic> suggestions = [];

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setStateDialog) {
          return Dialog(
            insetPadding: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.8,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF800000), Color(0xFF000000)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.all(Radius.circular(14)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "Tambah Promo",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 20),

                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white54),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Nama Barang",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                                TextField(
                                  controller: barangController,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: const InputDecoration(
                                    hintText: "nama barang...",
                                    hintStyle: TextStyle(color: Colors.white38),
                                    border: InputBorder.none,
                                  ),
                                  onChanged: (value) {
                                    setStateDialog(() {
                                      if (value.isEmpty) {
                                        suggestions = [];
                                      } else {
                                        suggestions = produkList.where((item) {
                                          final nama = item["nm_produk"]
                                              .toString()
                                              .toLowerCase();
                                          return nama.contains(
                                              value.toLowerCase());
                                        }).toList();
                                      }
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),

                          if (suggestions.isNotEmpty)
                            Container(
                              height: 150,
                              margin: const EdgeInsets.only(top: 6),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.white24),
                              ),
                              child: ListView.builder(
                                itemCount: suggestions.length,
                                itemBuilder: (context, index) {
                                  final nama =
                                      suggestions[index]["nm_produk"];

                                  return InkWell(
                                    onTap: () {
                                      setStateDialog(() {
                                        barangController.text = nama;
                                        suggestions = [];
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10, horizontal: 8),
                                      child: Text(
                                        nama,
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),

                          const SizedBox(height: 16),

                          TextField(
                            controller: deskripsiController,
                            maxLines: 3,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              labelText: "Deskripsi Promo",
                              labelStyle: const TextStyle(color: Colors.white70),
                              enabledBorder: OutlineInputBorder(
                                borderSide:
                                    const BorderSide(color: Colors.white54),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: const BorderSide(
                                  color: Colors.yellowAccent,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                child: const Text(
                                  "Batal",
                                  style: TextStyle(color: Colors.white),
                                ),
                                onPressed: () => Navigator.pop(context),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: const Color(0xFF800000),
                                ),
                                child: const Text("Simpan"),
                                onPressed: () async {
  if (barangController.text.isEmpty || deskripsiController.text.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Isi nama dan deskripsi")),
    );
    return;
  }

  final selected = produkList.firstWhere(
    (item) => item["nm_produk"] == barangController.text,
    orElse: () => null,
  );

  if (selected == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Produk tidak ditemukan")),
    );
    return;
  }

final procode = selected["id_produk"];
final proname = selected["nm_produk"];
final jenis   = selected["jenis"];

Navigator.pop(context);

await sendPromo(
  procode,
  proname,
  jenis,
  deskripsiController.text,
);
},
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      );
    },
  );
}

void showDeletePromoPopup(
  String procode,
  String proname,
  String jenis,
  int index,
) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF800000), Color(0xFF000000)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Konfirmasi",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                "Apakah anda yakin ingin menghapus promo barang ini",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 15),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    child: const Text(
                      "Batal",
                      style: TextStyle(color: Colors.white),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),

                  const SizedBox(width: 10),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF800000),
                    ),
                    child: const Text("Hapus"),
                    onPressed: () async {
  Navigator.pop(context);

  await deletePromo(procode, proname, jenis);

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Promo berhasil dihapus")),
  );
},
                  ),
                ],
              )
            ],
          ),
        ),
      );
    },
  );
}

List<MenuItem> get mainMenuItems {
  List<MenuItem> items = [
    MenuItem(
      icon: Icons.inventory,
      label: "Sales Order",
      destination: InputPenjualanPage(),
    ),

    MenuItem(
      icon: Icons.local_shipping,
      label: "List Sales Order",
      destination: ListOrderPage(),
    ),

    MenuItem(
      icon: Icons.storage,
      label: "Stock",
      destination: LaporanProduk(),
    ),
  ];

  // hanya superadmin
  // if (userGroup == "superadmin") {
  //   items.add(
  //     MenuItem(
  //       icon: Icons.people,
  //       label: "List User",
  //       destination: ListUser(),
  //     ),
  //   );
  // }

  return items;
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Dashboard",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            tooltip: "Logout",
            onPressed: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return Dialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFF800000),
                            Color(0xFF000000),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                            "Apakah Anda yakin ingin keluar?",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                child: const Text(
                                  "Batal",
                                  style: TextStyle(color: Colors.white),
                                ),
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                              const SizedBox(width: 8),
                              TextButton(
                                child: const Text(
                                  "Keluar",
                                  style: TextStyle(color: Colors.yellowAccent),
                                ),
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => const LoginPage()),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          )
        ],
      ),
      body: Stack(
        children: [
          Opacity(
            opacity: 0.2,
            child: Image.asset(
              "assets/image/logo sks png.png",
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          ),

          // ===================== CONTENT =====================
          RefreshIndicator(
  onRefresh: () async {
    await fetchPromo();
  },
  child: SingleChildScrollView(
    physics: AlwaysScrollableScrollPhysics(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 40),

        // ============ MENU DASHBOARD =============
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          margin: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF800000),
                Color(0xFF000000),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
  children: [
    Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: mainMenuItems.take(3).map((menu) {
        return SizedBox(
          width: 90,
          child: _actionButton(menu, context),
        );
      }).toList(),
    ),

    const SizedBox(height: 14),

    if (mainMenuItems.length > 3)
  Row(
    children: [
      SizedBox(
        width: 90,
        child: _actionButton(mainMenuItems[3], context),
      ),
    ],
  ),
  ],
),
        ),

        // ===================== TEXT PROMO =====================
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            "List Barang Promo",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF000000),
            ),
          ),
        ),

        // ===================== LIST PROMO =====================
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            children: promoList.asMap().entries.map((entry) {
              int index = entry.key;
              var promo = entry.value;

              return Stack(
                children: [
                  // CARD PROMO
                  Card(
  elevation: 3,  
  shadowColor: Colors.black.withOpacity(0.1),
  margin: const EdgeInsets.symmetric(vertical: 6),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(10),
    side: BorderSide(
      color: Colors.grey.withOpacity(0.2),  
      width: 1,
    ),
  ),
  child: Container(
    width: double.infinity,
    height: 110,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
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
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                promo["nm_produk"] ?? "",
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 12,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 6),
              Text(
                promo["deskripsi"] ?? "",
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    ),
  ),
),

                  // ❌ TOMBOL X DI POJOK KANAN ATAS
                  if (userGroup == "superadmin")
                    Positioned(
  right: 4,
  top: 4,
  child: IconButton(
    icon: const Icon(
      Icons.close,
      color: Color(0xFF8B0000), // merah gelap
      size: 20,
    ),
    splashRadius: 20,
    onPressed: () {
      final procode = promo["id_produk"];
      final proname = promo["nm_produk"];
      final jenis   = promo["jenis"];

      showDeletePromoPopup(procode, proname, jenis, index);
    },
  ),
),
                ],
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 40),
      ],
    ),
  ),
),
        ],
      ),

      floatingActionButton: 
  userGroup == "superadmin"
    ? FloatingActionButton(
        backgroundColor: const Color(0xFF800000),
        child: const Icon(Icons.local_offer, color: Colors.white),
        onPressed: () {
          showAddPromoPopup();
        },
      )
    : null,

    );
  }

  Widget _actionButton(MenuItem menu, BuildContext context) {
  return GestureDetector(
    onTap: () {
      if (menu.destination != null) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => menu.destination!),
        );
      }
    },
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white,
            child: Icon(
              menu.icon,
              color: const Color(0xFF800000),
              size: 28,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            menu.label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,   // 👉 ukuran teks kecil
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}
}
