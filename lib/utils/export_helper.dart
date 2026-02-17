import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/transaction_model.dart';
import 'date_formatter.dart';
import 'currency_formatter.dart';

class ExportHelper {
  static Future<void> exportToCSV(List<TransactionModel> transactions) async {
    // Prepare CSV data
    List<List<dynamic>> rows = [
      ['Date', 'Category', 'Description', 'Type', 'Amount'],
    ];

    for (var transaction in transactions) {
      rows.add([
        DateFormatter.formatDate(transaction.date),
        transaction.category,
        transaction.description,
        transaction.type,
        transaction.amount.toStringAsFixed(2),
      ]);
    }

    // Convert to CSV
    String csv = const ListToCsvConverter().convert(rows);

    // Save to file
    final directory = await getApplicationDocumentsDirectory();
    final path =
        '${directory.path}/transactions_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File(path);
    await file.writeAsString(csv);

    // Share the file
    await Share.shareXFiles(
      [XFile(path)],
      subject: 'Transaction Export',
      text: 'Here are your exported transactions',
    );
  }

  static Future<String> generateSummaryText(
    List<TransactionModel> transactions,
    DateTime start,
    DateTime end,
  ) async {
    double totalIncome = 0;
    double totalExpense = 0;
    Map<String, double> categoryTotals = {};

    for (var transaction in transactions) {
      if (transaction.isIncome) {
        totalIncome += transaction.amount;
      } else {
        totalExpense += transaction.amount;
        categoryTotals[transaction.category] =
            (categoryTotals[transaction.category] ?? 0) + transaction.amount;
      }
    }

    final balance = totalIncome - totalExpense;

    StringBuffer summary = StringBuffer();
    summary.writeln('Transaction Summary');
    summary.writeln(
        'Period: ${DateFormatter.formatDate(start)} - ${DateFormatter.formatDate(end)}');
    summary.writeln('');
    summary.writeln('Total Income: ${CurrencyFormatter.format(totalIncome)}');
    summary.writeln('Total Expense: ${CurrencyFormatter.format(totalExpense)}');
    summary.writeln('Balance: ${CurrencyFormatter.format(balance)}');
    summary.writeln('');
    summary.writeln('Expenses by Category:');

    var sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    for (var entry in sortedCategories) {
      summary
          .writeln('  ${entry.key}: ${CurrencyFormatter.format(entry.value)}');
    }

    return summary.toString();
  }
}
