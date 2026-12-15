import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hayami_app/report/detail_absen.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class LaporanAbsen extends StatefulWidget {
  @override
  State<LaporanAbsen> createState() => _LaporanAbsenState();
}

class _LaporanAbsenState extends State<LaporanAbsen> {
  DateTime? selectedDate;
  String? selectedKorlap;
  late Future<List<dynamic>> futureGudangKorlap;

  @override
  void initState() {
    super.initState();
    futureGudangKorlap = fetchGudangKorlap();
  }

  // Ambil daftar gudang korlap
  Future<List<dynamic>> fetchGudangKorlap() async {
    final response = await http.get(
      Uri.parse('https://meroketbossku.com/sistem/mobile/gudang.php'),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data.where((d) {
        final id = d['id_cabang']?.toString().toLowerCase().trim() ?? '';
        return id.contains('gudang-korlap');
      }).toList();
    } else {
      throw Exception('Gagal mengambil daftar gudang');
    }
  }

// Ambil data absen dan filter sesuai tanggal + cabang korlap
Future<List<dynamic>> fetchData() async {
  final url = Uri.http("meroketbossku.com", "/sistem/mobile/absen.php");
  final response = await http.get(url);

  if (response.statusCode != 200) {
    throw Exception("Gagal ambil data (${response.statusCode})");
  }

  final data = json.decode(response.body);
  final List<dynamic> items = data is List ? data : [data];

  final filterDate = selectedDate ?? DateTime.now();

  // --- STEP 1: Normalisasi data ---
  final cleaned = items.map((rawItem) {
    final Map<String, dynamic> item = Map<String, dynamic>.from(rawItem);
    final tglMasuk = DateTime.tryParse(item["absen_masuk"] ?? "");

    if (tglMasuk == null) {
      item["absen_hari_ini"] = false;
      return item;
    }

    final samaHari = tglMasuk.year == filterDate.year &&
        tglMasuk.month == filterDate.month &&
        tglMasuk.day == filterDate.day;

    item["absen_hari_ini"] = samaHari;
    return item;
  }).toList();

  // --- STEP 2: Hapus "Belum absen" kalau sudah ada "sudah absen" ---
  // KEY = id_cabang
  final Map<String, Map<String, dynamic>> unique = {};

  for (var item in cleaned) {
    final id = (item["id_cabang"] ?? "").toString();

    // Jika belum ada data: langsung masuk
    if (!unique.containsKey(id)) {
      unique[id] = item;
      continue;
    }

    final existing = unique[id]!;
    final sudah = existing["absen_hari_ini"] == true &&
        existing["absen_masuk"] != null &&
        existing["absen_masuk"].toString().isNotEmpty;

    final currentSudah = item["absen_hari_ini"] == true &&
        item["absen_masuk"] != null &&
        item["absen_masuk"].toString().isNotEmpty;

    // Jika record baru adalah "sudah absen" → timpa record lama
    if (currentSudah && !sudah) {
      unique[id] = item;
    }
  }

  // --- STEP 3: Filter sesuai dropdown korlap (tanpa diubah) ---
  return unique.values.where((item) {
    if (selectedKorlap == null || selectedKorlap!.isEmpty) return true;

    final cabangKorlap =
        (item['cabang_korlap'] ?? '').toString().toLowerCase().trim();
    final selected = selectedKorlap!.toLowerCase().trim();

    return selected.contains(cabangKorlap);
  }).toList();
}

  Future<void> pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  bool sudahAbsen(Map<String, dynamic> item) {
    return item["absen_hari_ini"] == true &&
        item["absen_masuk"] != null &&
        item["absen_masuk"].toString().isNotEmpty;
  }

  String formatTerlambat(String? terlambat) {
    if (terlambat == null || terlambat.isEmpty || terlambat == "00:00:00") {
      return "Tepat waktu";
    }

    final parts = terlambat.split(":");
    final jam = int.parse(parts[0]);
    final menit = int.parse(parts[1]);
    final detik = int.parse(parts[2]);

    List<String> bagian = [];
    if (jam > 0) bagian.add("$jam jam");
    if (menit > 0) bagian.add("$menit menit");
    if (detik > 0) bagian.add("$detik detik");

    return "Telat ${bagian.join(" ")}";
  }

@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: Colors.grey[100],
    appBar: AppBar(
      backgroundColor: const Color(0xFF1A152A),
      title: const Text(
        "Laporan Absen",
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      centerTitle: true,
      elevation: 4,
      iconTheme: const IconThemeData(color: Colors.white),
    ),
    body: Column(
      children: [
        // TOMBOL PILIH TANGGAL
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.calendar_month, color: Colors.white),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E1A2E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 4,
              ),
              onPressed: pilihTanggal,
              label: Text(
                selectedDate == null
                    ? "Pilih Tanggal"
                    : DateFormat("yyyy-MM-dd").format(selectedDate!),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),

        // PILIH GUDANG KORLAP (VERSI BAGUS)
        FutureBuilder<List<dynamic>>(
          future: futureGudangKorlap,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final list = snapshot.data!;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                color: const Color(0xFF1E1A2E),
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: SizedBox(
  width: double.infinity,
  child: DropdownButtonFormField<String>(
    isExpanded: true,
    dropdownColor: const Color(0xFF1E1A2E),
    decoration: const InputDecoration(
      border: InputBorder.none,
      prefixIcon: Icon(Icons.warehouse, color: Colors.white70),
      labelText: "Pilih Gudang Korlap",
      labelStyle: TextStyle(color: Colors.white70),
      contentPadding: EdgeInsets.symmetric(horizontal: 8),
    ),
    value: selectedKorlap,
    icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
    style: const TextStyle(color: Colors.white, fontSize: 14),
    items: list.map<DropdownMenuItem<String>>((g) {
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
        selectedKorlap = value;
      });
    },
  ),
),
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 10),

        // LIST ABSEN
        Expanded(
  child: FutureBuilder<List<dynamic>>(
    future: Future.wait([
      fetchData(),          // data absen
      futureGudangKorlap,   // data gudang korlap
    ]),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      } else if (snapshot.hasError) {
        return Center(child: Text("Error: ${snapshot.error}"));
      } else if (!snapshot.hasData) {
        return const Center(child: Text("Tidak ada data"));
      }

      final data = snapshot.data![0];       // hasil fetchData()
      final gudangList = snapshot.data![1]; // hasil gudang korlap API

final Map<String, dynamic> gudangMap = {
  for (var g in gudangList)
    g['id_cabang'].toString().toLowerCase().trim() : g
};


final grouped = <String, List<dynamic>>{};

for (var item in data) {
final korlapId = (item["cabang_korlap"] ?? "lainnya").toString().toLowerCase().trim();

final g = gudangMap[korlapId];

final header = g != null ? g['id_cabang'] : korlapId;

  if (!grouped.containsKey(header)) grouped[header] = [];

  grouped[header]!.add(item);
}

      return ListView(
        padding: const EdgeInsets.all(8),
        children: grouped.entries.map((entry) {
          final header = entry.key;
          final items = entry.value;
          final total = items.length;
          final hadir = items.where((i) => sudahAbsen(i)).length;
          final belum = total - hadir;


          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Card(
                color: const Color(0xFF1A152A),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Text(
                    header.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 6),

              ...items.map((item) {
                final isAbsen = sudahAbsen(item);
                final labelTelat = formatTerlambat(item["terlambat"]);

                return Align(
                  alignment: Alignment.center,
                  child: InkWell(
                    onTap: isAbsen
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailAbsen(item: item),
                              ),
                            );
                          }
                        : null,
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.95,
                      child: Card(
                        color: isAbsen
                            ? const Color(0xFF1E1A2E)
                            : const Color(0xFF800000),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        elevation: 4,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
  (item["id_cabang"] ?? "-").toString().split(" - ").last,
  style: const TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.bold,
    fontSize: 14,
  ),
),
                                  ),
                                  if (isAbsen)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: item["terlambat"] == "00:00:00"
                                            ? Colors.green
                                            : Colors.orange,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        labelTelat,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                ],
                              ),

                              const SizedBox(height: 2),

                              if (isAbsen)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        "Masuk: ${item["absen_masuk"] ?? "-"}",
                                        style: const TextStyle(color: Colors.white, fontSize: 12),
                                      ),
                                    ),
                                    Text(
                                      item["cabang_korlap"] ?? "",
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),

                              if (isAbsen)
                                Text(
                                  "Keluar: ${item["absen_keluar"] ?? "-"}",
                                  style: const TextStyle(color: Colors.white, fontSize: 12),
                                )
                              else
                                const Text(
                                  "Belum absen",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
              Padding(
  padding: const EdgeInsets.symmetric(vertical: 6),
  child: Card(
    color: const Color(0xFF1A152A),
    elevation: 3,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Total: $total",
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          Text(
            "Hadir: $hadir",
            style: const TextStyle(color: Colors.greenAccent, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          Text(
            "Belum: $belum",
            style: const TextStyle(color: Colors.orangeAccent, fontSize: 13, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ),
  ),
),
            ],
          );
        }).toList(),
      );
    },
  ),
),
      ],
    ),
  );
}
}
