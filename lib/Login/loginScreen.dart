import 'package:flutter/material.dart';
import 'package:hayami_app/Dashboard/dashboardsks.dart';
import 'package:hayami_app/Login/forget.dart';
import 'package:hayami_app/api/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

void _login() async {
  final username = _usernameController.text.trim();
  final password = _passwordController.text.trim();

  if (username.isEmpty || password.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Username dan password wajib diisi.")),
    );
    return;
  }

  setState(() => _isLoading = true);

  final response = await ApiService.loginUser(username, password);

  setState(() => _isLoading = false);

  if (response['status'] == 'success') {
    final prefs = await SharedPreferences.getInstance();
    final data = response['data'];

    if (data != null) {
      final idUser = data['id_user'];
      final grup   = data['grup'];         // ← ambil nilai grup
      final nmUser = data['nm_user'];
      final cabang = data['id_cabang'];
      final fUser  = data['f_user'];

      if (idUser != null) {
        await prefs.setString('id_user', idUser.toString());
      }

      if (grup != null) {
        await prefs.setString('grup', grup.toString());
      }

      if (nmUser != null) {
        await prefs.setString('nm_user', nmUser.toString());
      }

      if (cabang != null) {
        await prefs.setString('id_cabang', cabang.toString());
      }

      if (fUser != null) {
        await prefs.setString('f_user', fUser.toString());
      }
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const DashboardScreenSks()),
    );
  } else {
    String message = response['message'] ?? 'Login gagal.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
  width: double.infinity,
  padding: const EdgeInsets.only(top: 60, bottom: 40),
  decoration: const BoxDecoration(
    gradient: LinearGradient(
      colors: [
        Color(0xFF800000), // maroon gelap
        Color(0xFF000000), // hitam
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: BorderRadius.only(
      bottomLeft: Radius.circular(50),
    ),
  ),
  child: Center(
    child: Image.asset(
      'assets/image/sks.png', // path logo kamu
      width: 180,   // logo lebih besar
      height: 180,
      fit: BoxFit.contain,
    ),
  ),
),

              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    TextField(
                      controller: _usernameController,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.account_circle_outlined),
                        labelText: 'Username',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.lock_outline),
                        labelText: 'Password',
                        suffixIcon: IconButton(
                          icon: Icon(_obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF000000),
                            Color(0xFF800000),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _login,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text(
                                "MASUK",
                                style: TextStyle(color: Colors.white),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
