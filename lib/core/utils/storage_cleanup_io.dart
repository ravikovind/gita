import 'dart:io';

/// Deletes a corrupted or cipher-mismatched HydratedBloc Hive box so it can be recreated.
Future<void> clearCorruptedHydratedBox(String directoryPath) async {
  for (final name in ['hydrated_box.hive', 'hydrated_box.lock']) {
    final file = File('$directoryPath/$name');
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }
}
