import 'package:flutter/material.dart';
import '../models/tiket_model.dart';
import '../services/api_service.dart';
import 'admin_tiket_add_screen.dart';
import 'admin_tiket_edit_screen.dart';

class AdminTiketScreen extends StatefulWidget {
  const AdminTiketScreen({Key? key}) : super(key: key);

  @override
  State<AdminTiketScreen> createState() => _AdminTiketScreenState();
}

class _AdminTiketScreenState extends State<AdminTiketScreen> {
  List<Tiket> daftarTiket = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTiket();
  }

  Future<void> _loadTiket() async {
    setState(() => _isLoading = true);
    final data = await ApiService.getTikets();
    setState(() {
      daftarTiket = data;
      _isLoading = false;
    });
  }

  Future<void> _deleteTiket(int index) async {
    final tiket = daftarTiket[index];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Tiket'),
        content: Text('Yakin hapus tiket ${tiket.nama}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(
            onPressed: () async {
              await ApiService.deleteTiket(tiket.id);
              await _loadTiket();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tiket berhasil dihapus')),
              );
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Tiket'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTiket,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : daftarTiket.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.airplane_ticket, size: 80, color: Colors.grey),
                      SizedBox(height: 10),
                      Text('Belum ada tiket'),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: daftarTiket.length,
                  itemBuilder: (context, index) {
                    final tiket = daftarTiket[index];
                    Color color;
                    switch (tiket.kategori) {
                      case Kategori.pesawat: color = Colors.blue; break;
                      case Kategori.kereta: color = Colors.green; break;
                      case Kategori.bus: color = Colors.orange; break;
                      case Kategori.hotel: color = Colors.purple; break;
                    }
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(tiket.gambar, style: const TextStyle(fontSize: 30)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tiket.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Text('${tiket.asal} → ${tiket.tujuan}', style: const TextStyle(fontSize: 12)),
                                  Text('Rp ${tiket.harga}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.orange),
                                  onPressed: () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => AdminTiketEditScreen(tiket: tiket, index: index),
                                      ),
                                    );
                                    if (result != null && result is Tiket) {
                                      setState(() {
                                        daftarTiket[index] = result;
                                      });
                                      await _loadTiket();
                                    }
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deleteTiket(index),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AdminTiketAddScreen()),
          );
          if (result != null && result is Tiket) {
            await ApiService.addTiket(result.toJson());
            await _loadTiket();
          }
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
      ),
    );
  }
}