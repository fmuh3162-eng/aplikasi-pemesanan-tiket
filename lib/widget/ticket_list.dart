import 'package:flutter/material.dart';
import '../models/tiket_model.dart';
import 'ticket_card.dart';

class TicketList extends StatelessWidget {
  final List<Tiket> tikets;
  final String title;
  final bool showTitle;

  const TicketList({
    Key? key,
    required this.tikets,
    this.title = '',
    this.showTitle = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (tikets.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Text(
            'Tidak ada tiket tersedia',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showTitle && title.isNotEmpty) ...[
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
        ],
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: tikets.length,
          itemBuilder: (context, index) {
            return TicketCard(tiket: tikets[index]);
          },
        ),
      ],
    );
  }
}