import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ListUser extends StatefulWidget {
  const ListUser({super.key});

  @override
  State<ListUser> createState() => _ListUserState();
}

class _ListUserState extends State<ListUser> {
  List<dynamic> userData = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUser();
  }

  Future<void> fetchUser() async {
    try {
      final response = await http.get(
        Uri.parse("https://gmpack.id/cargozy.id/sistem_update/mobile_sks/list_user.php"),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);

        setState(() {
          if (result is Map && result.containsKey("data")) {
            userData = result["data"];
          } else {
            userData = result;
          }
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Error User: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> updateStatusUser(String id, String status) async {
    try {
      final response = await http.post(
        Uri.parse("https://gmpack.id/cargozy.id/sistem_update/mobile_sks/update_status_user.php"),
        body: {
          "id": id,
          "status": status,
        },
      );

      debugPrint("RESPONSE UPDATE: ${response.body}");

      final result = jsonDecode(response.body);

      if (!mounted) return;

      if (result["status"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: status == "Y" ? Colors.green : Colors.red,
            content: Text(
              status == "Y"
                  ? "User berhasil diaktifkan"
                  : "User berhasil dinonaktifkan",
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(result["message"] ?? "Gagal update status"),
          ),
        );
        fetchUser();
      }
    } catch (e) {
      debugPrint("Error Update Status: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text("Error update status: $e"),
        ),
      );

      fetchUser();
    }
  }

  Future<void> addUser(String idUser, String namaSales, String password) async {
  try {
    final response = await http.post(
      Uri.parse("https://gmpack.id/cargozy.id/sistem_update/mobile_sks/add_user.php"),
      body: {
        "id_user": idUser,
        "nm_user": namaSales,
        "password": password,
      },
    );

    debugPrint("RESPONSE ADD USER: ${response.body}");

    final result = jsonDecode(response.body);

    if (!mounted) return;

    if (result["status"] == true) {
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("User berhasil ditambahkan"),
        ),
      );

      fetchUser();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(result["message"] ?? "Gagal tambah user"),
        ),
      );
    }
  } catch (e) {
    debugPrint("Error Add User: $e");

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red,
        content: Text("Error tambah user: $e"),
      ),
    );
  }
}
void showAddUserPopup() {
  final idUserController = TextEditingController();
  final namaSalesController = TextEditingController();
  final passwordController = TextEditingController();

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Tambah User",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF800000),
                ),
              ),

              const SizedBox(height: 18),

              TextField(
                controller: idUserController,
                decoration: InputDecoration(
                  labelText: "ID User",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: namaSalesController,
                decoration: InputDecoration(
                  labelText: "Nama Sales",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text("Batal"),
                  ),

                  const SizedBox(width: 8),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF800000),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      if (idUserController.text.isEmpty ||
                          namaSalesController.text.isEmpty ||
                          passwordController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: Colors.red,
                            content: Text("Semua input wajib diisi"),
                          ),
                        );
                        return;
                      }

                      addUser(
                        idUserController.text,
                        namaSalesController.text,
                        passwordController.text,
                      );
                    },
                    child: const Text("Simpan"),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "List User",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF800000),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchUser,
              child: ListView.builder(
                itemCount: userData.length,
                itemBuilder: (context, index) {
                  final item = userData[index];
                  final bool aktif = item["status"] == "Y";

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
                          item["id_user"] ?? "",
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          "Grup: ${item["grup"] ?? "-"}",
                          style: const TextStyle(color: Colors.black87),
                        ),
                        trailing: Switch.adaptive(
  value: aktif,

  activeColor: Colors.white,
  activeTrackColor: const Color(0xFF4CAF50),

  inactiveThumbColor: Colors.white,
  inactiveTrackColor: Colors.grey.shade300,

  onChanged: (value) async {
    final newStatus = value ? "Y" : "N";

    setState(() {
      userData[index]["status"] = newStatus;
    });

    await updateStatusUser(
      item["id"].toString(),
      newStatus,
    );
  },
),
                      ),
                    ),
                  );
                },
              ),
            ),
            floatingActionButton: FloatingActionButton(
  backgroundColor: const Color(0xFF800000),
  onPressed: showAddUserPopup,
  child: const Icon(Icons.add, color: Colors.white),
),
    );
  }
}