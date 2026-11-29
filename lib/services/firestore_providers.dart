import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trazo/services/firestore_service.dart';

/// Provides the singleton [FirestoreService] instance.
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});
