import 'receipt_item_model.dart';

class TransactionModel {
  final int? id;
  final double amount;
  final String category;
  final DateTime date;
  final String description;
  final String type; // 'income' or 'expense'
  final String? shopName;
  final String? address;
  final List<ReceiptItemModel> items;

  TransactionModel({
    this.id,
    required this.amount,
    required this.category,
    required this.date,
    required this.description,
    required this.type,
    this.shopName,
    this.address,
    this.items = const [],
  });

  // Convert to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'description': description,
      'type': type,
      'shopName': shopName,
      'address': address,
    };
  }

  // Create from Map
  factory TransactionModel.fromMap(Map<String, dynamic> map,
      {List<ReceiptItemModel> items = const []}) {
    return TransactionModel(
      id: map['id'],
      amount: map['amount'],
      category: map['category'],
      date: DateTime.parse(map['date']),
      description: map['description'],
      type: map['type'],
      shopName: map['shopName'],
      address: map['address'],
      items: items,
    );
  }

  // Copy with method for updates
  TransactionModel copyWith({
    int? id,
    double? amount,
    String? category,
    DateTime? date,
    String? description,
    String? type,
    String? shopName,
    String? address,
    List<ReceiptItemModel>? items,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      description: description ?? this.description,
      type: type ?? this.type,
      shopName: shopName ?? this.shopName,
      address: address ?? this.address,
      items: items ?? this.items,
    );
  }

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';
}
