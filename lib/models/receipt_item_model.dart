class ReceiptItemModel {
  final int? id;
  final int? transactionId;
  final String name;
  final double quantity;
  final double pricePerUnit;
  final double total;

  ReceiptItemModel({
    this.id,
    this.transactionId,
    required this.name,
    required this.quantity,
    required this.pricePerUnit,
    required this.total,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'transactionId': transactionId,
      'name': name,
      'quantity': quantity,
      'pricePerUnit': pricePerUnit,
      'total': total,
    };
  }

  factory ReceiptItemModel.fromMap(Map<String, dynamic> map) {
    return ReceiptItemModel(
      id: map['id'],
      transactionId: map['transactionId'],
      name: map['name'],
      quantity: map['quantity'],
      pricePerUnit: map['pricePerUnit'],
      total: map['total'],
    );
  }

  ReceiptItemModel copyWith({
    int? id,
    int? transactionId,
    String? name,
    double? quantity,
    double? pricePerUnit,
    double? total,
  }) {
    return ReceiptItemModel(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      pricePerUnit: pricePerUnit ?? this.pricePerUnit,
      total: total ?? this.total,
    );
  }
}
