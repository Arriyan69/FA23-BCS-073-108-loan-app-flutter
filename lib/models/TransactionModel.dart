import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  String id;
  String loanId;
  String userId;
  double amount;
  DateTime date;
  String method;

  TransactionModel({
    required this.id,
    required this.loanId,
    required this.userId,
    required this.amount,
    required this.date,
    required this.method,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'loanId': loanId,
      'userId': userId,
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'method': method,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] ?? '',
      loanId: map['loanId'] ?? '',
      userId: map['userId'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      date: (map['date'] as Timestamp).toDate(),
      method: map['method'] ?? 'Unknown',
    );
  }
}