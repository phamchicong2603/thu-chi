class Wallet {
  const Wallet({
    required this.id,
    required this.name,
    required this.initialBalance,
    this.note = '',
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final double initialBalance;
  final String note;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Wallet copyWith({
    String? id,
    String? name,
    double? initialBalance,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Wallet(
      id: id ?? this.id,
      name: name ?? this.name,
      initialBalance: initialBalance ?? this.initialBalance,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'initialBalance': initialBalance,
        'note': note,
        'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
        'updatedAt': (updatedAt ?? DateTime.now()).toIso8601String(),
      };

  factory Wallet.fromMap(String id, Map<String, dynamic> map) {
    return Wallet(
      id: id,
      name: map['name'] as String? ?? 'Ví',
      initialBalance: (map['initialBalance'] as num?)?.toDouble() ?? 0,
      note: map['note'] as String? ?? '',
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? ''),
      updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? ''),
    );
  }
}
