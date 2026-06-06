// lib/models/expense.dart

import 'dart:convert';

enum Category { food, transport, utilities, shopping, health, entertainment, other }

extension CategoryExtension on Category {
  String get label {
    switch (this) {
      case Category.food:         return 'Food';
      case Category.transport:    return 'Transport';
      case Category.utilities:    return 'Utilities';
      case Category.shopping:     return 'Shopping';
      case Category.health:       return 'Health';
      case Category.entertainment:return 'Entertainment';
      case Category.other:        return 'Other';
    }
  }

  String get emoji {
    switch (this) {
      case Category.food:         return '🍽️';
      case Category.transport:    return '🚗';
      case Category.utilities:    return '⚡';
      case Category.shopping:     return '🛍️';
      case Category.health:       return '💊';
      case Category.entertainment:return '🎬';
      case Category.other:        return '📦';
    }
  }
}

class Expense {
  final String id;
  final String title;
  final double amount;
  final Category category;
  final DateTime date;
  final String? notes;

  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.notes,
  });

  Expense copyWith({
    String? title,
    double? amount,
    Category? category,
    DateTime? date,
    String? notes,
  }) {
    return Expense(
      id: id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'category': category.name,
        'date': date.toIso8601String(),
        'notes': notes,
      };

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        id: json['id'] as String,
        title: json['title'] as String,
        amount: (json['amount'] as num).toDouble(),
        category: Category.values.firstWhere((c) => c.name == json['category']),
        date: DateTime.parse(json['date'] as String),
        notes: json['notes'] as String?,
      );

  static List<Expense> listFromJson(String source) =>
      (jsonDecode(source) as List)
          .map((e) => Expense.fromJson(e as Map<String, dynamic>))
          .toList();

  static String listToJson(List<Expense> list) =>
      jsonEncode(list.map((e) => e.toJson()).toList());
}