// auth_providers.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

// StreamProvider that listens to authentication state changes
final authStateChangesProvider = StreamProvider.autoDispose<User?>((ref) {
  // Use authStateChanges() to track the initial state and all subsequent changes
  return ref.watch(firebaseAuthProvider).authStateChanges();
});