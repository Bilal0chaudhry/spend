// lib/providers/expense_provider.dart

import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/expense.dart';

const _kStorageKey = 'spend_expenses';
const _uuid = Uuid();

class ExpenseProvider extends ChangeNotifier {
  List<Expense> _expenses = [];
  bool _isLoaded = false;

  List<Expense> get expenses => List.unmodifiable(_expenses);
  bool get isLoaded => _isLoaded;

  // ── Totals ──────────────────────────────────────────────────────────────────

  double get totalSpent => _expenses.fold(0, (s, e) => s + e.amount);

  double get thisMonthSpent {
    final now = DateTime.now();
    return _expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0, (s, e) => s + e.amount);
  }

  Map<Category, double> get byCategory {
    final map = <Category, double>{};
    for (final e in _expenses) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    return map;
  }

  // ── Filtered list ────────────────────────────────────────────────────────────

  List<Expense> filtered({
    Category? category,
    DateTime? from,
    DateTime? to,
    String? query,
  }) {
    return _expenses.where((e) {
      if (category != null && e.category != category) {
        return false;
      }
      if (from != null && e.date.isBefore(from)) {
        return false;
      }
      if (to != null && e.date.isAfter(to.add(const Duration(days: 1)))) {
        return false;
      }
      if (query != null && query.isNotEmpty) {
        final q = query.toLowerCase();
        if (!e.title.toLowerCase().contains(q) &&
            !(e.notes?.toLowerCase().contains(q) ?? false)) {
          return false;
        }
      }
      return true;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // ── CRUD ─────────────────────────────────────────────────────────────────────

  Future<void> addExpense({
    required String title,
    required double amount,
    required Category category,
    required DateTime date,
    String? notes,
  }) async {
    _expenses.add(Expense(
      id: _uuid.v4(),
      title: title,
      amount: amount,
      category: category,
      date: date,
      notes: notes?.isEmpty == true ? null : notes,
    ));
    _sort();
    await _persist();
    notifyListeners();
  }

  Future<void> updateExpense(Expense updated) async {
    final idx = _expenses.indexWhere((e) => e.id == updated.id);
    if (idx == -1) {
      return;
    }
    _expenses[idx] = updated;
    _sort();
    await _persist();
    notifyListeners();
  }

  Future<void> deleteExpense(String id) async {
    _expenses.removeWhere((e) => e.id == id);
    await _persist();
    notifyListeners();
  }

  // ── Persistence ───────────────────────────────────────────────────────────────

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kStorageKey);
    if (raw != null && raw.isNotEmpty) {
      _expenses = Expense.listFromJson(raw);
      _sort();
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kStorageKey, Expense.listToJson(_expenses));
  }

  void _sort() => _expenses.sort((a, b) => b.date.compareTo(a.date));
}