import 'package:gita/pages/about_us.dart';
import 'package:gita/pages/ask_gita.dart';
import 'package:gita/pages/chapter.dart';
import 'package:gita/pages/contact_us.dart';
import 'package:gita/pages/download.dart';
import 'package:gita/pages/error.dart';
import 'package:gita/pages/home.dart';
import 'package:gita/pages/privacy_policy.dart';
import 'package:gita/pages/settings.dart';
import 'package:gita/pages/shloka.dart';
import 'package:gita/pages/terms_n_conditions.dart';
import 'package:gita/pages/verse_reels.dart';
import 'package:go_router/go_router.dart';

import 'routes.dart';

class AppRouter {
  AppRouter() {
    _router = GoRouter(
      initialLocation: kInitialRoute,
      redirect: (context, state) {
        final location = state.matchedLocation;
        if (location.contains('.html')) return '/';
        return null;
      },
      errorBuilder: (context, state) => const ErrorPage(),
      routes: [
        GoRoute(
          path: kInitialRoute,
          name: kInitialRoute,
          builder: (context, state) => const HomePage(),
          routes: [
            GoRoute(
              path: '$kChapterRoute/:$kChapterRoute',
              name: kChapterRoute,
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
              path: '$kChapterRoute/:$kChapterRoute/$kVerseRoute/:$kVerseRoute',
              name: kVerseRoute,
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
              path: kSettingsRoute,
              name: kSettingsRoute,
              builder: (context, state) => const SettingsPage(),
            ),
            GoRoute(
              path: kAskGitaRoute,
              name: kAskGitaRoute,
              builder: (context, state) => const AskGitaPage(),
            ),
            GoRoute(
              path: kPrivacyPolicyRoute,
              name: kPrivacyPolicyRoute,
              builder: (context, state) => const PrivacyPolicyPage(),
            ),
            GoRoute(
              path: kTermsAndConditionsRoute,
              name: kTermsAndConditionsRoute,
              builder: (context, state) => const TermsConditionsPage(),
            ),
            GoRoute(
              path: kAboutUsRoute,
              name: kAboutUsRoute,
              builder: (context, state) => const AboutUsPage(),
            ),
            GoRoute(
              path: kContactUsRoute,
              name: kContactUsRoute,
              builder: (context, state) => const ContactUsPage(),
            ),
            GoRoute(
              path: kDownloadRoute,
              name: kDownloadRoute,
              builder: (context, state) => const DownloadPage(),
            ),
            GoRoute(
              path: kReelsRoute,
              name: kReelsRoute,
              builder: (context, state) => const VerseReelsPage(),
            ),
          ],
        ),
      ],
    );
  }

  late final GoRouter _router;
  GoRouter get router => _router;
}
