import 'package:flutter/material.dart';

class DashboardStatsCard extends StatelessWidget {
  final double totalGiven;
  final double totalRepaid;

  const DashboardStatsCard({
    required this.totalGiven,
    required this.totalRepaid,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Colors.redAccent, Colors.orangeAccent]),
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Total Loans Disbursed", style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 5),
          Text("\$${totalGiven.toStringAsFixed(0)}", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 15),
          Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white70, size: 16),
              const SizedBox(width: 5),
              Text("Repaid: \$${totalRepaid.toStringAsFixed(0)}", style: const TextStyle(color: Colors.white)),
            ],
          )
        ],
      ),
    );
  }
}