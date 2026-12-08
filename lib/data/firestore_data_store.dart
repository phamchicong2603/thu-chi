import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../models/category.dart';
import '../models/ledger_entry.dart';
import '../models/wallet.dart';
import 'data_store.dart';
import 'seed_data.dart';

class FirestoreDataStore implements DataStore {
  FirestoreDataStore({
    required this.uid,
    FirebaseFirestore? firestore,
  }) : _db = firestore ?? FirebaseFirestore.instance;

  final String uid;
  final FirebaseFirestore _db;
  final _uuid = const Uuid();

  CollectionReference<Map<String, dynamic>> get _wallets =>
      _db.collection('users').doc(uid).collection('wallets');
  CollectionReference<Map<String, dynamic>> get _categories =>
      _db.collection('users').doc(uid).collection('categories');
  CollectionReference<Map<String, dynamic>> get _entries =>
      _db.collection('users').doc(uid).collection('entries');
  DocumentReference<Map<String, dynamic>> get _meta =>
      _db.collection('users').doc(uid);

  @override
  Stream<List<Wallet>> watchWallets() {
    return _wallets.orderBy('name').snapshots().map(
          (snap) => snap.docs
              .map((d) => Wallet.fromMap(d.id, d.data()))
              .toList(growable: false),
        );
  }

  @override
  Stream<List<Category>> watchCategories() {
    return _categories.snapshots().map((snap) {
      final list =
          snap.docs.map((d) => Category.fromMap(d.id, d.data())).toList();
      list.sort((a, b) {
        final byType = a.type.index.compareTo(b.type.index);
        if (byType != 0) return byType;
        return a.name.compareTo(b.name);
      });
      return list;
    });
  }

  @override
  Stream<List<LedgerEntry>> watchEntries() {
    return _entries.orderBy('occurredAt', descending: true).snapshots().map(
          (snap) => snap.docs
              .map((d) => LedgerEntry.fromMap(d.id, d.data()))
              .toList(growable: false),
        );
  }

  @override
  Future<void> seedIfEmpty() async {
    final meta = await _meta.get();
    if (meta.data()?['seeded'] == true) return;

    final wallets = await _wallets.limit(1).get();
    final categories = await _categories.limit(1).get();
    if (wallets.docs.isNotEmpty || categories.docs.isNotEmpty) {
      await _meta.set({'seeded': true}, SetOptions(merge: true));
      return;
    }

    final now = DateTime.now();
    final batch = _db.batch();
    for (final w in defaultWallets(now: now)) {
      batch.set(_wallets.doc(w.id), w.toMap());
    }
    for (final c in defaultCategories(now: now)) {
      batch.set(_categories.doc(c.id), c.toMap());
    }
    batch.set(
      _meta,
      {
        'seeded': true,
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
      },
      SetOptions(merge: true),
    );
    await batch.commit();
  }

  @override
  Future<void> upsertWallet(Wallet wallet) async {
    final id = wallet.id.isEmpty ? _uuid.v4() : wallet.id;
    final now = DateTime.now();
    final existing = await _wallets.doc(id).get();
    final data = wallet
        .copyWith(
          id: id,
          createdAt: existing.exists
              ? Wallet.fromMap(id, existing.data()!).createdAt
              : now,
          updatedAt: now,
        )
        .toMap();
    await _wallets.doc(id).set(data, SetOptions(merge: true));
  }

  @override
  Future<void> deleteWallet(String id) => _wallets.doc(id).delete();

  @override
  Future<void> upsertCategory(Category category) async {
    final id = category.id.isEmpty ? _uuid.v4() : category.id;
    final now = DateTime.now();
    final existing = await _categories.doc(id).get();
    final data = category
        .copyWith(
          id: id,
          createdAt: existing.exists
              ? Category.fromMap(id, existing.data()!).createdAt
              : now,
          updatedAt: now,
        )
        .toMap();
    await _categories.doc(id).set(data, SetOptions(merge: true));
  }

  @override
  Future<void> deleteCategory(String id) => _categories.doc(id).delete();

  @override
  Future<void> upsertEntry(LedgerEntry entry) async {
    final id = entry.id.isEmpty ? _uuid.v4() : entry.id;
    final now = DateTime.now();
    final existing = await _entries.doc(id).get();
    final data = entry
        .copyWith(
          id: id,
          createdAt: existing.exists
              ? LedgerEntry.fromMap(id, existing.data()!).createdAt
              : now,
          updatedAt: now,
        )
        .toMap();
    await _entries.doc(id).set(data, SetOptions(merge: true));
  }

  @override
  Future<void> deleteEntry(String id) => _entries.doc(id).delete();
}
