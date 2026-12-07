import 'package:flutter/material.dart';
import '../models/tiket_model.dart';
import 'seat_screen.dart';

class DetailScreen extends StatefulWidget {
  final Tiket tiket;
  const DetailScreen({Key? key, required this.tiket}) : super(key: key);

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  DateTime selectedDate = DateTime.now();
  int jumlahPenumpang = 1;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2027),
    );
    if (picked != null && picked != selectedDate) {
      setState(() => selectedDate = picked);
    }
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
      case Kategori.hotel:
        color = Colors.purple;
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tiket.nama),
        backgroundColor: color,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [color, color.withOpacity(0.7)]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Text(widget.tiket.gambar, style: const TextStyle(fontSize: 50)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(widget.tiket.nama, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _buildInfoRow(Icons.flight_takeoff, 'Dari', widget.tiket.asal, color),
            _buildInfoRow(Icons.flight, 'Tujuan', widget.tiket.tujuan, color),
            if (widget.tiket.kelas != null) _buildInfoRow(Icons.class_, 'Kelas', widget.tiket.kelas!, color),
            _buildInfoRow(Icons.attach_money, 'Harga', 'Rp ${widget.tiket.harga}', color),
            const Divider(height: 30),
            _buildDatePicker(color),
            _buildPassengerCounter(color),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SeatScreen(
                      tiket: widget.tiket,
                      tanggal: selectedDate,
                      jumlahPenumpang: jumlahPenumpang,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('LANJUTKAN', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          SizedBox(width: 80, child: Text(label)),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  Widget _buildDatePicker(Color color) {
    return GestureDetector(
      onTap: () => _selectDate(context),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today, color: color),
            const SizedBox(width: 12),
            Text('Tanggal: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'),
            const Spacer(),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }

  Widget _buildPassengerCounter(Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.people, color: color),
          const SizedBox(width: 12),
          const Text('Jumlah Penumpang:'),
          const Spacer(),
          IconButton(
            onPressed: () => setState(() => jumlahPenumpang > 1 ? jumlahPenumpang-- : null),
            icon: const Icon(Icons.remove),
          ),
          Text(jumlahPenumpang.toString(), style: const TextStyle(fontSize: 16)),
          IconButton(
            onPressed: () => setState(() => jumlahPenumpang++),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}