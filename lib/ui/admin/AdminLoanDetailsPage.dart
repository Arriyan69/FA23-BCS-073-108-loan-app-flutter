import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../data/repos/LoanRepo.dart';
import '../../models/LoanModel.dart';

class AdminLoanDetailsPage extends StatelessWidget {
  final LoanModel loan;
  const AdminLoanDetailsPage({required this.loan});

  @override
  Widget build(BuildContext context) {
    double remaining = loan.totalRepayment - loan.paidAmount;

    // Format Date safely
    String dateString = loan.approvedDate != null
        ? DateFormat('dd MMM yyyy').format(loan.approvedDate!)
        : "Not Approved Yet";

    return Scaffold(
      appBar: AppBar(title: Text(loan.borrowerName)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Status Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: loan.status == 'approved' ? Colors.blue.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
              child: Column(
                children: [
                  Text("Status: ${loan.status.toUpperCase()}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Text("Date: $dateString", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Details List
            Card(
              child: Column(
                children: [
                  ListTile(title: const Text("Requested Amount"), trailing: Text("\$${loan.amount}")),
                  const Divider(height: 1),
                  ListTile(title: const Text("Total Repayment"), trailing: Text("\$${loan.totalRepayment}")),
                  const Divider(height: 1),
                  ListTile(
                      title: const Text("Approval Date"),
                      trailing: Text(dateString, style: const TextStyle(fontWeight: FontWeight.bold))
                  ),
                  const Divider(height: 1),
                  ListTile(title: const Text("Paid So Far"), trailing: Text("\$${loan.paidAmount}", style: const TextStyle(color: Colors.green))),
                  const Divider(height: 1),
                  ListTile(title: const Text("Remaining Balance"), trailing: Text("\$${remaining.toStringAsFixed(0)}", style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold))),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Action Buttons
            if (loan.status == 'pending') ...[
              ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: const Size(double.infinity, 50)),
                  onPressed: () {
                    Get.find<LoanRepo>().approveLoan(loan.id);
                    Get.back();
                    Get.snackbar("Success", "Loan Approved");
                  },
                  child: const Text("APPROVE LOAN", style: TextStyle(color: Colors.white))
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red, minimumSize: const Size(double.infinity, 50)),
                  onPressed: () {
                    Get.find<LoanRepo>().rejectLoan(loan.id);
                    Get.back();
                    Get.snackbar("Rejected", "Loan Rejected");
                  },
                  child: const Text("REJECT LOAN", style: TextStyle(color: Colors.white))
              ),
            ]
          ],
        ),
      ),
    );
  }
}