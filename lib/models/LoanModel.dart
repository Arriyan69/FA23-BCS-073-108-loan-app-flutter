import 'package:cloud_firestore/cloud_firestore.dart';

class LoanModel {
  String id;
  String borrowerId;
  String borrowerName;
  double amount;
  int tenureMonths;
  double interestRate;
  double totalRepayment;
  double paidAmount;
  DateTime requestDate;
  DateTime? approvedDate;
  String status; // "pending", "approved", "rejected", "completed"

  LoanModel({
    required this.id,
    required this.borrowerId,
    required this.borrowerName,
    required this.amount,
    required this.tenureMonths,
    required this.interestRate,
    required this.totalRepayment,
    this.paidAmount = 0.0,
    required this.requestDate,
    this.approvedDate,
    this.status = "pending",
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'borrowerId': borrowerId,
      'borrowerName': borrowerName,
      'amount': amount,
      'tenureMonths': tenureMonths,
      'interestRate': interestRate,
      'totalRepayment': totalRepayment,
      'paidAmount': paidAmount,
      'requestDate': Timestamp.fromDate(requestDate),
      'approvedDate': approvedDate != null ? Timestamp.fromDate(approvedDate!) : null,
      'status': status,
    };
  }

  factory LoanModel.fromMap(Map<String, dynamic> map) {
    return LoanModel(
      id: map['id'] ?? '',
      borrowerId: map['borrowerId'] ?? '',
      borrowerName: map['borrowerName'] ?? 'Unknown',
      amount: (map['amount'] ?? 0).toDouble(),
      tenureMonths: map['tenureMonths'] ?? 0,
      interestRate: (map['interestRate'] ?? 0).toDouble(),
      totalRepayment: (map['totalRepayment'] ?? 0).toDouble(),
      paidAmount: (map['paidAmount'] ?? 0).toDouble(),
      requestDate: (map['requestDate'] as Timestamp).toDate(),
      approvedDate: map['approvedDate'] != null ? (map['approvedDate'] as Timestamp).toDate() : null,
      status: map['status'] ?? 'pending',
    );
  }
}