import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../data/repos/AuthRepo.dart';
import '../../data/repos/LoanRepo.dart';
import '../../models/TransactionModel.dart';

class UserHistoryPage extends StatelessWidget {
  final LoanRepo loanRepo = Get.find();
  final Authrepo authRepo = Get.find();

  @override
  Widget build(BuildContext context) {
    String currentUid = authRepo.getCurrentUser()!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("Payment History")),
      body: StreamBuilder<List<TransactionModel>>(
        stream: loanRepo.getUserTransactions(currentUid),
        builder: (context, snapshot) {
          // 1. SHOW ERROR IF QUERY FAILS
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  "Error Loading Data:\n${snapshot.error}",
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final transactions = snapshot.data ?? [];

          if (transactions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("No transactions found"),
                  const SizedBox(height: 10),
                  Text("Looking for User ID:\n$currentUid", style: const TextStyle(fontSize: 10, color: Colors.grey), textAlign: TextAlign.center),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(15),
            itemCount: transactions.length,
            separatorBuilder: (ctx, i) => const Divider(),
            itemBuilder: (context, index) {
              final trans = transactions[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blue.withOpacity(0.1),
                  child: const Icon(Icons.receipt, color: Colors.blue),
                ),
                title: Text(trans.method, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(DateFormat('MMM dd, yyyy • hh:mm a').format(trans.date)),
                trailing: Text(
                  "-\$${trans.amount.toStringAsFixed(0)}",
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              );
            },
          );
        },
      ),
    );
  }
}