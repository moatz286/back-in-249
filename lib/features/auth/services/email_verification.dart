import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show debugPrint;

/// Email accounts made from this day on must confirm their address before
/// they can use the app. Older accounts were created when the app never asked
/// for it, so they are left alone: gating them now would lock out people
/// whose only mistake was signing up early.
final DateTime emailVerificationRequiredSince = DateTime.utc(2026, 12, 20);

/// Whether [user] must confirm their email before reaching the app: an
/// email/password account (Google accounts come verified), not yet verified,
/// created on or after [emailVerificationRequiredSince].
bool needsEmailVerification(User user) => needsEmailVerificationFor(
      emailVerified: user.emailVerified,
      providerIds: user.providerData.map((p) => p.providerId),
      createdAt: user.metadata.creationTime,
    );

/// [needsEmailVerification] on plain values, so it can be tested directly.
bool needsEmailVerificationFor({
  required bool emailVerified,
  required Iterable<String> providerIds,
  required DateTime? createdAt,
}) {
  if (emailVerified) return false;
  final providers = providerIds.toSet();
  if (!providers.contains('password')) return false;
  // Signed in with Google as well: Google vouches for the address.
  if (providers.contains('google.com')) return false;
  // Unknown creation time: be safe and ask.
  if (createdAt == null) return true;
  return !createdAt.toUtc().isBefore(emailVerificationRequiredSince);
}

/// Copies the sign-in address onto the profile when they differ, which
/// happens after someone changes their email (Firebase updates the account
/// once the link is opened, but the profile still holds the old address).
/// Best effort: returns whether it wrote.
Future<bool> syncProfileEmail(
    FirebaseFirestore firestore, String uid, String? email) async {
  if (email == null || email.isEmpty) return false;
  try {
    final doc = firestore.collection('users').doc(uid);
    final snap = await doc.get();
    if (!snap.exists || snap.data()?['email'] == email) return false;
    await doc.update({'email': email});
    return true;
  } catch (e) {
    debugPrint('Profile email sync failed: $e');
    return false;
  }
}
