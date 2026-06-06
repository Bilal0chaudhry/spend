// lib/screens/list_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../theme/app_theme.dart';
import '../validation/category_chips.dart';
import '../widgets/expense_form_sheet.dart';
import '../widgets/expense_title.dart';

class ListScreen extends StatefulWidget {
  const ListScreen({super.key});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  final _searchCtrl = TextEditingController();
  Category? _categoryFilter;
  DateTime? _from;
  DateTime? _to;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isFrom) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom ? (_from ?? DateTime.now()) : (_to ?? DateTime.now()),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() => isFrom ? _from = picked : _to = picked);
  }

  void _confirmDelete(BuildContext context, Expense e) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: context.colors.card,
        title: const Text('Delete expense?'),
        content: Text('This will remove "${e.title}" permanently.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              context.read<ExpenseProvider>().deleteExpense(e.id);
              Navigator.pop(context);
            },
            child:
                Text('Delete', style: TextStyle(color: Colors.red.shade400)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dateFmt = DateFormat('dd/MM/yyyy');
    final expenses = context.watch<ExpenseProvider>().filtered(
          category: _categoryFilter,
          from: _from,
          to: _to,
          query: _query,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Search expenses',
              prefixIcon: Icon(Icons.search, color: c.muted, size: 20),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.close, color: c.muted, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
            ),
          ),
        ),

        // Category chips
        CategoryChips(
          selected: _categoryFilter,
          onChanged: (cat) => setState(() => _categoryFilter = cat),
        ),
        const SizedBox(height: 12),

        // Date range
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: _DatePicker(
                  label: _from != null ? dateFmt.format(_from!) : 'dd/mm/yyyy',
                  onTap: () => _pickDate(true),
                  hasValue: _from != null,
                  onClear: () => setState(() => _from = null),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DatePicker(
                  label: _to != null ? dateFmt.format(_to!) : 'dd/mm/yyyy',
                  onTap: () => _pickDate(false),
                  hasValue: _to != null,
                  onClear: () => setState(() => _to = null),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // List
        Expanded(
          child: expenses.isEmpty
              ? Center(
                  child: Text(
                    'No expenses yet. Tap + to add one.',
                    style: context.txt.bodyMedium,
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  itemCount: expenses.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (ctx, i) {
                    final e = expenses[i];
                    return ExpenseTile(
                      expense: e,
                      onEdit: () => ExpenseFormSheet.show(ctx, expense: e),
                      onDelete: () => _confirmDelete(ctx, e),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _DatePicker extends StatelessWidget {
  final String label;
  final bool hasValue;
  final VoidCallback onTap;
  final VoidCallback onClear;

  const _DatePicker({
    required this.label,
    required this.hasValue,
    required this.onTap,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: context.txt.bodyLarge?.copyWith(
                      color: hasValue ? context.colors.text : c.muted)),
            ),
            if (hasValue)
              GestureDetector(
                onTap: onClear,
                child: Icon(Icons.close, size: 16, color: c.muted),
              )
            else
              Icon(Icons.calendar_today_outlined, size: 16, color: c.muted),
          ],
        ),
      ),
    );
  }
}