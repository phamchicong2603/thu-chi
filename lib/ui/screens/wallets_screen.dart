import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/wallet.dart';
import '../../state/app_controller.dart';
import '../widgets/money_text.dart';

class WalletsScreen extends StatelessWidget {
  const WalletsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    return Scaffold(
      body: app.wallets.isEmpty
          ? const Center(child: Text('Chưa có ví. Thêm ví để bắt đầu.'))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: app.wallets.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final wallet = app.wallets[index];
                final balance = app.walletBalance(wallet.id);
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.account_balance_wallet_outlined),
                    ),
                    title: Text(wallet.name),
                    subtitle: Text(
                      wallet.note.isEmpty
                          ? 'Số dư ban đầu: ${wallet.initialBalance.round()}'
                          : wallet.note,
                    ),
                    trailing: MoneyText(balance, income: balance >= 0),
                    onTap: () => _openForm(context, wallet: wallet),
                    onLongPress: () => _delete(context, wallet),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Ví'),
      ),
    );
  }

  Future<void> _delete(BuildContext context, Wallet wallet) async {
    final app = context.read<AppController>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xoá ví?'),
        content: Text('Xoá "${wallet.name}"?'),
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
    if (ok == true) await app.deleteWallet(wallet.id);
  }

  Future<void> _openForm(BuildContext context, {Wallet? wallet}) async {
    final app = context.read<AppController>();
    final nameCtrl = TextEditingController(text: wallet?.name ?? '');
    final balanceCtrl = TextEditingController(
      text: wallet == null ? '0' : wallet.initialBalance.round().toString(),
    );
    final noteCtrl = TextEditingController(text: wallet?.note ?? '');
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
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  wallet == null ? 'Thêm ví' : 'Sửa ví',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Tên ví'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Nhập tên ví' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: balanceCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'-?[0-9]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Số dư ban đầu (VND)',
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Nhập số dư';
                    if (int.tryParse(v) == null) return 'Không hợp lệ';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(labelText: 'Ghi chú'),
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
          ),
        );
      },
    );

    if (saved == true) {
      await app.saveWallet(
        Wallet(
          id: wallet?.id ?? '',
          name: nameCtrl.text.trim(),
          initialBalance: double.parse(balanceCtrl.text),
          note: noteCtrl.text.trim(),
        ),
      );
    }
    nameCtrl.dispose();
    balanceCtrl.dispose();
    noteCtrl.dispose();
  }
}
