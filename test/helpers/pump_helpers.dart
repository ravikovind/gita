import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gita/gita/gita_bloc.dart';
import 'package:gita/l10n/app_localizations.dart';
import 'package:gita/localization/localization_bloc.dart';
import 'package:gita/rag/bloc/rag_bloc.dart';
import 'package:gita/theme/theme_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'in_memory_storage.dart';
import 'test_data.dart';

/// Pumps [child] at route `/` behind a real [GoRouter] (pages use
/// `context.pushNamed`, which needs a `GoRouter` ancestor) plus the
/// [AppLocalizations] delegates every page reads from.
///
/// Resets `HydratedBloc.storage` first so each call's GitaBloc/RagBloc/
/// ThemeBloc/LocalizationBloc start clean, never hydrating leftover state
/// from a previous pump in the same test file.
Future<void> pumpRouted(
  WidgetTester tester,
  Widget child, {
  GitaBloc? gitaBloc,
}) async {
  HydratedBloc.storage = InMemoryStorage();
  final router = GoRouter(
    initialLocation: '/',
    routes: [GoRoute(path: '/', builder: (_, __) => child)],
  );
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<GitaBloc>(
          create: (_) => gitaBloc ?? GitaBloc(repository: const FakeRepository()),
        ),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<RagBloc>(create: (_) => RagBloc()),
      ],
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
}
