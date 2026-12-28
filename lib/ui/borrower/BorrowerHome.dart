import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../data/repos/AuthRepo.dart';
import '../../data/repos/UserRepo.dart';
import '../../data/repos/LoanRepo.dart';
import '../../models/UserModel.dart';
import '../../models/LoanModel.dart';
import 'KYCSubmissionPage.dart';
import 'LoanRequestPage.dart';
import 'RepayLoanPage.dart';
import 'UserHistoryPage.dart';

class BorrowerHome extends StatefulWidget {
  @override
  State<BorrowerHome> createState() => _BorrowerHomeState();
}

class _BorrowerHomeState extends State<BorrowerHome> {
  final Authrepo authRepo = Get.find();
  final UserRepo userRepo = Get.find();
  final LoanRepo loanRepo = Get.find();
  UserModel? currentUser;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    String uid = authRepo.getCurrentUser()!.uid;
    UserModel? user = await userRepo.loadUser(uid);
    setState(() => currentUser = user);
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: const Text("My Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: () async {
              await authRepo.logout();
              Get.offAllNamed("/login");
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Welcome, ${currentUser!.name}", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            // 1. UPDATED VERIFICATION CARD
            _buildVerificationCard(),

            const SizedBox(height: 20),

            StreamBuilder<List<LoanModel>>(
              stream: loanRepo.getBorrowerLoans(currentUser!.id),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                final loans = snapshot.data!;
                final activeLoan = loans.firstWhereOrNull((l) => l.status == 'approved' || l.status == 'pending');
                final historyLoans = loans.where((l) => l.status == 'completed' || l.status == 'rejected').toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    activeLoan != null
                        ? _buildActiveLoanCard(activeLoan)
                        : _buildApplyButton(),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.history),
                        label: const Text("VIEW PAYMENT HISTORY"),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          side: const BorderSide(color: Colors.blue),
                        ),
                        onPressed: () => Get.to(() => UserHistoryPage()),
                      ),
                    ),

                    const SizedBox(height: 30),
                    const Text("Loan History", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),

                    if (historyLoans.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text("No previous loans.", style: TextStyle(color: Colors.grey)),
                      ),

                    ...historyLoans.map((loan) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: Icon(
                          loan.status == 'completed' ? Icons.check_circle : Icons.cancel,
                          color: loan.status == 'completed' ? Colors.green : Colors.red,
                        ),
                        title: Text("\$${loan.amount}"),
                        subtitle: Text(DateFormat('MMM dd, yyyy').format(loan.requestDate)),
                        trailing: Text(loan.status.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    )).toList()
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGETS ---

  // ✅ FIXED: Now handles 'rejected' status
  Widget _buildVerificationCard() {
    String status = currentUser!.verificationStatus;
    bool isVerified = status == 'verified';
    bool isRejected = status == 'rejected';

    Color cardColor = isRejected ? Colors.red.shade50 : Colors.white;
    Color statusColor = isVerified ? Colors.green : (isRejected ? Colors.red : Colors.orange);
    IconData statusIcon = isVerified ? Icons.verified : (isRejected ? Icons.error : Icons.warning);
    String statusText = isVerified ? "Verified User" : (isRejected ? "Verification Rejected" : "Verification Required");

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          Icon(statusIcon, color: statusColor),
          const SizedBox(width: 10),
          Text(statusText, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
          const Spacer(),

          // Show button if Unverified OR Rejected
          if (!isVerified && (status == 'unverified' || status == 'rejected'))
            TextButton(
                onPressed: () => Get.to(() => KYCSubmissionPage())?.then((_) => _loadUserData()),
                child: Text(isRejected ? "RE-SUBMIT" : "Verify Now", style: const TextStyle(fontWeight: FontWeight.bold))
            )
        ],
      ),
    );
  }

  Widget _buildActiveLoanCard(LoanModel loan) {
    double remaining = loan.totalRepayment - loan.paidAmount;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF2567E8), Color(0xFF1CE6DA)]),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text("Active Loan (${loan.status.toUpperCase()})", style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 10),
          Text("\$${remaining.toStringAsFixed(0)}", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
          const Text("Remaining Balance", style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 20),
          if (loan.status == 'approved')
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.blueAccent),
              onPressed: () => Get.to(() => RepayLoanPage(loan: loan)),
              child: const Text("MAKE A PAYMENT"),
            )
          else
            const Text("Waiting for Approval", style: TextStyle(color: Colors.white))
        ],
      ),
    );
  }

  Widget _buildApplyButton() {
    bool isVerified = currentUser!.verificationStatus == 'verified';
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(backgroundColor: isVerified ? Colors.blue : Colors.grey),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("APPLY FOR NEW LOAN", style: TextStyle(color: Colors.white)),
        onPressed: isVerified ? () => Get.to(() => LoanRequestPage()) : null,
      ),
    );
  }
}