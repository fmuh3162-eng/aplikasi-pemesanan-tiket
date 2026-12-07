import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/tiket_model.dart';
import 'payment_screen.dart';

class SeatScreen extends StatefulWidget {
  final Tiket tiket;
  final DateTime tanggal;
  final int jumlahPenumpang;

  const SeatScreen({
    Key? key,
    required this.tiket,
    required this.tanggal,
    required this.jumlahPenumpang,
  }) : super(key: key);

  @override
  State<SeatScreen> createState() => _SeatScreenState();
}

class _SeatScreenState extends State<SeatScreen> {
  static const String baseUrl = 'http://10.0.2.2/travelhub'; // Sesuaikan URL API
  List<String> selectedSeats = [];
  List<String> bookedSeats = [];
  bool isLoadingBooked = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchBookedSeats();
  }

  String _formatTanggal(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  Future<void> _fetchBookedSeats() async {
    setState(() {
      isLoadingBooked = true;
      errorMessage = null;
    });

    try {
      final tanggalStr = _formatTanggal(widget.tanggal);
      final uri = Uri.parse(
        '$baseUrl/pesanan.php?booked=1&tiket_id=${widget.tiket.id}&tanggal=$tanggalStr',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final parsedSeats = _extractSeats(decoded);

        setState(() {
          bookedSeats = parsedSeats;
          selectedSeats.removeWhere((seat) => bookedSeats.contains(seat));
          isLoadingBooked = false;
        });
      } else {
        setState(() {
          errorMessage = 'Gagal memuat kursi terisi (${response.statusCode})';
          isLoadingBooked = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Tidak dapat terhubung ke server kursi terisi';
        isLoadingBooked = false;
      });
    }
  }

  List<String> _extractSeats(dynamic decoded) {
    final List<String> result = [];

    void collect(dynamic item) {
      if (item == null) return;
      if (item is String) {
        for (final part in item.split(',')) {
          final clean = part.trim().toUpperCase();
          if (clean.isNotEmpty) result.add(clean);
        }
      } else if (item is List) {
        for (final element in item) {
          collect(element);
        }
      } else if (item is Map) {
        if (item.containsKey('booked_seats')) collect(item['booked_seats']);
        if (item.containsKey('kursi')) collect(item['kursi']);
        if (item.containsKey('seat')) collect(item['seat']);
        if (item.containsKey('data')) collect(item['data']);
      }
    }

    collect(decoded);
    return result.toSet().toList();
  }

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (widget.tiket.kategori) {
      case Kategori.pesawat:
        color = Colors.blue;
        break;
      case Kategori.kereta:
        color = Colors.green;
        break;
      case Kategori.bus:
        color = Colors.orange;
        break;
      default:
        color = Colors.blue;
    }

    int totalHarga = selectedSeats.length * widget.tiket.harga;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Kursi'),
        backgroundColor: color,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchBookedSeats,
            tooltip: 'Muat ulang kursi',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: color.withOpacity(0.1),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(widget.tiket.nama),
                Text(widget.tiket.asal),
                Text(widget.tiket.tujuan),
              ],
            ),
          ),
          if (errorMessage != null)
            Container(
              width: double.infinity,
              color: Colors.red.shade50,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                errorMessage!,
                style: TextStyle(color: Colors.red.shade800, fontSize: 12),
              ),
            ),
          Expanded(
            child: isLoadingBooked
                ? const Center(child: CircularProgressIndicator())
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 6,
                      childAspectRatio: 1,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: 30,
                    itemBuilder: (context, index) {
                      int baris = index ~/ 6;
                      int nomor = index % 6;
                      String seatCode =
                          '${String.fromCharCode(65 + baris)}${nomor + 1}';
                      bool isBooked = bookedSeats.contains(seatCode);
                      bool isSelected = selectedSeats.contains(seatCode);

                      return GestureDetector(
                        onTap: isBooked
                            ? null
                            : () {
                                setState(() {
                                  if (isSelected) {
                                    selectedSeats.remove(seatCode);
                                  } else if (selectedSeats.length <
                                      widget.jumlahPenumpang) {
                                    selectedSeats.add(seatCode);
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Pilih maksimal ${widget.jumlahPenumpang} kursi',
                                        ),
                                      ),
                                    );
                                  }
                                });
                              },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isBooked
                                ? Colors.grey
                                : isSelected
                                    ? Colors.green
                                    : color,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Center(
                            child: Text(
                              seatCode,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade300,
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total Harga'),
                    Text(
                      'Rp $totalHarga',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    if (selectedSeats.isNotEmpty)
                      Text(
                        'Kursi: ${selectedSeats.join(", ")}',
                        style: const TextStyle(fontSize: 12),
                      ),
                  ],
                ),
                ElevatedButton(
                  onPressed: selectedSeats.isEmpty
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PaymentScreen(
                                tiket: widget.tiket,
                                tanggal: widget.tanggal,
                                kursi: selectedSeats,
                                totalHarga: totalHarga,
                              ),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('LANJUTKAN'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}