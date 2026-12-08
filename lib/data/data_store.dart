import '../models/category.dart';
import '../models/ledger_entry.dart';
import '../models/wallet.dart';

abstract class DataStore {
  Stream<List<Wallet>> watchWallets();
  Stream<List<Category>> watchCategories();
  Stream<List<LedgerEntry>> watchEntries();

  Future<void> seedIfEmpty();

  Future<void> upsertWallet(Wallet wallet);
  Future<void> deleteWallet(String id);

  Future<void> upsertCategory(Category category);
  Future<void> deleteCategory(String id);

  Future<void> upsertEntry(LedgerEntry entry);
  Future<void> deleteEntry(String id);
}
