import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'hydrated_cipher_stub.dart'
    if (dart.library.io) 'hydrated_cipher_io.dart' as platform;

/// Legacy hardcoded password the app shipped with through v25.1.1. Kept only
/// so installs that already have a `hydrated_box.hive` encrypted under it
/// (bookmarks, AI chat sessions) keep decrypting correctly after upgrade —
/// never used for a fresh install.
const String kLegacyCipherPassword = 'Git@';

const String _secureStorageKey = 'hydrated_cipher_password_v1';

/// Resolves the password used to derive this device's `HydratedAesCipher`
/// key, on native (non-web) platforms only.
///
/// - A fresh install gets a random 256-bit secret generated once and kept in
///   the OS keychain/keystore via [FlutterSecureStorage] — unlike the old
///   hardcoded `'Git@'`, it is never visible in source and differs per device.
/// - An existing install (upgrading from a version that used the hardcoded
///   password) keeps using it, so its already-encrypted box keeps decrypting
///   and no user data (reading progress, AI chat history) is lost on update.
Future<String> resolveCipherPassword(String directoryPath) async {
  const storage = FlutterSecureStorage();
  try {
    final existing = await storage.read(key: _secureStorageKey);
    if (existing != null && existing.isNotEmpty) return existing;
  } catch (_) {
    // Secure storage unreadable (e.g. locked keychain) — fall through and
    // resolve a password for this run without persisting it.
  }

  final hasLegacyBox = await platform.legacyHydratedBoxExists(directoryPath);
  final password =
      hasLegacyBox ? kLegacyCipherPassword : _generateRandomPassword();

  try {
    await storage.write(key: _secureStorageKey, value: password);
  } catch (_) {
    // Will simply be re-resolved next launch.
  }
  return password;
}

String _generateRandomPassword() {
  final random = Random.secure();
  final bytes = List<int>.generate(32, (_) => random.nextInt(256));
  return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}
