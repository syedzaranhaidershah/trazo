import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:trazo/domain/models/bill.dart';
import 'package:trazo/domain/models/category.dart';
import 'package:trazo/domain/models/transaction.dart' as domain;
import 'package:trazo/services/auth_service.dart';

/// Cloud Firestore backend service for Trazo.
///
/// All data is strictly user-scoped under `users/{uid}` and protected by
/// `firestore.rules` so only the authenticated owner can read or write it.
class FirestoreService {
  FirestoreService({
    FirebaseFirestore? firestore,
    this.isFirebaseInitializedOverride,
  }) : _firestoreOverride = firestore;

  final FirebaseFirestore? _firestoreOverride;
  final bool? isFirebaseInitializedOverride;

  bool get _isFirebaseReady =>
      isFirebaseInitializedOverride ?? Firebase.apps.isNotEmpty;

  FirebaseFirestore? get _db {
    if (_firestoreOverride != null) return _firestoreOverride;
    if (!_isFirebaseReady) return null;
    return FirebaseFirestore.instance;
  }

  DocumentReference<Map<String, dynamic>> _userDoc(
    FirebaseFirestore db,
    String uid,
  ) =>
      db.collection('users').doc(uid);

  /// Creates or updates the user's root profile document in Firestore.
  Future<void> ensureUserProfile(
    AuthUser user, {
    String currency = 'PKR',
  }) async {
    final db = _db;
    if (db == null || user.uid.isEmpty) return;

    final docRef = _userDoc(db, user.uid);
    final snapshot = await docRef.get();
    final now = FieldValue.serverTimestamp();

    if (!snapshot.exists) {
      await docRef.set({
        'uid': user.uid,
        if (user.email != null) 'email': user.email,
        if (user.displayName != null) 'displayName': user.displayName,
        'currency': currency,
        'createdAt': now,
        'updatedAt': now,
      });
    } else {
      await docRef.update({
        if (user.email != null) 'email': user.email,
        if (user.displayName != null) 'displayName': user.displayName,
        'updatedAt': now,
      });
    }
  }

  // ── Transactions ───────────────────────────────────────────────────────────

  Future<String?> saveTransaction(
    String uid,
    domain.Transaction tx, {
    String? docId,
  }) async {
    final db = _db;
    if (db == null) return null;

    final col = _userDoc(db, uid).collection('transactions');
    final data = <String, dynamic>{
      'amount': tx.amount,
      'date': tx.date.toIso8601String(),
      'merchant': tx.merchant,
      'categoryId': tx.categoryId,
      if (tx.referenceId != null) 'referenceId': tx.referenceId,
      if (tx.sourceApp != null) 'sourceApp': tx.sourceApp,
      if (tx.note != null) 'note': tx.note,
      if (tx.fingerprint != null) 'fingerprint': tx.fingerprint,
      'createdAt': Timestamp.fromDate(tx.createdAt ?? DateTime.now()),
    };

    if (docId != null && docId.isNotEmpty) {
      await col.doc(docId).set(data);
      return docId;
    }
    final ref = await col.add(data);
    return ref.id;
  }

  Stream<List<domain.Transaction>> streamTransactions(String uid) {
    final db = _db;
    if (db == null) return Stream.value(const []);

    return _userDoc(db, uid).collection('transactions').snapshots().map((snap) {
      final list = snap.docs.map((doc) {
        final d = doc.data();
        return domain.Transaction(
          amount: (d['amount'] as num? ?? 0).toDouble(),
          date: DateTime.tryParse(d['date'] as String? ?? '') ?? DateTime.now(),
          merchant: d['merchant'] as String? ?? '',
          categoryId: d['categoryId'] as int? ?? 1,
          referenceId: d['referenceId'] as String?,
          sourceApp: d['sourceApp'] as String?,
          note: d['note'] as String?,
          fingerprint: d['fingerprint'] as String?,
          createdAt: d['createdAt'] is Timestamp
              ? (d['createdAt'] as Timestamp).toDate()
              : null,
        );
      }).toList();
      list.sort((a, b) => b.date.compareTo(a.date));
      return list;
    });
  }

  Future<void> deleteTransaction(String uid, String docId) async {
    final db = _db;
    if (db == null) return;
    await _userDoc(db, uid).collection('transactions').doc(docId).delete();
  }

  // ── Bills ──────────────────────────────────────────────────────────────────

  Future<String?> saveBill(
    String uid,
    Bill bill, {
    String? docId,
  }) async {
    final db = _db;
    if (db == null) return null;

    final col = _userDoc(db, uid).collection('bills');
    final data = <String, dynamic>{
      'title': bill.title,
      'payee': bill.payee,
      'amount': bill.amount,
      'dueDate': bill.dueDate.toIso8601String(),
      'recurrence': bill.recurrence.name,
      'status': bill.status.name,
      if (bill.linkedTransactionId != null)
        'linkedTransactionId': bill.linkedTransactionId,
      'reminderEnabled': bill.reminderEnabled,
    };

    if (docId != null && docId.isNotEmpty) {
      await col.doc(docId).set(data);
      return docId;
    }
    final ref = await col.add(data);
    return ref.id;
  }

  Stream<List<Bill>> streamBills(String uid) {
    final db = _db;
    if (db == null) return Stream.value(const []);

    return _userDoc(db, uid).collection('bills').snapshots().map((snap) {
      final list = snap.docs.map((doc) {
        final d = doc.data();
        return Bill(
          title: d['title'] as String? ?? '',
          payee: d['payee'] as String? ?? '',
          amount: (d['amount'] as num? ?? 0).toDouble(),
          dueDate:
              DateTime.tryParse(d['dueDate'] as String? ?? '') ?? DateTime.now(),
          recurrence: Recurrence.values.firstWhere(
            (r) => r.name == d['recurrence'],
            orElse: () => Recurrence.none,
          ),
          status: BillStatus.values.firstWhere(
            (s) => s.name == d['status'],
            orElse: () => BillStatus.pending,
          ),
          linkedTransactionId: d['linkedTransactionId'] as int?,
          reminderEnabled: d['reminderEnabled'] as bool? ?? true,
        );
      }).toList();
      list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      return list;
    });
  }

  Future<void> deleteBill(String uid, String docId) async {
    final db = _db;
    if (db == null) return;
    await _userDoc(db, uid).collection('bills').doc(docId).delete();
  }

  // ── Categories ─────────────────────────────────────────────────────────────

  Future<String?> saveCategory(
    String uid,
    Category category, {
    String? docId,
  }) async {
    final db = _db;
    if (db == null) return null;

    final col = _userDoc(db, uid).collection('categories');
    final data = <String, dynamic>{
      'name': category.name,
      'icon': category.iconCodePoint,
      'color': category.colorHex,
      'isDefault': category.isDefault,
    };

    if (docId != null && docId.isNotEmpty) {
      await col.doc(docId).set(data);
      return docId;
    }
    final ref = await col.add(data);
    return ref.id;
  }

  Stream<List<Category>> streamCategories(String uid) {
    final db = _db;
    if (db == null) return Stream.value(const []);

    return _userDoc(db, uid).collection('categories').snapshots().map((snap) {
      return snap.docs.map((doc) {
        final d = doc.data();
        return Category(
          name: d['name'] as String? ?? '',
          iconCodePoint: d['icon'] as int? ?? 0xe8b6,
          colorHex: d['color'] as String? ?? '#FF4CAF50',
          isDefault: d['isDefault'] as bool? ?? false,
        );
      }).toList();
    });
  }
}
