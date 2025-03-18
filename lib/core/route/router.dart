import 'package:gita/pages/chapter.dart';
import 'package:gita/pages/home.dart';
import 'package:gita/pages/setting.dart';
import 'package:gita/pages/shloka.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  AppRouter() {
    _router = GoRouter(
      initialLocation: '/',
      redirect: (context, state) {
        final matched = state.matchedLocation;
        if (matched.contains('.html')) return '/';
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

  late final GoRouter _router;
  GoRouter get router => _router;
}
