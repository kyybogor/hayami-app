import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hayami_app/listsalesorder/detail_list.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ListOrderPage extends StatefulWidget {
  const ListOrderPage({super.key});

  @override
  State<ListOrderPage> createState() => _ListOrderPageState();
}

class _ListOrderPageState extends State<ListOrderPage> {
  List<dynamic> sohoData = [];
  List<dynamic> userList = [];
  String? idUser;
  String? selectedUser;

  DateTime? startDate;
  DateTime? endDate;

  double totalOmset = 0; // variabel untuk total

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    idUser = prefs.getString('id_user') ?? "";

    if (idUser == "superadmin" || idUser == "satu lagi") {
      await fetchUserList();
    }
    fetchSoho();
  }

  Future<void> fetchUserList() async {
    final response = await http.get(
      Uri.parse("https://gmpack.id/cargozy.id/sistem_update/mobile_sks/user.php"),
    );
    if (response.statusCode == 200) {
      setState(() {
        userList = jsonDecode(response.body);
        if (userList.isNotEmpty) {
          selectedUser = userList[0]['id_user'];
        }
      });
    }
  }

  Future<void> fetchSoho() async {
    final response = await http.get(
      Uri.parse("https://gmpack.id/cargozy.id/sistem_update/mobile_sks/list_sales_order.php"),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      List<dynamic> filtered = [];

      // filter berdasarkan user
      if (idUser == "superadmin" || idUser == "supergudang") {
        if (selectedUser != null) {
          filtered = data.where((e) => e['F_USER'] == selectedUser).toList();
        } else {
          filtered = data;
        }
      } else {
        filtered = data.where((e) => e['F_USER'] == idUser).toList();
      }

      // filter berdasarkan tanggal
      if (startDate != null && endDate != null) {
        filtered = filtered.where((e) {
          final date = DateTime.tryParse(e['F_DATE']);
          if (date == null) return false;
          return date.isAfter(startDate!.subtract(const Duration(days: 1))) &&
                 date.isBefore(endDate!.add(const Duration(days: 1)));
        }).toList();
      }

      // hitung total transaksi
      double total = 0;
      for (var item in filtered) {
        final nilai = double.tryParse(item['F_TTLNET'].toString()) ?? 0;
        total += nilai;
      }

      setState(() {
        sohoData = filtered;
        totalOmset = total;
      });
    }
  }

  // format angka ribuan
  String formatAngka(String angka) {
    final number = double.tryParse(angka) ?? 0;
    return NumberFormat.decimalPattern('id').format(number);
  }

  String formatAngkaDouble(double angka) {
    return NumberFormat.decimalPattern('id').format(angka);
  }

  // widget pilih tanggal
  Widget dateFilterWidget() {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: startDate ?? DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                setState(() => startDate = picked);
                fetchSoho();
              }
            },
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: "Dari Tanggal",
                border: OutlineInputBorder(),
              ),
              child: Text(
                startDate != null
                    ? DateFormat("yyyy-MM-dd").format(startDate!)
                    : "Pilih tanggal",
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: endDate ?? DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                setState(() => endDate = picked);
                fetchSoho();
              }
            },
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: "Sampai Tanggal",
                border: OutlineInputBorder(),
              ),
              child: Text(
                endDate != null
                    ? DateFormat("yyyy-MM-dd").format(endDate!)
                    : "Pilih tanggal",
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "List Sales Order",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF800000),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: dateFilterWidget(),
          ),
          if (idUser == "superadmin" || idUser == "supergudang")
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: DropdownButtonFormField<String>(
                value: selectedUser,
                decoration: const InputDecoration(
                  labelText: "Pilih User",
                  border: OutlineInputBorder(),
                ),
                items: userList.map<DropdownMenuItem<String>>((user) {
                  return DropdownMenuItem<String>(
                    value: user['id_user'],
                    child: Text(user['id_user']),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedUser = value;
                  });
                  fetchSoho();
                },
              ),
            ),
          // Card Omset Total
          if (sohoData.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF800000), Color(0xFF000000)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Total Omset",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        formatAngkaDouble(totalOmset),
                        style: const TextStyle(
                          color: Colors.yellowAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(
            child: ListView.builder(
              itemCount: sohoData.length,
              itemBuilder: (context, index) {
                final item = sohoData[index];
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
        "${item['F_SONO']} - ${item['F_CUSNAME']}",
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        "Tanggal: ${item['F_DATE']}\nUser: ${item['F_USER']}",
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
  "Rp ${formatAngka(item['F_TTLNET'])}",
  style: const TextStyle(
    color: Colors.black,
    fontWeight: FontWeight.bold,
  ),
),
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailListPage(detailData: item['DETAIL']),
          ),
        );
      },
    ),
  ),
);
              },
            ),
          ),
        ],
      ),
    );
  }
}
