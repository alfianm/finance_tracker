import 'package:flutter/material.dart';

class CategoryStyle {
  static const Map<String, IconData> iconOptions = {
    'food': Icons.restaurant_rounded,
    'transport': Icons.directions_car_rounded,
    'shopping': Icons.shopping_bag_rounded,
    'bills': Icons.receipt_long_rounded,
    'home': Icons.home_rounded,
    'health': Icons.favorite_rounded,
    'education': Icons.school_rounded,
    'entertainment': Icons.movie_rounded,
    'salary': Icons.payments_rounded,
    'business': Icons.work_rounded,
    'gift': Icons.card_giftcard_rounded,
    'investment': Icons.trending_up_rounded,
  };

  static const Map<String, String> iconLabels = {
    'food': 'Food',
    'transport': 'Transport',
    'shopping': 'Shopping',
    'bills': 'Bills',
    'home': 'Home',
    'health': 'Health',
    'education': 'Education',
    'entertainment': 'Entertainment',
    'salary': 'Salary',
    'business': 'Business',
    'gift': 'Gift',
    'investment': 'Investment',
  };

  static const List<int> colorOptions = [
    0xFFE53935,
    0xFFFF7043,
    0xFFFFB300,
    0xFF43A047,
    0xFF00ACC1,
    0xFF1E88E5,
    0xFF5E35B1,
    0xFFD81B60,
    0xFF546E7A,
    0xFF111827,
  ];

  static IconData iconFor(String? iconCode) {
    return iconOptions[iconCode] ?? Icons.category_rounded;
  }

  static Color colorFor(int? colorValue) {
    return Color(colorValue ?? 0xFF546E7A);
  }

  static String labelFor(String iconCode) {
    return iconLabels[iconCode] ?? 'Category';
  }
}
