import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../data/repos/AuthRepo.dart';
import '../../data/repos/LoanRepo.dart';
import '../../data/repos/UserRepo.dart';
import '../../models/LoanModel.dart';
import '../../models/UserModel.dart';

// ✅ Imports for our new widgets
import 'AdminLoanDetailsPage.dart';
import 'widgets/DashboardStatsCard.dart';
import 'widgets/VerificationCard.dart';

class AdminHome extends StatefulWidget {
  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int _currentIndex = 0;
  final LoanRepo loanRepo = Get.find();
  final UserRepo userRepo = Get.find();
  final Authrepo authRepo = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Panel"),
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authRepo.logout();
              Get.offAllNamed("/login");
            },
          )
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: Colors.redAccent,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.attach_money), label: "Loans"),
          BottomNavigationBarItem(icon: Icon(Icons.verified_user), label: "Verifications"),
          BottomNavigationBarItem(icon: Icon(Icons.analytics), label: "Reports"),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0: return _buildLoanTab();
      case 1: return _buildVerificationTab();
      case 2: return _buildReportsTab();
      default: return _buildLoanTab();
    }
  }

  // --- TAB 1: LOAN MANAGEMENT ---
  Widget _buildLoanTab() {
    return StreamBuilder<List<LoanModel>>(
      stream: loanRepo.getAllLoans(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final loans = snapshot.data!;

        double totalGiven = 0;
        double totalRepaid = 0;
        for (var l in loans) {
          if (l.status == 'approved' || l.status == 'completed') {
            totalGiven += l.amount;
            totalRepaid += l.paidAmount;
          }
        }

        return Column(
          children: [
            // ✅ USING REUSABLE WIDGET
            DashboardStatsCard(totalGiven: totalGiven, totalRepaid: totalRepaid),

            const Divider(),
            const Padding(
              padding: EdgeInsets.only(left: 20, bottom: 10),
              child: Align(alignment: Alignment.centerLeft, child: Text("Loan Requests", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            ),

            Expanded(
              child: loans.isEmpty
                  ? const Center(child: Text("No Loan Requests"))
                  : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                itemCount: loans.length,
                itemBuilder: (context, index) {
                  final loan = loans[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: loan.status == 'approved' ? Colors.blue : (loan.status == 'completed' ? Colors.green : Colors.grey),
                        child: const Icon(Icons.person, color: Colors.white),
                      ),
                      title: Text(loan.borrowerName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("\$${loan.amount} • ${loan.status.toUpperCase()}"),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => Get.to(() => AdminLoanDetailsPage(loan: loan)),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  // --- TAB 2: VERIFICATION REQUESTS ---
  Widget _buildVerificationTab() {
    return StreamBuilder<List<UserModel>>(
      stream: userRepo.getPendingVerifications(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        final users = snapshot.data ?? [];

        if (users.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.verified_user, size: 60, color: Colors.grey[300]),
                const SizedBox(height: 10),
                const Text("No pending verifications", style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: users.length,
          itemBuilder: (context, index) {
            // ✅ USING REUSABLE WIDGET
            return VerificationCard(user: users[index]);
          },
        );
      },
    );
  }

  // --- TAB 3: MONTHLY REPORTS ---
  Widget _buildReportsTab() {
    return StreamBuilder<List<LoanModel>>(
      stream: loanRepo.getAllLoans(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final loans = snapshot.data!;

        Map<String, double> monthlyTotals = {};
        for (var loan in loans) {
          if (loan.status == 'approved' || loan.status == 'completed') {
            String key = DateFormat('MMM yyyy').format(loan.requestDate);
            monthlyTotals[key] = (monthlyTotals[key] ?? 0) + loan.amount;
          }
        }

        if (monthlyTotals.isEmpty) return const Center(child: Text("No financial data yet."));

        return ListView(
          padding: const EdgeInsets.all(20),
          children: monthlyTotals.entries.map((entry) {
            return Card(
              elevation: 4,
              margin: const EdgeInsets.only(bottom: 15),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.calendar_month, color: Colors.redAccent, size: 30),
                        const SizedBox(width: 15),
                        Text(entry.key, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Text("\$${entry.value.toStringAsFixed(0)}", style: const TextStyle(fontSize: 20, color: Colors.green, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}