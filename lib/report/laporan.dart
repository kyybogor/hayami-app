import 'package:flutter/material.dart';
import 'package:hayami_app/report/report_absen.dart';
import 'package:hayami_app/report/report_korlap.dart';
import 'package:hayami_app/report/report_perlap.dart';

class LaporanRokokPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> laporanList = [
      {
        'title': 'Laporan Penjualan Korlap',
        'page': LaporanKorlap(),
      },
      {
        'title': 'Laporan Penjualan Perlap',
        'page': LaporanPerlap(),
      },
      {
        'title': 'Laporan Absen',
        'page': LaporanAbsen(),
      },
    ];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A152A),
        title: const Text(
          'Laporan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: laporanList.length,
        itemBuilder: (context, index) {
          final item = laporanList[index];
          return Card(
            color: const Color(0xFF1E1A2E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            elevation: 6,
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              title: Text(
                item['title'],
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => item['page']),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ---------------- Halaman Detail ----------------

class LaporanKorlapPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A152A),
        title: const Text('Laporan Penjualan Korlap',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('Isi laporan penjualan Korlap di sini'),
      ),
    );
  }
}

class LaporanPerlapPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A152A),
        title: const Text('Laporan Penjualan Perlap',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('Isi laporan penjualan Perlap di sini'),
      ),
    );
  }
}

class LaporanAbsenPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A152A),
        title: const Text('Laporan Absen',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('Isi laporan absen di sini'),
      ),
    );
  }
}
