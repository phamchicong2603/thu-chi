import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/ledger_entry.dart';
import '../../state/app_controller.dart';
import '../format.dart';
import '../theme.dart';
import '../widgets/money_text.dart';
import 'entry_form_screen.dart';

class LedgerScreen extends StatelessWidget {
  const LedgerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final now = DateTime.now();
    final monthEntries = app.entriesForMonth(now.year, now.month);
    final report = app.reportFor(now.year, now.month);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tháng ${now.month}/${now.year}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _Stat(
                          label: 'Thu',
                          value: report.totalIncome,
                          income: true,
                        ),
                      ),
                      Expanded(
                        child: _Stat(
                          label: 'Chi',
                          value: report.totalExpense,
                          income: false,
                        ),
                      ),
                      Expanded(
                        child: _Stat(
                          label: 'Số dư ví',
                          value: app.totalBalance,
                          income: app.totalBalance >= 0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Giao dịch gần đây',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ),
        Expanded(
          child: monthEntries.isEmpty
              ? const Center(
                  child: Text('Chưa có giao dịch. Nhấn + để thêm thu/chi.'),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  itemCount: monthEntries.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final entry = monthEntries[index];
                    final category = app.categoryById(entry.categoryId);
                    final wallet = app.walletById(entry.walletId);
                    final isIncome = entry.type == EntryType.income;
                    return Dismissible(
                      key: ValueKey(entry.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: AppTheme.expense.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.delete, color: AppTheme.expense),
                      ),
                      confirmDismiss: (_) async {
                        return await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Xoá giao dịch?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text('Huỷ'),
                                  ),
                                  FilledButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text('Xoá'),
                                  ),
                                ],
                              ),
                            ) ??
                            false;
                      },
                      onDismissed: (_) => app.deleteEntry(entry.id),
                      child: Card(
                        child: ListTile(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => EntryFormScreen(entry: entry),
                              ),
                            );
                          },
                          leading: CircleAvatar(
                            backgroundColor: (isIncome
                                    ? AppTheme.income
                                    : AppTheme.expense)
                                .withValues(alpha: 0.15),
                            child: Icon(
                              isIncome
                                  ? Icons.arrow_downward
                                  : Icons.arrow_upward,
                              color:
                                  isIncome ? AppTheme.income : AppTheme.expense,
                            ),
                          ),
                          title: Text(category?.name ?? 'Không rõ danh mục'),
                          subtitle: Text(
                            '${wallet?.name ?? 'Ví'} · ${formatDate(entry.occurredAt)}'
                            '${entry.note.isEmpty ? '' : ' · ${entry.note}'}',
                          ),
                          trailing: MoneyText(
                            entry.amount,
                            income: isIncome,
                            signed: true,
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.income,
  });

  final String label;
  final double value;
  final bool income;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.black54)),
        const SizedBox(height: 4),
        MoneyText(
          value,
          income: income,
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ],
    );
  }
}
