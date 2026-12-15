import 'package:flutter/material.dart';
import 'package:hayami_app/Login/loginrokok.dart';
import 'package:hayami_app/barangkeluarbaru/barang_keluar_rokok.dart';
import 'package:hayami_app/barangmasukbaru/barang_masuk_rokok.dart';
import 'package:hayami_app/report/laporan.dart';
import 'package:hayami_app/report/report_inbound.dart';
import 'package:hayami_app/report/report_outbound.dart';
import 'package:hayami_app/report/report_product.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

Future<List<dynamic>> fetchData() async {
  final response = await http.get(Uri.parse('https://meroketbossku.com/sistem/mobile/total_amount.php'));
  if (response.statusCode == 200) {
    return json.decode(response.body);
  } else {
    throw Exception('Gagal mengambil data');
  }
}

Future<List<dynamic>> fetchDataKorlap() async {
  final response = await http.get(Uri.parse('https://meroketbossku.com/sistem/mobile/total_amount_korlap.php'));
  if (response.statusCode == 200) {
    return json.decode(response.body);
  } else {
    throw Exception('Gagal mengambil data korlap');
  }
}

Future<int> fetchPendingBarangMasukCount() async {
  final response = await http.get(Uri.parse('https://meroketbossku.com/sistem/mobile/barang_masuk_rokok.php'));
  if (response.statusCode == 200) {
    final List data = json.decode(response.body);
    final pending = data.where((item) => item['status'] == 'w').length;
    return pending;
  } else {
    throw Exception('Gagal mengambil data barang masuk');
  }
}

Future<int> fetchPendingBarangKeluarCount() async {
  final response = await http.get(Uri.parse('https://meroketbossku.com/sistem/mobile/barang_keluar_rokok.php'));
  if (response.statusCode == 200) {
    final List data = json.decode(response.body);
    final pending = data.where((item) => item['status_tr'] == 'w').length;
    return pending;
  } else {
    throw Exception('Gagal mengambil data barang keluar');
  }
}

Future<List<dynamic>> fetchGudangKorlap() async {
  final response = await http.get(
    Uri.parse('https://meroketbossku.com/sistem/mobile/gudang.php'),
  );
  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    // Normalisasi string biar semua huruf kecil dan hapus spasi
    return data.where((d) {
      final id = d['id_cabang']?.toString().toLowerCase().trim() ?? '';
      return id.contains('gudang-korlap'); // lebih spesifik
    }).toList();
  } else {
    throw Exception('Gagal mengambil daftar gudang');
  }
}


String formatRupiah(String angka) {
  final number = double.tryParse(angka) ?? 0;
  final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  return formatter.format(number);
}

void main() {
  runApp(const MyApp());
}

class MenuItem {
  final IconData icon;
  final String label;
  final Widget? destination;
  final bool isMore;

  MenuItem({
    required this.icon,
    required this.label,
    this.destination,
    this.isMore = false,
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dashboard',
      theme: ThemeData.dark(),
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  DateTime? startDate;
  DateTime? endDate;
  String? selectedGudangKorlap;
  late Future<List<dynamic>> futureData;
  late Future<List<dynamic>> futureGudang;
  late Future<List<dynamic>> futureDataKorlap;
  int pendingCount = 0;
  int pendingKeluarCount = 0;
  static final List<MenuItem> mainMenuItems = [
    MenuItem(icon: Icons.inventory, label: "Barang Masuk", destination: BarangMasukRokok()),
    MenuItem(icon: Icons.local_shipping, label: "Barang Keluar", destination: BarangKeluarRokok()),
    MenuItem(icon: Icons.storage, label: "Stock", destination: ProductRokokPage()),
    MenuItem(icon: Icons.history, label: "Laporan Masuk", destination: ReportInbound()),
    MenuItem(icon: Icons.assignment, label: "Laporan Keluar", destination: ReportOutbound()),
    MenuItem(icon: Icons.calendar_today, label: "Laporan", destination: LaporanRokokPage()),
  ];

  @override
  void initState() {
    super.initState();
    futureData = fetchData();
    futureDataKorlap = fetchDataKorlap();
    futureGudang = fetchGudangKorlap();
    fetchPendingCount();
    final today = DateTime.now();
    startDate = DateTime(today.year, today.month, today.day);
    endDate = DateTime(today.year, today.month, today.day);
  }

void fetchPendingCount() async {
  try {
    final masukCount = await fetchPendingBarangMasukCount();
    final keluarCount = await fetchPendingBarangKeluarCount();
    setState(() {
      pendingCount = masukCount;
      pendingKeluarCount = keluarCount;
    });
  } catch (e) {
    debugPrint('Error ambil pending count: $e');
  }
}

bool isWithinRange(String? dateString) {
  if (dateString == null || dateString.isEmpty) return false;

  try {
    final parsed = DateTime.parse(dateString);
    final date = DateTime(parsed.year, parsed.month, parsed.day);

    final start = DateTime(startDate!.year, startDate!.month, startDate!.day);
    final end = DateTime(endDate!.year, endDate!.month, endDate!.day);

    return (date.isAtSameMomentAs(start) || date.isAfter(start)) &&
           (date.isAtSameMomentAs(end) || date.isBefore(end));
  } catch (e) {
    debugPrint('Tanggal tidak valid: $dateString');
    return false;
  }
}

Future<void> _refreshData() async {
  setState(() {
    futureData = fetchData();
    futureDataKorlap = fetchDataKorlap();
    futureGudang = fetchGudangKorlap();
  });
  fetchPendingCount();
}

  @override
  Widget build(BuildContext context) {
    final firstRowMenus = mainMenuItems.sublist(0, 3);
    final secondRowMenus = mainMenuItems.sublist(3);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
  elevation: 0,
  backgroundColor: Colors.white,
  centerTitle: true,
  title: const Text(
    "Dashboard",
    style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
  ),
  actions: [
    IconButton(
      icon: const Icon(Icons.logout, color: Colors.redAccent),
      onPressed: () {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E0B3B),
              title: const Text("Konfirmasi", style: TextStyle(color: Colors.white)),
              content: const Text("Apakah Anda yakin ingin keluar?", style: TextStyle(color: Colors.white)),
              actions: [
                TextButton(
                  child: const Text("Batal", style: TextStyle(color: Colors.white)),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                TextButton(
                  child: const Text("Keluar", style: TextStyle(color: Colors.redAccent)),
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => LoginPageRokok()),
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    ),
  ],
),

      body: RefreshIndicator(
  onRefresh: _refreshData,
  child: SingleChildScrollView(
    physics: const AlwaysScrollableScrollPhysics(),
    child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1A0E2E),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: firstRowMenus
                        .map((menu) => Expanded(child: _actionButton(menu, context)))
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: secondRowMenus
                        .map((menu) => Expanded(child: _actionButton(menu, context)))
                        .toList(),
                  ),
                ],
              ),
            ),

            // Filter Tanggal dan Gudang Korlap
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
  final picked = await showDatePicker(
    context: context,
    initialDate: startDate ?? DateTime.now(),
    firstDate: DateTime(2023),
    lastDate: DateTime(2100),
  );
  if (picked != null) {
    setState(() {
      startDate = picked;
    });
  }
},
                          child: Text(startDate == null
                              ? 'Dari Tanggal'
                              : _dateFormat.format(startDate!)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
  child: ElevatedButton(
    onPressed: () async {
      final picked = await showDatePicker(
        context: context,
        initialDate: endDate ?? DateTime.now(),
        firstDate: DateTime(2023),
        lastDate: DateTime(2100),
      );
      if (picked != null) {
        setState(() {
          endDate = picked; // diganti ke endDate
        });
      }
    },
    child: Text(endDate == null
        ? 'Sampai Tanggal'
        : _dateFormat.format(endDate!)),
  ),
),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),

            const SizedBox(height: 10),

            FutureBuilder<List<dynamic>>(
              future: futureData,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Gagal memuat data: ${snapshot.error}'));
                }

                final data = snapshot.data ?? [];

                // Filter tanggal saja (tidak termasuk gudang)
final filteredData = data.where((d) {
  final tglSo = d['tgl_so']?.toString() ?? '';
  return isWithinRange(tglSo);
}).toList();


final perlapData = filteredData.where((d) {
  final idCabang = d['id_cabang']?.toString() ?? '';
  final cabangKorlap = d['cabang_korlap']?.toString() ?? '';
  final isPerlap = idCabang.contains('perlap');
final matchKorlap = selectedGudangKorlap == null
    ? true
    : (selectedGudangKorlap ?? '').toLowerCase().trim().startsWith((cabangKorlap ?? '').toLowerCase().trim());
  return isPerlap && matchKorlap;
}).toList();

                // Gabungkan Korlap dengan jumlah total
                final korlapMap = <String, Map<String, int>>{};
for (var d in filteredData.where((d) => d['id_cabang'].toString().contains('korlap'))) {
  final id = d['id_cabang'] ?? '';
  final total = int.tryParse(d['net_total'] ?? '0') ?? 0;
  final qty = int.tryParse(d['total_qty']?.toString() ?? '0') ?? 0;

  if (!korlapMap.containsKey(id)) {
    korlapMap[id] = {'total': 0, 'qty': 0};
  }

  korlapMap[id]!['total'] = korlapMap[id]!['total']! + total;
  korlapMap[id]!['qty'] = korlapMap[id]!['qty']! + qty;
}

                final totalPerlap = perlapData.fold<int>(0, (sum, d) => sum + int.tryParse(d['net_total'] ?? '0')!);

                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Card(
                        color: const Color(0xFF1E0B3B),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          title: const Text('Total Penjualan Harian', style: TextStyle(color: Colors.white)),
                          subtitle: Text(
                            formatRupiah(totalPerlap.toString()),
                            style: const TextStyle(color: Colors.greenAccent, fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      const Text('Detail Korlap', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
const SizedBox(height: 8),

FutureBuilder<List<dynamic>>(
  future: futureDataKorlap,
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    } else if (snapshot.hasError) {
      return Center(child: Text('Gagal memuat data korlap: ${snapshot.error}'));
    }

    final dataKorlap = (snapshot.data ?? []).where((item) {
  final tglSo = item['tgl_so']?.toString() ?? '';
  return isWithinRange(tglSo);
}).toList();

    return GridView.builder(
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    childAspectRatio: 1.5,
    crossAxisSpacing: 9,
    mainAxisSpacing: 7,
  ),
  itemCount: dataKorlap.length,
  itemBuilder: (context, index) {
    final item = dataKorlap[index];
    final idCabang = item['id_cabang'] ?? '';
    final total = item['net_total'] ?? 0;
    final qty = item['total_qty'] ?? 0;

    return Card(
      color: const Color(0xFF1A0E2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              idCabang,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14, // teks lebih besar
              ),
              softWrap: true, // biar bisa turun ke baris baru
              maxLines: 2, // batasi maksimal 2 baris
              textAlign: TextAlign.center, // biar rata tengah
            ),
            const SizedBox(height: 4),
            Text('Qty: $qty', style: const TextStyle(color: Colors.white)),
            Text(formatRupiah(total.toString()), style: const TextStyle(color: Colors.greenAccent)),
          ],
        ),
      ),
    );
  },
);
  },
),
                      const SizedBox(height: 5),
                      // Dropdown Gudang Korlap dipindah ke sini
FutureBuilder<List<dynamic>>(
  future: futureGudang,
  builder: (context, snapshot) {
    if (!snapshot.hasData) {
      return const Center(child: CircularProgressIndicator());
    }
    final gudangList = snapshot.data!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
  children: [
    Expanded(
      child: DropdownButtonFormField<String>(
        isExpanded: true,
        decoration: const InputDecoration(
          border: OutlineInputBorder(),
          labelText: 'Pilih Gudang Korlap',
        ),
        value: selectedGudangKorlap,
        items: gudangList.map<DropdownMenuItem<String>>((g) {
          return DropdownMenuItem<String>(
            value: g['id_cabang'],
            child: Text(
              g['id_cabang'],
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            selectedGudangKorlap = value;
          });
        },
      ),
    ),
  ],
),
    );
  },
),

                      const Text('Detail Perlap', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 8),
                      Column(
  children: perlapData.map((item) {
    final idCabang = item['id_cabang'] ?? '';
    final total = item['net_total'] ?? '0';
    final qty = item['total_qty']?.toString() ?? '0';

    return Card(
      color: const Color(0xFF1A0E2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Kiri: ID dan Qty
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(idCabang, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Qty: $qty', style: const TextStyle(color: Colors.white)),
              ],
            ),
            // Kanan: Label Net Total
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.greenAccent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                formatRupiah(total),
                style: const TextStyle(
                  color: Colors.greenAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 9,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }).toList(),
),

                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    ),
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
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              CircleAvatar(
                backgroundColor: Colors.white,
                radius: 24,
                child: Icon(menu.icon, color: const Color(0xFF391963), size: 28),
              ),
              // Notif Barang Masuk
              if (menu.label == "Barang Masuk" && pendingCount > 0)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                    child: Text(
                      pendingCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              // Notif Barang Keluar
              if (menu.label == "Barang Keluar" && pendingKeluarCount > 0)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                    child: Text(
                      pendingKeluarCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            menu.label,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
}
