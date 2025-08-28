import 'package:cloud_firestore/cloud_firestore.dart';

class LedgerEntry {
  final String id;
  final String projectId;
  final String expenseId;
  final String userId;
  final String transactionType; // 'expense_deduction', 'corpus_addition', 'refund'
  final double amount;
  final double previousCorpus;
  final double newCorpus;
  final String description;
  final DateTime timestamp;

  LedgerEntry({
    required this.id,
    required this.projectId,
    required this.expenseId,
    required this.userId,
    required this.transactionType,
    required this.amount,
    required this.previousCorpus,
    required this.newCorpus,
    required this.description,
    required this.timestamp,
  });

  factory LedgerEntry.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return LedgerEntry(
      id: doc.id,
      projectId: data['projectId'] ?? '',
      expenseId: data['expenseId'] ?? '',
      userId: data['userId'] ?? '',
      transactionType: data['transactionType'] ?? '',
      amount: (data['amount'] ?? 0.0).toDouble(),
      previousCorpus: (data['previousCorpus'] ?? 0.0).toDouble(),
      newCorpus: (data['newCorpus'] ?? 0.0).toDouble(),
      description: data['description'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'projectId': projectId,
      'expenseId': expenseId,
      'userId': userId,
      'transactionType': transactionType,
      'amount': amount,
      'previousCorpus': previousCorpus,
      'newCorpus': newCorpus,
      'description': description,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}