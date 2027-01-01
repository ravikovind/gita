import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gita/core/route/router.dart';
import 'package:gita/gita/gita_bloc.dart';
import 'package:gita/l10n/app_localizations.dart';
import 'package:gita/localization/localization_bloc.dart';
import 'package:gita/pages/chapter.dart';
import 'package:gita/pages/error.dart';
import 'package:gita/pages/home.dart';
import 'package:gita/pages/settings.dart';
import 'package:gita/pages/shloka.dart';
import 'package:gita/rag/bloc/rag_bloc.dart';
import 'package:gita/theme/theme_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/in_memory_storage.dart';
import '../helpers/test_data.dart';

Future<void> _pumpAppRouter(WidgetTester tester) async {
  HydratedBloc.storage = InMemoryStorage();
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<GitaBloc>(
          create: (_) => GitaBloc(
            repository: FakeRepository(chapters_: [testChapter]),
          )..add(Chapters()),
        ),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<RagBloc>(create: (_) => RagBloc()),
      ],
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: AppRouter().router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('/ shows HomePage', (tester) async {
    await _pumpAppRouter(tester);
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('/chapter/2 shows ChapterPage', (tester) async {
    await _pumpAppRouter(tester);
    final context = tester.element(find.byType(HomePage));
    GoRouter.of(context).pushNamed('chapter', pathParameters: {'chapter': '2'});
    await tester.pumpAndSettle();
    expect(find.byType(ChapterPage), findsOneWidget);
  });

  testWidgets('/chapter/not-a-number redirects to home instead of crashing', (
    tester,
  ) async {
    await _pumpAppRouter(tester);
    final context = tester.element(find.byType(HomePage));
    GoRouter.of(context).go('/chapter/not-a-number');
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(ChapterPage), findsNothing);
  });

  testWidgets('/chapter/2/verse/47 shows ShlokaPage', (tester) async {
    await _pumpAppRouter(tester);
    final context = tester.element(find.byType(HomePage));
    GoRouter.of(context).go('/chapter/2/verse/47');
    await tester.pumpAndSettle();
    expect(find.byType(ShlokaPage), findsOneWidget);
  });

  testWidgets('/settings shows SettingsPage', (tester) async {
    await _pumpAppRouter(tester);
    final context = tester.element(find.byType(HomePage));
    GoRouter.of(context).go('/settings');
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
  });

  testWidgets('an undefined route shows ErrorPage, not a crash', (
    tester,
  ) async {
    await _pumpAppRouter(tester);
    final context = tester.element(find.byType(HomePage));
    GoRouter.of(context).go('/this-route-does-not-exist');
    await tester.pumpAndSettle();
    expect(find.byType(ErrorPage), findsOneWidget);
  });
}
