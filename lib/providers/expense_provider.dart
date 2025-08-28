import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/models/expense_model.dart';
import '../services/corpus_service.dart';

class ExpenseProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CorpusService _corpusService = CorpusService();
  
  List<ExpenseModel> _expenses = [];
  bool _isLoading = false;
  String _errorMessage = '';
  
  List<ExpenseModel> get expenses => _expenses;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  
  double get totalExpenses {
    return _expenses.fold(0.0, (sum, expense) => sum + expense.amount);
  }
  
  Future<void> loadExpenses(String userId) async {
    try {
      print("=== LOADING EXPENSES ===");
      print("User ID: $userId");
      
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();
      
      QuerySnapshot snapshot = await _firestore
          .collection('expenses')
          .where('userId', isEqualTo: userId)
          .orderBy('date', descending: true)
          .get();
      
      print("Query completed. Documents found: ${snapshot.docs.length}");
      
      _expenses = snapshot.docs.map((doc) {
        print("Processing document: ${doc.id}");
        print("Document data: ${doc.data()}");
        return ExpenseModel.fromFirestore(doc);
      }).toList();
      
      print("Expenses loaded: ${_expenses.length}");
      print("First expense: ${_expenses.isNotEmpty ? _expenses.first.title : 'None'}");
      
    } catch (e) {
      print("Error loading expenses: $e");
      _errorMessage = 'Failed to load expenses: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<bool> addExpense(ExpenseModel expense) async {
    try {
      print("=== ADDING EXPENSE WITH CORPUS MANAGEMENT ===");
      print("Expense title: ${expense.title}");
      print("User ID: ${expense.userId}");
      print("Project ID: ${expense.projectId}");
      print("Amount: ${expense.amount}");
      
      // Step 1: Check if project can afford the expense
      if (expense.type == 'expense') {
        final canAfford = await _corpusService.canAffordExpense(expense.projectId, expense.amount);
        if (!canAfford) {
          print("WARNING: Project cannot afford this expense. Proceeding anyway but corpus will go negative.");
        }
      }
      
      // Step 2: Add expense to Firestore
      DocumentReference docRef = await _firestore.collection('expenses').add(expense.toMap());
      print("Expense document added with ID: ${docRef.id}");
      
      // Step 3: Handle corpus deduction for expenses
      bool corpusDeducted = false;
      if (expense.type == 'expense') {
        corpusDeducted = await _corpusService.deductFromCorpus(
          projectId: expense.projectId,
          expenseId: docRef.id,
          amount: expense.amount,
          userId: expense.userId,
          description: 'Expense: ${expense.title}',
        );
        
        if (!corpusDeducted) {
          print("ERROR: Failed to deduct corpus for expense");
          // Optionally, you could delete the expense document here
          // await docRef.delete();
          // throw Exception('Failed to deduct corpus from project');
        }
      } else if (expense.type == 'refund') {
        // For refunds, add back to corpus
        corpusDeducted = await _corpusService.addToCorpus(
          projectId: expense.projectId,
          expenseId: docRef.id,
          amount: expense.amount,
          userId: expense.userId,
          transactionType: 'refund',
          description: 'Refund: ${expense.title}',
        );
      }
      
      // Step 4: Create expense with the proper ID and corpus status
      ExpenseModel expenseWithId = expense.copyWith(
        id: docRef.id,
        corpusDeducted: corpusDeducted,
        corpusDeductedAt: corpusDeducted ? DateTime.now() : null,
      );
      
      // Step 5: Add to local list
      _expenses.insert(0, expenseWithId);
      notifyListeners();
      
      print("Expense added successfully. Corpus deducted: $corpusDeducted");
      print("Total expenses: ${_expenses.length}");
      
      return true;
    } catch (e) {
      print("Error adding expense: $e");
      _errorMessage = 'Failed to add expense: $e';
      notifyListeners();
      return false;
    }
  }
  
  Future<bool> updateExpense(ExpenseModel expense) async {
    try {
      await _firestore
          .collection('expenses')
          .doc(expense.id)
          .update(expense.toMap());
      
      int index = _expenses.indexWhere((e) => e.id == expense.id);
      if (index != -1) {
        _expenses[index] = expense;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update expense: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteExpense(String expenseId) async {
    try {
      // Get the expense to be deleted
      final expense = _expenses.firstWhere((e) => e.id == expenseId);
      
      // If corpus was deducted, add it back
      if (expense.corpusDeducted && expense.type == 'expense') {
        await _corpusService.addToCorpus(
          projectId: expense.projectId,
          expenseId: expenseId,
          amount: expense.amount,
          userId: expense.userId,
          transactionType: 'expense_deletion',
          description: 'Deleted expense: ${expense.title}',
        );
      }
      
      // Delete from Firestore
      await _firestore.collection('expenses').doc(expenseId).delete();
      
      // Remove from local list
      _expenses.removeWhere((expense) => expense.id == expenseId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete expense: $e';
      notifyListeners();
      return false;
    }
  }
  
  List<ExpenseModel> getExpensesByCategory(String category) {
    return _expenses.where((expense) => expense.category == category).toList();
  }
  
  List<ExpenseModel> getExpensesByDateRange(DateTime startDate, DateTime endDate) {
    return _expenses.where((expense) {
      return expense.date.isAfter(startDate) && expense.date.isBefore(endDate);
    }).toList();
  }
  
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  // Get all expenses pending reimbursement
  List<ExpenseModel> get reimbursements =>
      _expenses.where((e) => e.isReimbursable && e.reimbursementStatus == 'pending').toList();

  // Get all reimbursed expenses
  List<ExpenseModel> get reimbursedExpenses =>
      _expenses.where((e) => e.isReimbursed == true || e.reimbursementStatus == 'reimbursed').toList();

  // Mark an expense as reimbursed
  Future<bool> markExpenseReimbursed({
    required String expenseId,
    required String reimbursedBy,
    String? comment,
  }) async {
    try {
      final now = DateTime.now();
      await _firestore.collection('expenses').doc(expenseId).update({
        'isReimbursed': true,
        'reimbursementStatus': 'reimbursed',
        'reimbursedDate': now,
        'reimbursedBy': reimbursedBy,
        'reimbursementComment': comment,
      });

      int index = _expenses.indexWhere((e) => e.id == expenseId);
      if (index != -1) {
        _expenses[index] = _expenses[index].copyWith(
          isReimbursed: true,
          reimbursementStatus: 'reimbursed',
          reimbursedDate: now,
          reimbursedBy: reimbursedBy,
          reimbursementComment: comment,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = 'Failed to mark as reimbursed: $e';
      notifyListeners();
      return false;
    }
  }

  // Reject reimbursement
  Future<bool> rejectReimbursement({
    required String expenseId,
    required String rejectedBy,
    String? comment,
  }) async {
    try {
      await _firestore.collection('expenses').doc(expenseId).update({
        'reimbursementStatus': 'rejected',
        'reimbursedBy': rejectedBy,
        'reimbursementComment': comment,
      });

      int index = _expenses.indexWhere((e) => e.id == expenseId);
      if (index != -1) {
        _expenses[index] = _expenses[index].copyWith(
          reimbursementStatus: 'rejected',
          reimbursedBy: rejectedBy,
          reimbursementComment: comment,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = 'Failed to reject reimbursement: $e';
      notifyListeners();
      return false;
    }
  }
}