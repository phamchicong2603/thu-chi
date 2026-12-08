import 'dart:async';

import 'package:flutter/foundation.dart' hide Category;
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../data/data_store.dart';
import '../data/firestore_data_store.dart';
import '../data/local_data_store.dart';
import '../models/category.dart';
import '../models/ledger_entry.dart';
import '../models/wallet.dart';
import '../services/auth_service.dart';

class MonthlyReport {
  const MonthlyReport({
    required this.year,
    required this.month,
    required this.totalIncome,
    required this.totalExpense,
    required this.byCategoryIncome,
    required this.byCategoryExpense,
  });

  final int year;
  final int month;
  final double totalIncome;
  final double totalExpense;
  final Map<String, double> byCategoryIncome;
  final Map<String, double> byCategoryExpense;

  double get balance => totalIncome - totalExpense;
}

class AppController extends ChangeNotifier {
  AppController({
    required AuthService authService,
    required SharedPreferences prefs,
  })  : _auth = authService,
        _prefs = prefs;

  final AuthService _auth;
  final SharedPreferences _prefs;

  DataStore? _store;
  StreamSubscription<AppUser?>? _authSub;
  StreamSubscription<List<Wallet>>? _walletsSub;
  StreamSubscription<List<Category>>? _categoriesSub;
  StreamSubscription<List<LedgerEntry>>? _entriesSub;

  AppUser? user;
  bool bootstrapping = true;
  bool busy = false;
  String? error;

  List<Wallet> wallets = [];
  List<Category> categories = [];
  List<LedgerEntry> entries = [];

  bool get isFirebaseMode => kFirebaseEnabled;
  bool get isSignedIn => user != null;

  Future<void> start() async {
    _authSub = _auth.authStateChanges().listen((u) async {
      user = u;
      if (u == null) {
        await _detachStore();
        bootstrapping = false;
        notifyListeners();
        return;
      }
      await _attachStore(u.uid);
      bootstrapping = false;
      notifyListeners();
    });
  }

  Future<void> _attachStore(String uid) async {
    await _detachStore();
    if (kFirebaseEnabled) {
      _store = FirestoreDataStore(uid: uid);
    } else {
      final local = LocalDataStore(_prefs, userKey: uid);
      await local.init();
      _store = local;
    }
    await _store!.seedIfEmpty();
    _walletsSub = _store!.watchWallets().listen((list) {
      wallets = list;
      notifyListeners();
    });
    _categoriesSub = _store!.watchCategories().listen((list) {
      categories = list;
      notifyListeners();
    });
    _entriesSub = _store!.watchEntries().listen((list) {
      entries = list;
      notifyListeners();
    });
  }

  Future<void> _detachStore() async {
    await _walletsSub?.cancel();
    await _categoriesSub?.cancel();
    await _entriesSub?.cancel();
    _walletsSub = null;
    _categoriesSub = null;
    _entriesSub = null;
    final s = _store;
    _store = null;
    wallets = [];
    categories = [];
    entries = [];
    if (s is LocalDataStore) {
      await s.dispose();
    }
  }

  Future<void> signIn(String email, String password) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await _auth.signIn(email: email, password: password);
    } catch (e) {
      error = _friendlyError(e);
      rethrow;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> register(String email, String password, {String? name}) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await _auth.register(
        email: email,
        password: password,
        displayName: name,
      );
    } catch (e) {
      error = _friendlyError(e);
      rethrow;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> saveWallet(Wallet wallet) => _store!.upsertWallet(wallet);
  Future<void> deleteWallet(String id) => _store!.deleteWallet(id);
  Future<void> saveCategory(Category category) =>
      _store!.upsertCategory(category);
  Future<void> deleteCategory(String id) => _store!.deleteCategory(id);
  Future<void> saveEntry(LedgerEntry entry) => _store!.upsertEntry(entry);
  Future<void> deleteEntry(String id) => _store!.deleteEntry(id);

  Category? categoryById(String id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  Wallet? walletById(String id) {
    for (final w in wallets) {
      if (w.id == id) return w;
    }
    return null;
  }

  double walletBalance(String walletId) {
    final wallet = walletById(walletId);
    if (wallet == null) return 0;
    var balance = wallet.initialBalance;
    for (final e in entries) {
      if (e.walletId != walletId) continue;
      balance += e.type == EntryType.income ? e.amount : -e.amount;
    }
    return balance;
  }

  double get totalBalance {
    var sum = 0.0;
    for (final w in wallets) {
      sum += walletBalance(w.id);
    }
    return sum;
  }

  MonthlyReport reportFor(int year, int month) {
    final incomeBy = <String, double>{};
    final expenseBy = <String, double>{};
    var income = 0.0;
    var expense = 0.0;
    for (final e in entries) {
      if (e.occurredAt.year != year || e.occurredAt.month != month) continue;
      if (e.type == EntryType.income) {
        income += e.amount;
        incomeBy[e.categoryId] = (incomeBy[e.categoryId] ?? 0) + e.amount;
      } else {
        expense += e.amount;
        expenseBy[e.categoryId] = (expenseBy[e.categoryId] ?? 0) + e.amount;
      }
    }
    return MonthlyReport(
      year: year,
      month: month,
      totalIncome: income,
      totalExpense: expense,
      byCategoryIncome: incomeBy,
      byCategoryExpense: expenseBy,
    );
  }

  List<LedgerEntry> entriesForMonth(int year, int month) {
    return entries
        .where((e) => e.occurredAt.year == year && e.occurredAt.month == month)
        .toList(growable: false);
  }

  String _friendlyError(Object e) {
    final text = e.toString();
    if (text.contains('email-already-in-use')) {
      return 'Email đã được sử dụng.';
    }
    if (text.contains('wrong-password') || text.contains('invalid-credential')) {
      return 'Email hoặc mật khẩu không đúng.';
    }
    if (text.contains('weak-password')) {
      return 'Mật khẩu quá yếu (tối thiểu 6 ký tự).';
    }
    if (text.contains('invalid-email')) {
      return 'Email không hợp lệ.';
    }
    if (text.contains('network-request-failed')) {
      return 'Không có kết nối mạng.';
    }
    return text.replaceFirst('Exception: ', '');
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _detachStore();
    super.dispose();
  }
}
