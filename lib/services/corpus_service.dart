import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import '../data/models/expense_model.dart';
import '../data/models/project_model.dart';
import '../data/models/ledger_model.dart';

class CorpusService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  /// Deduct expense amount from project corpus using Firestore transaction
  /// This ensures atomic operations and prevents race conditions
  Future<bool> deductFromCorpus({
    required String projectId,
    required String expenseId,
    required double amount,
    required String userId,
    String description = '',
  }) async {
    try {
      // Use Firestore transaction for atomic operation
      return await _firestore.runTransaction<bool>((transaction) async {
        // Get current project data
        final projectRef = _firestore.collection('projects').doc(projectId);
        final projectSnapshot = await transaction.get(projectRef);
        
        if (!projectSnapshot.exists) {
          throw Exception('Project not found');
        }
        
        final projectData = projectSnapshot.data()!;
        final currentCorpus = (projectData['corpus'] ?? 0.0).toDouble();
        final threshold = (projectData['threshold'] ?? 0.0).toDouble();
        
        // Check if corpus is sufficient
        if (currentCorpus < amount) {
          // Allow negative corpus but log as warning
          print('WARNING: Corpus will go negative. Current: $currentCorpus, Deducting: $amount');
        }
        
        final newCorpus = currentCorpus - amount;
        
        // Update project corpus
        transaction.update(projectRef, {
          'corpus': newCorpus,
          'lastCorpusUpdate': FieldValue.serverTimestamp(),
        });
        
        // Create ledger entry for audit trail
        final ledgerRef = _firestore.collection('projects').doc(projectId).collection('ledger').doc();
        final ledgerEntry = LedgerEntry(
          id: ledgerRef.id,
          projectId: projectId,
          expenseId: expenseId,
          userId: userId,
          transactionType: 'expense_deduction',
          amount: amount,
          previousCorpus: currentCorpus,
          newCorpus: newCorpus,
          description: description.isEmpty ? 'Expense deduction' : description,
          timestamp: DateTime.now(),
        );
        
        transaction.set(ledgerRef, ledgerEntry.toMap());
        
        // Update expense to mark corpus as deducted
        final expenseRef = _firestore.collection('expenses').doc(expenseId);
        transaction.update(expenseRef, {
          'corpusDeducted': true,
          'corpusDeductedAt': FieldValue.serverTimestamp(),
        });
        
        // Check if corpus is below threshold for alert
        if (newCorpus <= threshold) {
          // Schedule alert notification (to be sent after transaction completes)
          _scheduleCorpusAlert(projectId, newCorpus, threshold);
        }
        
        return true;
      });
    } catch (e) {
      print('Error deducting from corpus: $e');
      return false;
    }
  }

  /// Add amount to project corpus (for refunds, corpus additions)
  Future<bool> addToCorpus({
    required String projectId,
    required String expenseId,
    required double amount,
    required String userId,
    required String transactionType,
    String description = '',
  }) async {
    try {
      return await _firestore.runTransaction<bool>((transaction) async {
        final projectRef = _firestore.collection('projects').doc(projectId);
        final projectSnapshot = await transaction.get(projectRef);
        
        if (!projectSnapshot.exists) {
          throw Exception('Project not found');
        }
        
        final projectData = projectSnapshot.data()!;
        final currentCorpus = (projectData['corpus'] ?? 0.0).toDouble();
        final newCorpus = currentCorpus + amount;
        
        // Update project corpus
        transaction.update(projectRef, {
          'corpus': newCorpus,
          'lastCorpusUpdate': FieldValue.serverTimestamp(),
        });
        
        // Create ledger entry
        final ledgerRef = _firestore.collection('projects').doc(projectId).collection('ledger').doc();
        final ledgerEntry = LedgerEntry(
          id: ledgerRef.id,
          projectId: projectId,
          expenseId: expenseId,
          userId: userId,
          transactionType: transactionType,
          amount: amount,
          previousCorpus: currentCorpus,
          newCorpus: newCorpus,
          description: description.isEmpty ? 'Corpus addition' : description,
          timestamp: DateTime.now(),
        );
        
        transaction.set(ledgerRef, ledgerEntry.toMap());
        
        return true;
      });
    } catch (e) {
      print('Error adding to corpus: $e');
      return false;
    }
  }

  /// Get project corpus information
  Future<ProjectModel?> getProjectCorpusInfo(String projectId) async {
    try {
      final doc = await _firestore.collection('projects').doc(projectId).get();
      if (doc.exists) {
        return ProjectModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting project corpus info: $e');
      return null;
    }
  }

  /// Get ledger entries for a project
  Future<List<LedgerEntry>> getProjectLedger(String projectId, {int limit = 50}) async {
    try {
      final snapshot = await _firestore
          .collection('projects')
          .doc(projectId)
          .collection('ledger')
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();
      
      return snapshot.docs.map((doc) => LedgerEntry.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error getting project ledger: $e');
      return [];
    }
  }

  /// Schedule corpus alert notification
  void _scheduleCorpusAlert(String projectId, double currentCorpus, double threshold) {
    // This would typically trigger a Cloud Function or send FCM notification
    // For now, we'll just log it
    print('CORPUS ALERT: Project $projectId has low corpus: $currentCorpus (threshold: $threshold)');
    
    // TODO: Implement FCM notification or Cloud Function trigger
    // _functions.httpsCallable('sendCorpusAlert').call({
    //   'projectId': projectId,
    //   'currentCorpus': currentCorpus,
    //   'threshold': threshold,
    // });
  }

  /// Validate if project can afford an expense
  Future<bool> canAffordExpense(String projectId, double amount) async {
    try {
      final project = await getProjectCorpusInfo(projectId);
      return project?.canAfford(amount) ?? false;
    } catch (e) {
      print('Error checking if project can afford expense: $e');
      return false;
    }
  }
}