import 'package:flutter/material.dart';

class CategoryModel {
  final int? id;
  final String name;
  final IconData icon;
  final Color color;
  final bool isDefault;

  CategoryModel({
    this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.isDefault = false,
  });

  // Map for icon lookup to avoid tree shaking issues.
  // Add any other icons you use for custom categories here.
  static final Map<int, IconData> _iconMap = {
    Icons.restaurant.codePoint: Icons.restaurant,
    Icons.directions_car.codePoint: Icons.directions_car,
    Icons.shopping_bag.codePoint: Icons.shopping_bag,
    Icons.movie.codePoint: Icons.movie,
    Icons.receipt_long.codePoint: Icons.receipt_long,
    Icons.local_hospital.codePoint: Icons.local_hospital,
    Icons.school.codePoint: Icons.school,
    Icons.account_balance_wallet.codePoint: Icons.account_balance_wallet,
    Icons.trending_up.codePoint: Icons.trending_up,
    Icons.more_horiz.codePoint: Icons.more_horiz,
  };

  static IconData _getIconByCodePoint(int codePoint) {
    return _iconMap[codePoint] ?? Icons.more_horiz; // Default to 'Other' icon
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'iconCode': icon.codePoint,
      'colorValue': color.value,
      'isDefault': isDefault ? 1 : 0,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'],
      name: map['name'],
      icon: _getIconByCodePoint(map['iconCode']),
      color: Color(map['colorValue']),
      isDefault: map['isDefault'] == 1,
    );
  }

  // Predefined categories
  static List<CategoryModel> getDefaultCategories() {
    return [
      CategoryModel(
        name: 'Food & Dining',
        icon: Icons.restaurant,
        color: const Color(0xFFFF6B6B),
        isDefault: true,
      ),
      CategoryModel(
        name: 'Transportation',
        icon: Icons.directions_car,
        color: const Color(0xFF4ECDC4),
        isDefault: true,
      ),
      CategoryModel(
        name: 'Shopping',
        icon: Icons.shopping_bag,
        color: const Color(0xFFFFBE0B),
        isDefault: true,
      ),
      CategoryModel(
        name: 'Entertainment',
        icon: Icons.movie,
        color: const Color(0xFFFF006E),
        isDefault: true,
      ),
      CategoryModel(
        name: 'Bills & Utilities',
        icon: Icons.receipt_long,
        color: const Color(0xFF8338EC),
        isDefault: true,
      ),
      CategoryModel(
        name: 'Healthcare',
        icon: Icons.local_hospital,
        color: const Color(0xFFE63946),
        isDefault: true,
      ),
      CategoryModel(
        name: 'Education',
        icon: Icons.school,
        color: const Color(0xFF457B9D),
        isDefault: true,
      ),
      CategoryModel(
        name: 'Salary',
        icon: Icons.account_balance_wallet,
        color: const Color(0xFF06FFA5),
        isDefault: true,
      ),
      CategoryModel(
        name: 'Investment',
        icon: Icons.trending_up,
        color: const Color(0xFF4CAF50),
        isDefault: true,
      ),
      CategoryModel(
        name: 'Other',
        icon: Icons.more_horiz,
        color: const Color(0xFF95A5A6),
        isDefault: true,
      ),
    ];
  }
}
