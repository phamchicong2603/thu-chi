enum EntryType { income, expense }

class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.walletId,
    required this.occurredAt,
    this.note = '',
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final EntryType type;
  final double amount;
  final String categoryId;
  final String walletId;
  final DateTime occurredAt;
  final String note;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  LedgerEntry copyWith({
    String? id,
    EntryType? type,
    double? amount,
    String? categoryId,
    String? walletId,
    DateTime? occurredAt,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LedgerEntry(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      walletId: walletId ?? this.walletId,
      occurredAt: occurredAt ?? this.occurredAt,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'type': type.name,
        'amount': amount,
        'categoryId': categoryId,
        'walletId': walletId,
        'occurredAt': occurredAt.toIso8601String(),
        'note': note,
        'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
        'updatedAt': (updatedAt ?? DateTime.now()).toIso8601String(),
      };

  factory LedgerEntry.fromMap(String id, Map<String, dynamic> map) {
    final typeName = map['type'] as String? ?? 'expense';
    return LedgerEntry(
      id: id,
      type: typeName == 'income' ? EntryType.income : EntryType.expense,
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      categoryId: map['categoryId'] as String? ?? '',
      walletId: map['walletId'] as String? ?? '',
      occurredAt:
          DateTime.tryParse(map['occurredAt'] as String? ?? '') ?? DateTime.now(),
      note: map['note'] as String? ?? '',
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? ''),
      updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? ''),
    );
  }
}
