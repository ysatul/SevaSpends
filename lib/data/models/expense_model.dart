import 'package:cloud_firestore/cloud_firestore.dart';

class ExpenseModel {
  final String id; 
  final String title;
  final String type; // credit or debit
  final double amount;
  final String mode; // e.g., cash, card, online
  final String category; 
  final List<String> tags; 
  final DateTime date;
  final String userId;
  final String projectId; // project id of user
  // Optional fields
  final String? description;
  final String? receiptUrl;

  // New field
  final String isReimbursable; // "yes" or "no"

  // Add to ExpenseModel
  final bool isReimbursed;
  final DateTime? reimbursedDate;
  final String? reimbursedBy;

  ExpenseModel({
    required this.id,
    required this.title,
    required this.type,
    required this.amount,
    required this.mode,
    required this.category,
    required this.tags,
    required this.date,
    required this.userId,
    required this.projectId,
    this.description,
    this.receiptUrl,
    this.isReimbursable = "no", // Default to "no"
    this.isReimbursed = false,
    this.reimbursedDate,
    this.reimbursedBy,
  });

  factory ExpenseModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    String isReimbursableValue;
    if (data['isReimbursable'] == null) {
      isReimbursableValue = "no";
    } else if (data['isReimbursable'] is bool) {
      isReimbursableValue = data['isReimbursable'] ? "yes" : "no";
    } else {
      isReimbursableValue = data['isReimbursable'].toString();
    }
    return ExpenseModel(
      id: doc.id,
      title: data['title'] ?? '',
      type: data['type'] ?? 'debit',
      amount: (data['amount'] ?? 0.0).toDouble(),
      mode: data['mode'] ?? 'cash',
      category: data['category'] ?? '',
      tags: List<String>.from(data['tags'] ?? []),
      date: (data['date'] as Timestamp).toDate(),
      userId: data['userId'] ?? '',
      projectId: data['projectId'] ?? '',
      description: data['description'],
      receiptUrl: data['receiptUrl'],
      isReimbursable: isReimbursableValue,
      isReimbursed: data['isReimbursed'] ?? false,
      reimbursedDate: (data['reimbursedDate'] as Timestamp?)?.toDate(),
      reimbursedBy: data['reimbursedBy'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'type': type,
      'amount': amount,
      'mode': mode,
      'category': category,
      'tags': tags,
      'date': Timestamp.fromDate(date),
      'userId': userId,
      'projectId': projectId,
      'description': description,
      'receiptUrl': receiptUrl,
      'isReimbursable': isReimbursable, // Add this line
      'isReimbursed': isReimbursed,
      'reimbursedDate': reimbursedDate != null ? Timestamp.fromDate(reimbursedDate!) : null,
      'reimbursedBy': reimbursedBy,
    };
  }

  ExpenseModel copyWith({
    String? id,
    String? title,
    String? type,
    double? amount,
    String? mode,
    String? category,
    List<String>? tags,
    DateTime? date,
    String? userId,
    String? projectId,
    String? description,
    String? receiptUrl,
    String? isReimbursable, // Add this line
    bool? isReimbursed,
    DateTime? reimbursedDate,
    String? reimbursedBy,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      mode: mode ?? this.mode,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      date: date ?? this.date,
      userId: userId ?? this.userId,
      projectId: projectId ?? this.projectId,
      description: description ?? this.description,
      receiptUrl: receiptUrl ?? this.receiptUrl,
      isReimbursable: isReimbursable ?? this.isReimbursable, // Add this line
      isReimbursed: isReimbursed ?? this.isReimbursed,
      reimbursedDate: reimbursedDate ?? this.reimbursedDate,
      reimbursedBy: reimbursedBy ?? this.reimbursedBy,
    );
  }

  factory ExpenseModel.create({
    required String title,
    required String type,
    required double amount,
    required String mode,
    required String category,
    required List<String> tags,
    required DateTime date,
    required String userId,
    required String projectId,
    String? description,
    String? receiptUrl,
    String isReimbursable = "no", // Add this line
  }) {
    return ExpenseModel(
      id: '',
      title: title,
      type: type,
      amount: amount,
      mode: mode,
      category: category,
      tags: tags,
      date: date,
      userId: userId,
      projectId: projectId,
      description: description,
      receiptUrl: receiptUrl,
      isReimbursable: isReimbursable, // Add this line
    );
  }
}

// final expense = ExpenseModel(
//   id: '', // Will be set by Firestore
//   title: _titleController.text.trim(),
//   type: _selectedType,
//   amount: double.parse(_amountController.text),
//   mode: _selectedMode,
//   category: _selectedCategory,
//   tags: _selectedTags,
//   date: _selectedDate,
//   userId: authProvider.user!.uid,
//   projectId: projectId,
//   description: _descriptionController.text.trim().isEmpty 
//       ? null 
//       : _descriptionController.text.trim(),
//   receiptUrl: _billImageUrl, // Use the uploaded Cloudinary URL
// );