/// Stub used on Web, where there is no filesystem to inspect. Not called:
/// `resolveCipherPassword` only runs on the native (non-web) storage path.
Future<bool> legacyHydratedBoxExists(String directoryPath) async => false;
