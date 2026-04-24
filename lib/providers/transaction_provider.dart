import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/transaction_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionService _transactionService = TransactionService();
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;
  String _filter = 'all'; // 'all', 'income', 'expense'

  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String get filter => _filter;

  List<TransactionModel> get filteredTransactions {
    if (_filter == 'all') return _transactions;
    return _transactions.where((t) => t.type == _filter).toList();
  }

  double get totalIncome {
    return _transactions
        .where((t) => t.type == 'income')
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalExpenses {
    return _transactions
        .where((t) => t.type == 'expense')
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get netIncome => totalIncome - totalExpenses;

  Future<void> loadTransactions() async {
    _isLoading = true;
    notifyListeners();

    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        _transactionService.getTransactions(user.uid).listen((transactions) {
          _transactions = transactions;
          notifyListeners();
        });
      }
    } catch (e) {
      print('Error loading transactions: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTransaction({
    required String type,
    required double amount,
    required String category,
    required String description,
    required DateTime date,
  }) async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        String transactionId = DateTime.now().millisecondsSinceEpoch.toString();
        TransactionModel transaction = TransactionModel(
          id: transactionId,
          type: type,
          amount: amount,
          category: category,
          description: description,
          date: date,
          userId: user.uid,
        );

        await _transactionService.addTransaction(transaction);
      }
    } catch (e) {
      print('Error adding transaction: $e');
    }
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    try {
      await _transactionService.updateTransaction(transaction);
    } catch (e) {
      print('Error updating transaction: $e');
    }
  }

  Future<void> deleteTransaction(String transactionId) async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await _transactionService.deleteTransaction(user.uid, transactionId);
      }
    } catch (e) {
      print('Error deleting transaction: $e');
    }
  }

  void setFilter(String filter) {
    _filter = filter;
    notifyListeners();
  }

  Map<String, double> getMonthlyData() {
    Map<String, double> monthlyData = {};
    
    for (var transaction in _transactions) {
      String monthKey = '${transaction.date.year}-${transaction.date.month.toString().padLeft(2, '0')}';
      
      if (!monthlyData.containsKey(monthKey)) {
        monthlyData[monthKey] = 0.0;
      }
      
      if (transaction.type == 'income') {
        monthlyData[monthKey] += transaction.amount;
      } else {
        monthlyData[monthKey] -= transaction.amount;
      }
    }
    
    return monthlyData;
  }
}
