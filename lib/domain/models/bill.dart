/// Recurrence options for a [Bill].
enum Recurrence {
  none,
  weekly,
  monthly,
  yearly;

  String get displayName => switch (this) {
    Recurrence.none => 'One-time',
    Recurrence.weekly => 'Weekly',
    Recurrence.monthly => 'Monthly',
    Recurrence.yearly => 'Yearly',
  };

  static Recurrence fromString(String value) => switch (value.toLowerCase()) {
    'weekly' => Recurrence.weekly,
    'monthly' => Recurrence.monthly,
    'yearly' => Recurrence.yearly,
    _ => Recurrence.none,
  };
}

/// Status of a [Bill].
enum BillStatus {
  pending,
  paid,
  overdue;

  static BillStatus fromString(String value) => switch (value.toLowerCase()) {
    'paid' => BillStatus.paid,
    'overdue' => BillStatus.overdue,
    _ => BillStatus.pending,
  };
}

/// A recurring or one-time payment obligation tracked by Trazo.
///
/// Bills can be linked to a saved [Transaction] once the payment is confirmed
/// (via [linkedTransactionId]).
class Bill {
  const Bill({
    this.id,
    required this.title,
    required this.payee,
    required this.amount,
    required this.dueDate,
    this.recurrence = Recurrence.none,
    this.status = BillStatus.pending,
    this.linkedTransactionId,
    this.reminderEnabled = true,
  });

  final int? id;

  /// Short name for the bill (e.g. 'Internet').
  final String title;

  /// Who the payment is owed to (e.g. 'PTCL').
  final String payee;

  /// Expected amount in the user's currency.
  final double amount;

  /// Date the bill is due.
  final DateTime dueDate;

  final Recurrence recurrence;
  final BillStatus status;

  /// Links this bill to the [Transaction] that paid it, once marked paid.
  final int? linkedTransactionId;

  /// Whether the app should send a reminder notification for this bill.
  final bool reminderEnabled;

  factory Bill.fromMap(Map<String, dynamic> map) {
    return Bill(
      id: map['id'] as int?,
      title: map['title'] as String,
      payee: map['payee'] as String,
      amount: (map['amount'] as num).toDouble(),
      dueDate: DateTime.parse(map['due_date'] as String),
      recurrence: Recurrence.fromString(map['recurrence'] as String? ?? ''),
      status: BillStatus.fromString(map['status'] as String? ?? ''),
      linkedTransactionId: map['linked_transaction_id'] as int?,
      reminderEnabled: (map['reminder_enabled'] as int? ?? 1) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'payee': payee,
      'amount': amount,
      'due_date': dueDate.toIso8601String(),
      'recurrence': recurrence.name,
      'status': status.name,
      'linked_transaction_id': linkedTransactionId,
      'reminder_enabled': reminderEnabled ? 1 : 0,
    };
  }

  Bill copyWith({
    int? id,
    String? title,
    String? payee,
    double? amount,
    DateTime? dueDate,
    Recurrence? recurrence,
    BillStatus? status,
    int? linkedTransactionId,
    bool? reminderEnabled,
  }) {
    return Bill(
      id: id ?? this.id,
      title: title ?? this.title,
      payee: payee ?? this.payee,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      recurrence: recurrence ?? this.recurrence,
      status: status ?? this.status,
      linkedTransactionId: linkedTransactionId ?? this.linkedTransactionId,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    );
  }

  @override
  String toString() =>
      'Bill(id: $id, title: $title, amount: $amount, dueDate: $dueDate)';
}
