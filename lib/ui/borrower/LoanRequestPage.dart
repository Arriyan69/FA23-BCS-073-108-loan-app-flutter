import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart'; // Run 'flutter pub add uuid' if needed, or use logic below
import '../../data/repos/AuthRepo.dart';
import '../../data/repos/LoanRepo.dart';
import '../../data/repos/UserRepo.dart';
import '../../models/LoanModel.dart';
import '../../models/UserModel.dart';

class LoanRequestPage extends StatefulWidget {
  @override
  State<LoanRequestPage> createState() => _LoanRequestPageState();
}

class _LoanRequestPageState extends State<LoanRequestPage> {
  final _amountController = TextEditingController();
  final _monthsController = TextEditingController();

  final LoanRepo loanRepo = Get.find();
  final Authrepo authRepo = Get.find();
  final UserRepo userRepo = Get.find();

  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Apply for Loan")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text("Enter Loan Details", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Amount Required (PKR)", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _monthsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Duration (Months)", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 30),

            isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: const Color(0xFF2567E8),
                foregroundColor: Colors.white,
              ),
              onPressed: _submitLoanRequest,
              child: const Text("SUBMIT APPLICATION"),
            ),
          ],
        ),
      ),
    );
  }

  void _submitLoanRequest() async {
    if (_amountController.text.isEmpty || _monthsController.text.isEmpty) {
      Get.snackbar("Error", "Please fill all fields");
      return;
    }

    setState(() => isLoading = true);

    try {
      String uid = authRepo.getCurrentUser()!.uid;
      UserModel? user = await userRepo.loadUser(uid);

      double amount = double.parse(_amountController.text);
      int months = int.parse(_monthsController.text);
      double interest = 10.0; // Fixed 10% interest for demo
      double total = amount + (amount * (interest/100));

      LoanModel newLoan = LoanModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(), // Simple ID generation
          borrowerId: uid,
          borrowerName: user?.name ?? "Unknown",
          amount: amount,
          tenureMonths: months,
          interestRate: interest,
          totalRepayment: total,
          requestDate: DateTime.now(),
          status: "pending"
      );

      await loanRepo.requestLoan(newLoan);

      Get.back(); // Close form
      Get.snackbar("Success", "Loan Application Submitted!");
    } catch (e) {
      Get.snackbar("Error", e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }
}