import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/tiket_model.dart';
import 'home_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  // ⚠️ PERBAIKAN: tambahkan static List ini
  static List<Pemesanan> riwayat = [];

  static Future<void> loadRiwayat() async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? savedList = prefs.getStringList('riwayat_pemesanan');
    
    if (savedList != null) {
      riwayat = savedList.map((item) {
        return Pemesanan.fromJson(json.decode(item));
      }).toList();
    }
  }

  static void addPemesanan(Pemesanan pemesanan) {
    riwayat.insert(0, pemesanan);
  }

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await HistoryScreen.loadRiwayat();
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _clearAllHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('riwayat_pemesanan');
    HistoryScreen.riwayat.clear();
    setState(() {});
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Riwayat berhasil dihapus')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pemesanan'),
        backgroundColor: const Color(0xFF1A237E),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
              (route) => false,
            );
          },
        ),
        actions: [
          if (HistoryScreen.riwayat.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Hapus Riwayat'),
                    content: const Text('Apakah Anda yakin ingin menghapus semua riwayat?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Batal'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _clearAllHistory();
                        },
                        child: const Text('Hapus', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : HistoryScreen.riwayat.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 80, color: Colors.grey.shade300),
                      const SizedBox(height: 10),
                      Text(
                        'Belum ada pemesanan',
                        style: TextStyle(color: Colors.grey.shade500),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (context) => const HomeScreen()),
                            (route) => false,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A237E),
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        child: const Text('Pesan Sekarang'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: HistoryScreen.riwayat.length,
                  itemBuilder: (context, index) {
                    final p = HistoryScreen.riwayat[index];
                    return _buildHistoryCard(p);
                  },
                ),
    );
  }

  Widget _buildHistoryCard(Pemesanan p) {
    Color color;
    switch (p.tiket.kategori) {
      case Kategori.pesawat: color = Colors.blue; break;
      case Kategori.kereta: color = Colors.green; break;
      case Kategori.bus: color = Colors.orange; break;
      case Kategori.hotel: color = Colors.purple; break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ExpansionTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [color, color.withOpacity(0.7)]),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(p.tiket.gambar, style: const TextStyle(fontSize: 25)),
          ),
        ),
        title: Text(p.tiket.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${p.tanggal} - Rp ${p.totalHarga}'),
        trailing: Chip(
          label: Text(p.status),
          backgroundColor: Colors.green.shade100,
          labelStyle: const TextStyle(color: Colors.green, fontSize: 11),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('Kode Booking', p.id),
                _buildDetailRow('Rute', '${p.tiket.asal} → ${p.tiket.tujuan}'),
                _buildDetailRow('Tanggal', p.tanggal),
                _buildDetailRow('Kursi', p.kursi.join(', ')),
                _buildDetailRow('Jumlah Penumpang', p.jumlahPenumpang.toString()),
                _buildDetailRow('Metode Bayar', p.metodeBayar),
                const Divider(),
                _buildDetailRow('Total Harga', 'Rp ${p.totalHarga}', isTotal: true),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (context) => const HomeScreen()),
                            (route) => false,
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: color),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Kembali'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Fitur pesan lagi akan segera hadir')),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: color,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Pesan Lagi'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
          Text(
            value,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.green : null,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}