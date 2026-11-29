/// A single financial transaction extracted from a payment screenshot
/// or entered manually.
///
/// Each transaction is stored in the local encrypted SQLCipher database.
/// A [fingerprint] is computed from [referenceId] when available, or from
/// [amount] + [date] + normalised [merchant] when there is no reference ID.
/// The fingerprint is used for duplicate detection.
class Transaction {
  const Transaction({
    this.id,
    required this.amount,
    required this.date,
    required this.merchant,
    required this.categoryId,
    this.referenceId,
    this.sourceApp,
    this.note,
    this.fingerprint,
    this.createdAt,
  });

  /// Auto-generated row id from SQLite. Null before the first insert.
  final int? id;

  /// Transaction amount in the user's chosen currency (always > 0).
  final double amount;

  /// Date the transaction occurred (stored as ISO-8601 string in the DB).
  final DateTime date;

  /// Merchant / payee name (required; non-empty).
  final String merchant;

  /// Foreign key into the [Category] table.
  final int categoryId;

  /// Reference / transaction ID printed on the receipt (optional).
  final String? referenceId;

  /// Name of the payment app identified by the OCR parser (e.g. 'JazzCash').
  final String? sourceApp;

  /// Optional free-text note added by the user.
  final String? note;

  /// Computed fingerprint used for duplicate detection. Stored and indexed.
  final String? fingerprint;

  /// Timestamp when this record was saved in Trazo.
  final DateTime? createdAt;

  /// Builds a [Transaction] from a SQLite row map.
  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as int?,
      amount: (map['amount'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
      merchant: map['merchant'] as String,
      categoryId: map['category_id'] as int,
      referenceId: map['reference_id'] as String?,
      sourceApp: map['source_app'] as String?,
      note: map['note'] as String?,
      fingerprint: map['fingerprint'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
    );
  }

  /// Serialises this [Transaction] to a map suitable for SQLite insertion.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'amount': amount,
      'date': date.toIso8601String(),
      'merchant': merchant,
      'category_id': categoryId,
      'reference_id': referenceId,
      'source_app': sourceApp,
      'note': note,
      'fingerprint': fingerprint,
      'created_at': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  Transaction copyWith({
    int? id,
    double? amount,
    DateTime? date,
    String? merchant,
    int? categoryId,
    String? referenceId,
    String? sourceApp,
    String? note,
    String? fingerprint,
    DateTime? createdAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      merchant: merchant ?? this.merchant,
      categoryId: categoryId ?? this.categoryId,
      referenceId: referenceId ?? this.referenceId,
      sourceApp: sourceApp ?? this.sourceApp,
      note: note ?? this.note,
      fingerprint: fingerprint ?? this.fingerprint,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() =>
      'Transaction(id: $id, merchant: $merchant, amount: $amount, date: $date)';
}
