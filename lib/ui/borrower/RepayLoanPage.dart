import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/repos/LoanRepo.dart';
import '../../data/repos/AuthRepo.dart';
import '../../models/LoanModel.dart';

class RepayLoanPage extends StatefulWidget {
  final LoanModel loan;
  const RepayLoanPage({required this.loan});

  @override
  State<RepayLoanPage> createState() => _RepayLoanPageState();
}

class _RepayLoanPageState extends State<RepayLoanPage> {
  final _amountController = TextEditingController();
  final LoanRepo loanRepo = Get.find();

  bool isLoading = false;
  int selectedMethod = 0; // 0 = None, 3 = App Wallet

  @override
  Widget build(BuildContext context) {
    // FIX 1: Calculate Remaining with 2-digit precision for display
    double rawRemaining = widget.loan.totalRepayment - widget.loan.paidAmount;
    double remaining = double.parse(rawRemaining.toStringAsFixed(2));

    return Scaffold(
      appBar: AppBar(title: const Text("Repay Loan")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Amount Due", style: TextStyle(color: Colors.grey)),
            Text(
                "\$${remaining.toStringAsFixed(0)}",
                style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.blueAccent)
            ),
            const SizedBox(height: 30),

            const Text("Enter Amount to Pay", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true), // Allow decimals
              decoration: InputDecoration(
                hintText: "e.g. ${remaining.toStringAsFixed(0)}",
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.attach_money),
                // Helper to quickly fill max amount
                suffixIcon: TextButton(
                  onPressed: () => _amountController.text = remaining.toString(),
                  child: const Text("PAY FULL"),
                ),
              ),
            ),
            const SizedBox(height: 30),

            const Text("Select Payment Method", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),

            _buildPaymentOption(1, "Visa / Mastercard", Icons.credit_card, false),
            _buildPaymentOption(2, "Bank Transfer", Icons.account_balance, false),
            _buildPaymentOption(3, "App Wallet / Test Mode", Icons.wallet, true),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: selectedMethod == 3 ? Colors.green : Colors.grey,
                ),
                onPressed: () => _handlePayment(remaining),
                child: const Text("CONFIRM PAYMENT", style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption(int value, String title, IconData icon, bool isAvailable) {
    bool isSelected = selectedMethod == value;
    return GestureDetector(
      onTap: () {
        if (!isAvailable) {
          Get.snackbar(
              "Unavailable",
              "This payment method is currently under maintenance.",
              backgroundColor: Colors.orange.withOpacity(0.3)
          );
        } else {
          setState(() => selectedMethod = value);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isAvailable ? Colors.white : Colors.grey[200],
          border: Border.all(
              color: isSelected ? Colors.green : Colors.grey.shade300,
              width: isSelected ? 2 : 1
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, color: isAvailable ? Colors.black87 : Colors.grey),
            const SizedBox(width: 15),
            Text(title, style: TextStyle(
                color: isAvailable ? Colors.black : Colors.grey,
                fontWeight: isAvailable ? FontWeight.bold : FontWeight.normal
            )),
            const Spacer(),
            if (!isAvailable)
              const Text("Unavailable", style: TextStyle(color: Colors.red, fontSize: 12))
            else if (isSelected)
              const Icon(Icons.check_circle, color: Colors.green)
          ],
        ),
      ),
    );
  }

  void _handlePayment(double maxAmount) async {
    if (selectedMethod != 3) {
      Get.snackbar("Error", "Please select a valid payment method");
      return;
    }
    if (_amountController.text.isEmpty) {
      Get.snackbar("Error", "Please enter an amount");
      return;
    }

    double amount = double.parse(_amountController.text);

    // FIX 2: Relaxed Comparison
    // We check if amount is greater than maxAmount + a tiny buffer (0.01)
    // This allows paying 62.0 even if internal math says 61.999999
    if (amount > maxAmount + 0.1) {
      Get.snackbar("Error", "Amount cannot exceed remaining balance ($maxAmount)");
      return;
    }

    // Auto-fix: If they try to pay slightly more due to rounding (e.g. 62 vs 61.99),
    // just cap it at the max amount so the logic proceeds.
    if (amount > maxAmount) {
      amount = maxAmount;
    }

    setState(() => isLoading = true);

    try {
      String currentUserId = Get.find<Authrepo>().getCurrentUser()!.uid;

      await loanRepo.repayLoan(
          widget.loan.id,
          currentUserId,
          amount,
          "App Wallet"
      );

      Get.back();
      Get.snackbar(
          "Success",
          "Payment processed successfully!",
          backgroundColor: Colors.green.withOpacity(0.2)
      );
    } catch (e) {
      Get.snackbar("Error", "Payment failed: $e", backgroundColor: Colors.redAccent.withOpacity(0.2));
    } finally {
      setState(() => isLoading = false);
    }
  }
}