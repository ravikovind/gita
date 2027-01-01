import 'dart:async';

import 'package:hydrated_bloc/hydrated_bloc.dart';

import 'helpers/in_memory_storage.dart';

/// Applies to every test file under `test/`: every `HydratedBloc` subclass
/// (GitaBloc, RagBloc, ThemeBloc, LocalizationBloc) requires
/// `HydratedBloc.storage` to be set before construction, or it throws
/// `StorageNotFound` — set it once here instead of in each widget test.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  HydratedBloc.storage = InMemoryStorage();
  await testMain();
}
