import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/LoanModel.dart';
import '../../models/TransactionModel.dart'; // Ensure this import exists!

class LoanRepo {
  CollectionReference loanCollection = FirebaseFirestore.instance.collection('loans');
  CollectionReference transactionCollection = FirebaseFirestore.instance.collection('transactions');

  // 1. Request Loan
  Future<void> requestLoan(LoanModel loan) async {
    await loanCollection.doc(loan.id).set(loan.toMap());
  }

  // 2. Get Borrower Loans
  Stream<List<LoanModel>> getBorrowerLoans(String uid) {
    return loanCollection
        .where('borrowerId', isEqualTo: uid)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => LoanModel.fromMap(doc.data() as Map<String, dynamic>))
        .toList());
  }


  Stream<List<LoanModel>> getAllLoans() {
    return loanCollection.snapshots().map((snapshot) => snapshot.docs
        .map((doc) => LoanModel.fromMap(doc.data() as Map<String, dynamic>))
        .toList());
  }

  // 4. Approve
  Future<void> approveLoan(String loanId) async {
    await loanCollection.doc(loanId).update({
      'status': 'approved',
      'approvedDate': Timestamp.now(),
    });
  }

  // 5. Reject
  Future<void> rejectLoan(String loanId) async {
    await loanCollection.doc(loanId).update({'status':'rejected'});
  }

  // 6. Admin Edit Loan
  Future<void> updateLoanAmount(String loanId, double newAmount) async {
    double total = newAmount + (newAmount * 0.10);
    await loanCollection.doc(loanId).update({
      'amount': newAmount,
      'totalRepayment': total,
    });
  }

  // 7. REPAY FUNCTION (The Fix)
  Future<void> repayLoan(String loanId, String userId, double amountToPay, String method) async {
    final docRef = loanCollection.doc(loanId);
    final transDocRef = transactionCollection.doc(); // Auto-ID

    print("Attempting to pay loan: $loanId for user: $userId amount: $amountToPay");

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) throw Exception("Loan not found!");

      final data = snapshot.data() as Map<String, dynamic>;
      double currentPaid = (data['paidAmount'] ?? 0).toDouble();
      double totalRepayment = (data['totalRepayment'] ?? 0).toDouble();

      double newPaid = currentPaid + amountToPay;
      String newStatus = (newPaid >= totalRepayment) ? "completed" : "approved";

      // A. Update Loan
      transaction.update(docRef, {
        'paidAmount': newPaid,
        'status': newStatus,
      });

      // B. Create Transaction Record
      final newTrans = TransactionModel(
          id: transDocRef.id,
          loanId: loanId,
          userId: userId,
          amount: amountToPay,
          date: DateTime.now(),
          method: method
      );

      // Save it!
      transaction.set(transDocRef, newTrans.toMap());
    });

    print("Transaction saved successfully!");
  }

  // 8. GET HISTORY (The Query)
  Stream<List<TransactionModel>> getUserTransactions(String uid) {
    print("Fetching transactions for: $uid");
    return transactionCollection
        .where('userId', isEqualTo: uid)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      print("Found ${snapshot.docs.length} transactions");
      return snapshot.docs
          .map((doc) => TransactionModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }
}