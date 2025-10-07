import 'package:gita/pages/chapter.dart';
import 'package:gita/pages/home.dart';
import 'package:gita/pages/settings.dart';
import 'package:gita/pages/shloka.dart';
import 'package:go_router/go_router.dart';

import 'package:firebase_analytics/firebase_analytics.dart';

class AppRouter {
  AppRouter() {
    _router = GoRouter(
      initialLocation: '/',
      redirect: (context, state) {
        final location = state.matchedLocation;
        analytics
            .logScreenView(
              screenName: location,
              screenClass: 'AppRouter',
              parameters: {
                'location': location,
                ...state.uri.queryParameters,
                ...state.pathParameters,
              },
            )
            .then(
              (value) => null,
            )
            .onError(
              (error, stackTrace) => null,
            );

        if (location.contains('.html')) return '/';
        return null;
      },
      routes: [
        GoRoute(
          path: '/',
          name: '/',
          builder: (context, state) => const HomePage(),
          routes: [
            GoRoute(
              path: 'chapter/:chapter',
              name: 'chapter',
              builder: (context, state) {
                final chapter =
                    int.tryParse('${state.pathParameters['chapter']}') ?? 0;
                return ChapterPage(chapter: chapter);
              },
              redirect: (context, state) {
                final chapter =
                    int.tryParse('${state.pathParameters['chapter']}');
                if (chapter == null) return '/';
                return null;
              },
            ),
            GoRoute(
              path: 'chapter/:chapter/verse/:verse',
              name: 'shloka',
              builder: (context, state) {
                final chapter =
                    int.tryParse('${state.pathParameters['chapter']}') ?? 0;
                final verse =
                    int.tryParse('${state.pathParameters['verse']}') ?? 0;
                return ShlokaPage(
                  verse: verse,
                  chapter: chapter,
                );
              },
              redirect: (context, state) {
                final chapter =
                    int.tryParse('${state.pathParameters['chapter']}');
                final verse = int.tryParse('${state.pathParameters['verse']}');
                if (chapter == null || verse == null) return '/';
                return null;
              },
            ),
            GoRoute(
              path: 'settings',
              name: 'settings',
              builder: (context, state) => const SettingsPage(),
            ),
          ],
        ),
      ],
    );
  }

  final FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  late final GoRouter _router;
  GoRouter get router => _router;
}
