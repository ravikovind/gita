import 'package:flutter/material.dart';
import 'package:gita/pages/chapter.dart';
import 'package:gita/pages/home.dart';
import 'package:gita/pages/setting.dart';
import 'package:gita/pages/shloka.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  AppRouter() {
    _router = GoRouter(
      initialLocation: '/',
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

extension OfGoRouterState on GoRouterState {
  Widget get noMatch => const Scaffold(
        body: Center(
          child: Text('I think you are lost!'),
        ),
      );
}
