import 'package:flutter_test/flutter_test.dart';
import 'package:thu_chi/data/seed_data.dart';
import 'package:thu_chi/models/category.dart';

void main() {
  test('seed categories include Vietnamese income and expense defaults', () {
    final cats = defaultCategories(now: DateTime(2026, 1, 1));
    expect(cats.where((c) => c.type == CategoryType.income).length, greaterThanOrEqualTo(5));
    expect(cats.where((c) => c.type == CategoryType.expense).length, greaterThanOrEqualTo(8));
    expect(cats.any((c) => c.name == 'Ăn uống'), isTrue);
    expect(cats.any((c) => c.name == 'Lương'), isTrue);
  });

  test('default wallets include cash and bank', () {
    final wallets = defaultWallets(now: DateTime(2026, 1, 1));
    expect(wallets.map((w) => w.name), containsAll(['Tiền mặt', 'Tài khoản ngân hàng']));
  });
}
