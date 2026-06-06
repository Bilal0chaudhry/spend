// lib/screens/summary_screen.dart

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../theme/app_theme.dart';
import '../validation/spend_card.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  static const _categoryColors = [
    Color(0xFFD4C9B0),
    Color(0xFF8B9E8A),
    Color(0xFF9BB5C8),
    Color(0xFFD4A59A),
    Color(0xFFC8B8D4),
    Color(0xFFD4C98A),
    Color(0xFFBBBBBB),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final c = context.colors;
    final fmt = NumberFormat('#,##0.00');
    final byCategory = provider.byCategory;
    final total = provider.totalSpent;

    // Recent activity — last 5
    final recent = provider.filtered().take(5).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Totals row
          Row(
            children: [
              Expanded(
                child: SpendCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TOTAL SPENT', style: context.txt.labelSmall),
                      const SizedBox(height: 6),
                      Text('\$${fmt.format(provider.totalSpent)}',
                          style: context.txt.displayMedium),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SpendCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('THIS MONTH', style: context.txt.labelSmall),
                      const SizedBox(height: 6),
                      Text('\$${fmt.format(provider.thisMonthSpent)}',
                          style: context.txt.displayMedium),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // By category
          SpendCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('By category', style: context.txt.titleLarge),
                const SizedBox(height: 16),
                if (byCategory.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text(
                        'Add expenses to see your breakdown.',
                        style: context.txt.bodyMedium,
                      ),
                    ),
                  )
                else ...[
                  SizedBox(
                    height: 180,
                    child: Row(
                      children: [
                        // Pie chart
                        Expanded(
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 2,
                              centerSpaceRadius: 36,
                              sections: _buildSections(byCategory, total),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Legend
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: _buildLegend(
                              context, byCategory, fmt, total),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Bars
                  ..._buildBars(context, byCategory, total, c),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Recent activity
          SpendCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Recent activity', style: context.txt.titleLarge),
                const SizedBox(height: 12),
                if (recent.isEmpty)
                  Text('Nothing yet.', style: context.txt.bodyMedium)
                else
                  ...recent.map((e) => _RecentItem(expense: e, fmt: fmt)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildSections(
      Map<Category, double> data, double total) {
    int i = 0;
    return data.entries.map((entry) {
      final pct = total > 0 ? entry.value / total : 0.0;
      return PieChartSectionData(
        color: _categoryColors[i++ % _categoryColors.length],
        value: entry.value,
        title: '${(pct * 100).round()}%',
        radius: 50,
        titleStyle: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A1A1A)),
      );
    }).toList();
  }

  List<Widget> _buildLegend(BuildContext context,
      Map<Category, double> data, NumberFormat fmt, double total) {
    int i = 0;
    return data.entries.map((entry) {
      final color = _categoryColors[i++ % _categoryColors.length];
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                    color: color, borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 6),
            Text(entry.key.label,
                style: context.txt.bodyMedium
                    ?.copyWith(fontSize: 11)),
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildBars(BuildContext context, Map<Category, double> data,
      double total, SpendColors c) {
    int i = 0;
    final fmt = NumberFormat('#,##0.00');
    return data.entries.map((entry) {
      final color = _categoryColors[i++ % _categoryColors.length];
      final pct = total > 0 ? entry.value / total : 0.0;
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${entry.key.emoji}  ${entry.key.label}',
                    style: context.txt.bodyMedium),
                Text('\$${fmt.format(entry.value)}',
                    style: context.txt.titleMedium),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: pct,
                minHeight: 6,
                backgroundColor: c.border,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}

class _RecentItem extends StatelessWidget {
  final Expense expense;
  final NumberFormat fmt;
  const _RecentItem({required this.expense, required this.fmt});

  @override
  Widget build(BuildContext context) {
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(expense.category.emoji,
              style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(expense.title, style: context.txt.titleMedium),
                Text(
                  DateFormat('MMM d').format(expense.date),
                  style: context.txt.bodyMedium,
                ),
              ],
            ),
          ),
          Text('\$${fmt.format(expense.amount)}',
              style: context.txt.titleMedium),
        ],
      ),
    );
  }
}