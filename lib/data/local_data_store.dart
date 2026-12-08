import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/category.dart';
import '../models/ledger_entry.dart';
import '../models/wallet.dart';
import 'data_store.dart';
import 'seed_data.dart';

class LocalDataStore implements DataStore {
  LocalDataStore(this._prefs, {required this.userKey});

  final SharedPreferences _prefs;
  final String userKey;
  final _uuid = const Uuid();

  final _walletsCtrl = StreamController<List<Wallet>>.broadcast();
  final _categoriesCtrl = StreamController<List<Category>>.broadcast();
  final _entriesCtrl = StreamController<List<LedgerEntry>>.broadcast();

  String get _wKey => 'u:$userKey:wallets';
  String get _cKey => 'u:$userKey:categories';
  String get _eKey => 'u:$userKey:entries';
  String get _seedKey => 'u:$userKey:seeded';

  Future<void> init() async {
    _emitAll();
  }

  void _emitAll() {
    _walletsCtrl.add(_readWallets());
    _categoriesCtrl.add(_readCategories());
    _entriesCtrl.add(_readEntries());
  }

  List<Wallet> _readWallets() {
    final raw = _prefs.getString(_wKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) {
          final map = Map<String, dynamic>.from(e as Map);
          return Wallet.fromMap(map['id'] as String, map);
        })
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  List<Category> _readCategories() {
    final raw = _prefs.getString(_cKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) {
          final map = Map<String, dynamic>.from(e as Map);
          return Category.fromMap(map['id'] as String, map);
        })
        .toList()
      ..sort((a, b) {
        final byType = a.type.index.compareTo(b.type.index);
        if (byType != 0) return byType;
        return a.name.compareTo(b.name);
      });
  }

  List<LedgerEntry> _readEntries() {
    final raw = _prefs.getString(_eKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) {
          final map = Map<String, dynamic>.from(e as Map);
          return LedgerEntry.fromMap(map['id'] as String, map);
        })
        .toList()
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
  }

  Future<void> _writeWallets(List<Wallet> items) async {
    final encoded = jsonEncode(
      items.map((w) => {'id': w.id, ...w.toMap()}).toList(),
    );
    await _prefs.setString(_wKey, encoded);
    _walletsCtrl.add(_readWallets());
  }

  Future<void> _writeCategories(List<Category> items) async {
    final encoded = jsonEncode(
      items.map((c) => {'id': c.id, ...c.toMap()}).toList(),
    );
    await _prefs.setString(_cKey, encoded);
    _categoriesCtrl.add(_readCategories());
  }

  Future<void> _writeEntries(List<LedgerEntry> items) async {
    final encoded = jsonEncode(
      items.map((e) => {'id': e.id, ...e.toMap()}).toList(),
    );
    await _prefs.setString(_eKey, encoded);
    _entriesCtrl.add(_readEntries());
  }

  @override
  Stream<List<Wallet>> watchWallets() async* {
    yield _readWallets();
    yield* _walletsCtrl.stream;
  }

  @override
  Stream<List<Category>> watchCategories() async* {
    yield _readCategories();
    yield* _categoriesCtrl.stream;
  }

  @override
  Stream<List<LedgerEntry>> watchEntries() async* {
    yield _readEntries();
    yield* _entriesCtrl.stream;
  }

  @override
  Future<void> seedIfEmpty() async {
    if (_prefs.getBool(_seedKey) == true) return;
    final now = DateTime.now();
    await _writeWallets(defaultWallets(now: now));
    await _writeCategories(defaultCategories(now: now));
    await _prefs.setBool(_seedKey, true);
  }

  @override
  Future<void> upsertWallet(Wallet wallet) async {
    final items = _readWallets();
    final id = wallet.id.isEmpty ? _uuid.v4() : wallet.id;
    final next = wallet.copyWith(id: id, updatedAt: DateTime.now());
    final idx = items.indexWhere((w) => w.id == id);
    if (idx >= 0) {
      items[idx] = next;
    } else {
      items.add(next.copyWith(createdAt: DateTime.now()));
    }
    await _writeWallets(items);
  }

  @override
  Future<void> deleteWallet(String id) async {
    final items = _readWallets()..removeWhere((w) => w.id == id);
    await _writeWallets(items);
  }

  @override
  Future<void> upsertCategory(Category category) async {
    final items = _readCategories();
    final id = category.id.isEmpty ? _uuid.v4() : category.id;
    final next = category.copyWith(id: id, updatedAt: DateTime.now());
    final idx = items.indexWhere((c) => c.id == id);
    if (idx >= 0) {
      items[idx] = next;
    } else {
      items.add(next.copyWith(createdAt: DateTime.now()));
    }
    await _writeCategories(items);
  }

  @override
  Future<void> deleteCategory(String id) async {
    final items = _readCategories()..removeWhere((c) => c.id == id);
    await _writeCategories(items);
  }

  @override
  Future<void> upsertEntry(LedgerEntry entry) async {
    final items = _readEntries();
    final id = entry.id.isEmpty ? _uuid.v4() : entry.id;
    final next = entry.copyWith(id: id, updatedAt: DateTime.now());
    final idx = items.indexWhere((e) => e.id == id);
    if (idx >= 0) {
      items[idx] = next;
    } else {
      items.add(next.copyWith(createdAt: DateTime.now()));
    }
    await _writeEntries(items);
  }

  @override
  Future<void> deleteEntry(String id) async {
    final items = _readEntries()..removeWhere((e) => e.id == id);
    await _writeEntries(items);
  }

  Future<void> dispose() async {
    await _walletsCtrl.close();
    await _categoriesCtrl.close();
    await _entriesCtrl.close();
  }
}
