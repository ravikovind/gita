import 'dart:io';

/// Whether a pre-existing `hydrated_box.hive` file is present, meaning this
/// install already has data encrypted under the legacy hardcoded password.
Future<bool> legacyHydratedBoxExists(String directoryPath) async {
  try {
    return await File('$directoryPath/hydrated_box.hive').exists();
  } catch (_) {
    return false;
  }
}
