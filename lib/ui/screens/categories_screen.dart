import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/category.dart';
import '../../state/app_controller.dart';
import '../theme.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final income = app.categories.where((c) => c.type == CategoryType.income);
    final expense = app.categories.where((c) => c.type == CategoryType.expense);

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          _Section(
            title: 'Khoản thu',
            color: AppTheme.income,
            categories: List<Category>.from(income),
            onEdit: (c) => _openForm(context, category: c),
            onDelete: (c) => _delete(context, c),
          ),
          const SizedBox(height: 16),
          _Section(
            title: 'Khoản chi',
            color: AppTheme.expense,
            categories: List<Category>.from(expense),
            onEdit: (c) => _openForm(context, category: c),
            onDelete: (c) => _delete(context, c),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Danh mục'),
      ),
    );
  }

  Future<void> _delete(BuildContext context, Category category) async {
    final app = context.read<AppController>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xoá danh mục?'),
        content: Text('Xoá "${category.name}"?'),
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
    );
    if (ok == true) await app.deleteCategory(category.id);
  }

  Future<void> _openForm(BuildContext context, {Category? category}) async {
    final app = context.read<AppController>();
    final nameCtrl = TextEditingController(text: category?.name ?? '');
    var type = category?.type ?? CategoryType.expense;
    final formKey = GlobalKey<FormState>();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: StatefulBuilder(
            builder: (ctx, setModal) {
              return Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      category == null ? 'Thêm danh mục' : 'Sửa danh mục',
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'Tên danh mục'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Nhập tên' : null,
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<CategoryType>(
                      segments: const [
                        ButtonSegment(
                          value: CategoryType.expense,
                          label: Text('Chi'),
                        ),
                        ButtonSegment(
                          value: CategoryType.income,
                          label: Text('Thu'),
                        ),
                      ],
                      selected: {type},
                      onSelectionChanged: category?.isDefault == true
                          ? null
                          : (s) => setModal(() => type = s.first),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        if (!formKey.currentState!.validate()) return;
                        Navigator.pop(ctx, true);
                      },
                      child: const Text('Lưu'),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );

    if (saved == true) {
      await app.saveCategory(
        Category(
          id: category?.id ?? '',
          name: nameCtrl.text.trim(),
          type: type,
          icon: category?.icon ?? 'category',
          isDefault: category?.isDefault ?? false,
        ),
      );
    }
    nameCtrl.dispose();
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.color,
    required this.categories,
    required this.onEdit,
    required this.onDelete,
  });

  final String title;
  final Color color;
  final List<Category> categories;
  final ValueChanged<Category> onEdit;
  final ValueChanged<Category> onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            ...categories.map(
              (c) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(c.name),
                subtitle: c.isDefault ? const Text('Mặc định') : null,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => onEdit(c),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      onPressed: () => onDelete(c),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
