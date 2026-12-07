import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../screens/history_screen.dart';
import '../models/tiket_model.dart';

class AdminPesananScreen extends StatefulWidget {
  const AdminPesananScreen({super.key});

  @override
  State<AdminPesananScreen> createState() => _AdminPesananScreenState();
}

class _AdminPesananScreenState extends State<AdminPesananScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    await HistoryScreen.loadRiwayat();
    setState(() => _isLoading = false);
  }

  Future<void> _cancelPemesanan(int index, Pemesanan pemesanan) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
            SizedBox(width: 10),
            Text('Cancel Pemesanan', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Apakah Anda yakin ingin membatalkan pemesanan ini?'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Kode: ${pemesanan.id}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('Tiket: ${pemesanan.tiket.nama}'),
                  Text('Rute: ${pemesanan.tiket.asal} → ${pemesanan.tiket.tujuan}'),
                  Text('Tanggal: ${pemesanan.tanggal}'),
                  Text('Kursi: ${pemesanan.kursi.join(", ")}'),
                  Text('Total: Rp ${pemesanan.totalHarga}', style: const TextStyle(color: Colors.red)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info, size: 16, color: Colors.red),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pemesanan akan dihapus permanen dari riwayat!',
                      style: TextStyle(fontSize: 12, color: Colors.red),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              // Hapus dari riwayat
              HistoryScreen.riwayat.removeAt(index);
              
              // Simpan ke SharedPreferences
              final prefs = await SharedPreferences.getInstance();
              final List<String> newList = HistoryScreen.riwayat.map((p) => json.encode(p.toJson())).toList();
              await prefs.setStringList('riwayat_pemesanan', newList);
              
              Navigator.pop(context);
              _loadData(); // Refresh data
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.white, size: 20),
                      SizedBox(width: 10),
                      Text('Pemesanan berhasil dibatalkan!'),
                    ],
                  ),
                  backgroundColor: Colors.red,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Ya, Cancel'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Semua Pesanan', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Memuat data pesanan...'),
                ],
              ),
            )
          : HistoryScreen.riwayat.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 80, color: Colors.grey),
                      SizedBox(height: 10),
                      Text('Belum ada pesanan', style: TextStyle(color: Colors.grey)),
                      SizedBox(height: 8),
                      Text('Belum ada user yang melakukan pemesanan', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: HistoryScreen.riwayat.length,
                    itemBuilder: (context, index) {
                      final p = HistoryScreen.riwayat[index];
                      final isExpired = p.status == 'Cancelled';
                      return TweenAnimationBuilder(
                        duration: Duration(milliseconds: 200 + index * 50),
                        tween: Tween<double>(begin: 0, end: 1),
                        builder: (context, value, child) {
                          return Transform.translate(
                            offset: Offset(50 * (1 - value), 0),
                            child: Opacity(opacity: value, child: child),
                          );
                        },
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: isExpired ? BorderSide(color: Colors.red.shade200, width: 1) : BorderSide.none,
                          ),
                          child: ExpansionTile(
                            leading: Container(
                              width: 55,
                              height: 55,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: isExpired 
                                      ? [Colors.grey, Colors.grey.shade400]
                                      : [Colors.green, Colors.lightGreen],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  p.tiket.gambar,
                                  style: const TextStyle(fontSize: 28),
                                ),
                              ),
                            ),
                            title: Text(
                              p.tiket.nama,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                decoration: isExpired ? TextDecoration.lineThrough : null,
                                color: isExpired ? Colors.grey : null,
                              ),
                            ),
                            subtitle: Text(
                              '${p.tanggal} - Rp ${p.totalHarga}',
                              style: TextStyle(
                                color: isExpired ? Colors.grey : null,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Chip(
                                  label: Text(p.status),
                                  backgroundColor: p.status == 'Cancelled' 
                                      ? Colors.red.shade100 
                                      : Colors.green.shade100,
                                  labelStyle: TextStyle(
                                    color: p.status == 'Cancelled' ? Colors.red : Colors.green,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                if (p.status != 'Cancelled') ...[
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: const Icon(Icons.cancel_outlined, color: Colors.red, size: 22),
                                    onPressed: () => _cancelPemesanan(index, p),
                                    tooltip: 'Cancel Pesanan',
                                  ),
                                ],
                              ],
                            ),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildDetailRow('Kode Booking', p.id),
                                    _buildDetailRow('User', p.metodeBayar),
                                    _buildDetailRow('Rute', '${p.tiket.asal} → ${p.tiket.tujuan}'),
                                    _buildDetailRow('Tanggal', p.tanggal),
                                    _buildDetailRow('Kursi', p.kursi.join(', ')),
                                    _buildDetailRow('Jumlah Penumpang', p.jumlahPenumpang.toString()),
                                    _buildDetailRow('Metode Bayar', p.metodeBayar),
                                    const Divider(height: 20),
                                    _buildDetailRow('Total Harga', 'Rp ${p.totalHarga}', isTotal: true),
                                    const SizedBox(height: 12),
                                    if (p.status != 'Cancelled')
                                      SizedBox(
                                        width: double.infinity,
                                        child: OutlinedButton.icon(
                                          onPressed: () => _cancelPemesanan(index, p),
                                          icon: const Icon(Icons.cancel, size: 18),
                                          label: const Text('Cancel Pemesanan'),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: Colors.red,
                                            side: const BorderSide(color: Colors.red),
                                            padding: const EdgeInsets.symmetric(vertical: 12),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                          ),
                                        ),
                                      ),
                                    if (p.status == 'Cancelled')
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.red.shade50,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: const Row(
                                          children: [
                                            Icon(Icons.check_circle, color: Colors.red, size: 20),
                                            SizedBox(width: 10),
                                            Text(
                                              'Pesanan ini telah dibatalkan',
                                              style: TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isTotal ? Colors.black : Colors.grey.shade600,
              fontSize: 13,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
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