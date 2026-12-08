import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/category.dart';
import '../../models/ledger_entry.dart';
import '../../state/app_controller.dart';
import '../format.dart';
import '../theme.dart';

class EntryFormScreen extends StatefulWidget {
  const EntryFormScreen({super.key, this.entry});

  final LedgerEntry? entry;

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();

  late EntryType _type;
  String? _categoryId;
  String? _walletId;
  late DateTime _occurredAt;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    _type = e?.type ?? EntryType.expense;
    _categoryId = e?.categoryId;
    _walletId = e?.walletId;
    _occurredAt = e?.occurredAt ?? DateTime.now();
    if (e != null) {
      _amount.text = e.amount.round().toString();
      _note.text = e.note;
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'Chọn ngày',
      cancelText: 'Huỷ',
      confirmText: 'Chọn',
    );
    if (date == null) return;
    setState(() {
      _occurredAt = DateTime(
        date.year,
        date.month,
        date.day,
        _occurredAt.hour,
        _occurredAt.minute,
      );
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final app = context.read<AppController>();
    if (_categoryId == null || _walletId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chọn danh mục và ví')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final amount = double.parse(_amount.text.replaceAll('.', '').replaceAll(',', ''));
      await app.saveEntry(
        LedgerEntry(
          id: widget.entry?.id ?? '',
          type: _type,
          amount: amount,
          categoryId: _categoryId!,
          walletId: _walletId!,
          occurredAt: _occurredAt,
          note: _note.text.trim(),
        ),
      );
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không lưu được: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final cats = app.categories
        .where(
          (c) =>
              (_type == EntryType.income && c.type == CategoryType.income) ||
              (_type == EntryType.expense && c.type == CategoryType.expense),
        )
        .toList();
    if (_categoryId != null && !cats.any((c) => c.id == _categoryId)) {
      _categoryId = cats.isEmpty ? null : cats.first.id;
    }
    _categoryId ??= cats.isEmpty ? null : cats.first.id;
    _walletId ??= app.wallets.isEmpty ? null : app.wallets.first.id;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.entry == null ? 'Thêm giao dịch' : 'Sửa giao dịch'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SegmentedButton<EntryType>(
                segments: const [
                  ButtonSegment(
                    value: EntryType.expense,
                    label: Text('Chi'),
                    icon: Icon(Icons.arrow_upward),
                  ),
                  ButtonSegment(
                    value: EntryType.income,
                    label: Text('Thu'),
                    icon: Icon(Icons.arrow_downward),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (s) {
                  setState(() {
                    _type = s.first;
                    _categoryId = null;
                  });
                },
                style: ButtonStyle(
                  foregroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return _type == EntryType.income
                          ? AppTheme.income
                          : AppTheme.expense;
                    }
                    return null;
                  }),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amount,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Số tiền (VND)',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Nhập số tiền';
                  final n = int.tryParse(v);
                  if (n == null || n <= 0) return 'Số tiền không hợp lệ';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                // ignore: deprecated_member_use
                value: _categoryId,
                decoration: const InputDecoration(
                  labelText: 'Danh mục',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: [
                  for (final c in cats)
                    DropdownMenuItem<String>(
                      value: c.id,
                      child: Text(c.name),
                    ),
                ],
                onChanged: (v) => setState(() => _categoryId = v),
                validator: (v) => v == null ? 'Chọn danh mục' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                // ignore: deprecated_member_use
                value: _walletId,
                decoration: const InputDecoration(
                  labelText: 'Ví / tài khoản',
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                ),
                items: [
                  for (final w in app.wallets)
                    DropdownMenuItem<String>(
                      value: w.id,
                      child: Text(w.name),
                    ),
                ],
                onChanged: (v) => setState(() => _walletId = v),
                validator: (v) => v == null ? 'Chọn ví' : null,
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                leading: const Padding(
                  padding: EdgeInsets.only(left: 12),
                  child: Icon(Icons.calendar_today_outlined),
                ),
                title: const Text('Ngày giao dịch'),
                subtitle: Text(formatDate(_occurredAt)),
                trailing: const Icon(Icons.chevron_right),
                onTap: _pickDate,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _note,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Ghi chú',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Lưu'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
