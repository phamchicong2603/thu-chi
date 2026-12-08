import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_controller.dart';
import '../format.dart';
import '../theme.dart';
import '../widgets/money_text.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  void _shift(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final report = app.reportFor(_month.year, _month.month);

    final expenseRows = report.byCategoryExpense.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final incomeRows = report.byCategoryIncome.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => _shift(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    formatMonth(_month),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                IconButton(
                  onPressed: () => _shift(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _row(context, 'Tổng thu', report.totalIncome, true),
                const Divider(),
                _row(context, 'Tổng chi', report.totalExpense, false),
                const Divider(),
                _row(
                  context,
                  'Chênh lệch',
                  report.balance.abs(),
                  report.balance >= 0,
                  emphasize: true,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Chi theo danh mục',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
        if (expenseRows.isEmpty)
          const Card(
            child: ListTile(title: Text('Chưa có khoản chi trong tháng')),
          )
        else
          ...expenseRows.map((e) {
            final name = app.categoryById(e.key)?.name ?? 'Khác';
            final pct = report.totalExpense == 0
                ? 0.0
                : e.value / report.totalExpense;
            return Card(
              child: ListTile(
                title: Text(name),
                subtitle: LinearProgressIndicator(
                  value: pct,
                  color: AppTheme.expense,
                  backgroundColor: AppTheme.expense.withValues(alpha: 0.12),
                ),
                trailing: MoneyText(e.value, income: false),
              ),
            );
          }),
        const SizedBox(height: 16),
        Text(
          'Thu theo danh mục',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
        if (incomeRows.isEmpty)
          const Card(
            child: ListTile(title: Text('Chưa có khoản thu trong tháng')),
          )
        else
          ...incomeRows.map((e) {
            final name = app.categoryById(e.key)?.name ?? 'Khác';
            final pct = report.totalIncome == 0
                ? 0.0
                : e.value / report.totalIncome;
            return Card(
              child: ListTile(
                title: Text(name),
                subtitle: LinearProgressIndicator(
                  value: pct,
                  color: AppTheme.income,
                  backgroundColor: AppTheme.income.withValues(alpha: 0.12),
                ),
                trailing: MoneyText(e.value, income: true),
              ),
            );
          }),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    double value,
    bool income, {
    bool emphasize = false,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: emphasize ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ),
        MoneyText(
          value,
          income: income,
          style: emphasize
              ? Theme.of(context).textTheme.titleMedium
              : Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}
