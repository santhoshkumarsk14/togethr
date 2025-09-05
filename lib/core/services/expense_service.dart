import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/expense_model.dart';
import '../firebase_config.dart';

class ExpenseService {
  static final ExpenseService _instance = ExpenseService._internal();
  factory ExpenseService() => _instance;
  ExpenseService._internal();

  final FirebaseFirestore _firestore = FirebaseConfig.firestore;

  // Get real-time expenses stream for a couple
  Stream<List<ExpenseModel>> getExpensesStream(String coupleId) {
    return _firestore
        .collection('expenses')
        .where('coupleId', isEqualTo: coupleId)
        .where('isDeleted', isEqualTo: false)
        .orderBy('date', descending: true)
        .limit(100)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ExpenseModel.fromFirestore(doc))
            .toList());
  }

  // Add a new expense
  Future<ExpenseModel> addExpense({
    required String title,
    required String description,
    required double amount,
    required ExpenseCategory category,
    required String coupleId,
    required String paidBy,
    required ExpenseSplitType splitType,
    required Map<String, double> splitDetails,
    required DateTime date,
    String? receiptUrl,
    String? location,
  }) async {
    try {
      final now = DateTime.now();
      final expense = ExpenseModel(
        id: '',
        title: title,
        description: description,
        amount: amount,
        category: category,
        coupleId: coupleId,
        paidBy: paidBy,
        splitType: splitType,
        splitDetails: splitDetails,
        date: date,
        receiptUrl: receiptUrl,
        location: location,
        createdAt: now,
        updatedAt: now,
      );
      final docRef = await _firestore.collection('expenses').add(expense.toFirestore());
      final updatedExpense = expense.copyWith(id: docRef.id);
      await docRef.update({'id': docRef.id});
      return updatedExpense;
    } catch (e) {
      throw Exception('Failed to add expense: $e');
    }
  }

  // Update an expense
  Future<ExpenseModel> updateExpense({
    required String expenseId,
    String? title,
    String? description,
    double? amount,
    ExpenseCategory? category,
    String? paidBy,
    ExpenseSplitType? splitType,
    Map<String, double>? splitDetails,
    DateTime? date,
    String? receiptUrl,
    String? location,
  }) async {
    try {
      final docRef = _firestore.collection('expenses').doc(expenseId);
      final doc = await docRef.get();
      if (!doc.exists) throw Exception('Expense not found');
      final current = ExpenseModel.fromFirestore(doc);
      final updated = current.copyWith(
        title: title ?? current.title,
        description: description ?? current.description,
        amount: amount ?? current.amount,
        category: category ?? current.category,
        paidBy: paidBy ?? current.paidBy,
        splitType: splitType ?? current.splitType,
        splitDetails: splitDetails ?? current.splitDetails,
        date: date ?? current.date,
        receiptUrl: receiptUrl ?? current.receiptUrl,
        location: location ?? current.location,
        updatedAt: DateTime.now(),
      );
      await docRef.update(updated.toFirestore());
      return updated;
    } catch (e) {
      throw Exception('Failed to update expense: $e');
    }
  }

  // Delete an expense (soft delete)
  Future<void> deleteExpense(String expenseId) async {
    try {
      await _firestore.collection('expenses').doc(expenseId).update({
        'isDeleted': true,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to delete expense: $e');
    }
  }

  // Get monthly budget summary
  Future<Map<String, dynamic>> getMonthlySummary(String coupleId, int year, int month) async {
    try {
      final start = DateTime(year, month, 1);
      final end = DateTime(year, month + 1, 1);
      final expenses = await _firestore
          .collection('expenses')
          .where('coupleId', isEqualTo: coupleId)
          .where('isDeleted', isEqualTo: false)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .where('date', isLessThan: Timestamp.fromDate(end))
          .get();
      final expenseList = expenses.docs.map((doc) => ExpenseModel.fromFirestore(doc)).toList();
      double total = 0;
      final byCategory = <String, double>{};
      for (final e in expenseList) {
        total += e.amount;
        final cat = e.category.toString().split('.').last;
        byCategory[cat] = (byCategory[cat] ?? 0) + e.amount;
      }
      return {
        'total': total,
        'byCategory': byCategory,
        'count': expenseList.length,
      };
    } catch (e) {
      throw Exception('Failed to get monthly summary: $e');
    }
  }

  // Get recent expenses
  Stream<List<ExpenseModel>> getRecentExpenses(String coupleId, {int limit = 10}) {
    return _firestore
        .collection('expenses')
        .where('coupleId', isEqualTo: coupleId)
        .where('isDeleted', isEqualTo: false)
        .orderBy('date', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ExpenseModel.fromFirestore(doc))
            .toList());
  }
} 