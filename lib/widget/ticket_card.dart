import 'package:flutter/material.dart';
import '../models/tiket_model.dart';
import '../screens/payment_screen.dart';

class TicketCard extends StatelessWidget {
  final Tiket tiket;
  final VoidCallback? onTap;

  const TicketCard({
    Key? key,
    required this.tiket,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData icon;
    switch (tiket.kategori) {
      case Kategori.pesawat:
        color = Colors.blue;
        icon = Icons.flight;
        break;
      case Kategori.kereta:
        color = Colors.green;
        icon = Icons.train;
        break;
      case Kategori.bus:
        color = Colors.orange;
        icon = Icons.directions_bus;
        break;
      case Kategori.hotel:
        color = Colors.purple;
        icon = Icons.hotel;
        break;
    }

    return GestureDetector(
      onTap: onTap ?? () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentScreen(
              tiket: tiket,
              tanggal: DateTime.now(),
              kursi: ['A1'],
              totalHarga: tiket.harga,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 55,
              height: 55,
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.7)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  tiket.gambar,
                  style: const TextStyle(fontSize: 28),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tiket.nama,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(icon, size: 11, color: color),
                      const SizedBox(width: 3),
                      Text(
                        tiket.kategori.toString().split('.').last.toUpperCase(),
                        style: TextStyle(
                          fontSize: 9,
                          color: color,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${tiket.asal} → ${tiket.tujuan}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Rp ${tiket.harga}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.chevron_right,
                  size: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}