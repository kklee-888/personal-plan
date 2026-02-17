import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/database_helper.dart';

class TransactionProvider with ChangeNotifier {
  List<TransactionModel> _transactions = [];
  List<TransactionModel> _filteredTransactions = [];
  String _searchQuery = '';
  String? _filterCategory;
  DateTime? _filterStartDate;
  DateTime? _filterEndDate;

  List<TransactionModel> get transactions => _filteredTransactions;
  String get searchQuery => _searchQuery;
  String? get filterCategory => _filterCategory;

  TransactionProvider() {
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    _transactions = await DatabaseHelper.instance.getAllTransactions();
    _applyFilters();
    notifyListeners();
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    await DatabaseHelper.instance.insertTransaction(transaction);
    await loadTransactions();
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    await DatabaseHelper.instance.updateTransaction(transaction);
    await loadTransactions();
  }

  Future<void> deleteTransaction(int id) async {
    await DatabaseHelper.instance.deleteTransaction(id);
    await loadTransactions();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void setFilterCategory(String? category) {
    _filterCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void setDateRange(DateTime? start, DateTime? end) {
    _filterStartDate = start;
    _filterEndDate = end;
    _applyFilters();
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _filterCategory = null;
    _filterStartDate = null;
    _filterEndDate = null;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredTransactions = _transactions.where((transaction) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesDescription =
            transaction.description.toLowerCase().contains(query);
        final matchesCategory =
            transaction.category.toLowerCase().contains(query);
        if (!matchesDescription && !matchesCategory) return false;
      }

      // Category filter
      if (_filterCategory != null && transaction.category != _filterCategory) {
        return false;
      }

      // Date range filter
      if (_filterStartDate != null && transaction.date.isBefore(_filterStartDate!)) {
        return false;
      }
      if (_filterEndDate != null && transaction.date.isAfter(_filterEndDate!)) {
        return false;
      }

      return true;
    }).toList();
  }

  // Analytics helpers
  Future<double> getTotalIncome(DateTime start, DateTime end) async {
    return await DatabaseHelper.instance.getTotalByType('income', start, end);
  }

  Future<double> getTotalExpense(DateTime start, DateTime end) async {
    return await DatabaseHelper.instance.getTotalByType('expense', start, end);
  }

  Future<Map<String, double>> getCategoryBreakdown(
    DateTime start,
    DateTime end,
    String type,
  ) async {
    return await DatabaseHelper.instance.getCategoryTotals(start, end, type);
  }

  List<TransactionModel> getRecentTransactions(int limit) {
    return _transactions.take(limit).toList();
  }
}
