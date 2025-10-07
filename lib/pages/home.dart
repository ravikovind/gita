import 'package:adaptive_screen_utils/adaptive_screen_utils.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:gita/core/utils/extenstions.dart';
import 'package:gita/gita/gita_bloc.dart';
import 'package:gita/l10n/app_localizations.dart';
import 'package:gita/widgets/animated_text.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final wearable = context.wearable;
    return Scaffold(
      appBar: wearable == false
          ? AppBar(
              leading: Container(
                padding: const EdgeInsets.all(8.0),
                child: const Image(
                  image: AssetImage("gita/logo.png"),
                ),
              ),
              centerTitle: true,
              title: Text(
                AppLocalizations.of(context)?.app ?? 'श्रीमद् भगवद् गीता',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primaryContainer,
                    ),
              ),
              actions: [
                if (wearable == false)
                  IconButton.filledTonal(
                    onPressed: () => context.pushNamed(
                      'settings',
                    ),
                    icon: const Icon(
                      LucideIcons.settings,
                    ),
                  ),
              ],
            )
          : null,
      floatingActionButton: wearable == true
          ? IconButton.filled(
              onPressed: () => context.pushNamed(
                'settings',
              ),
              icon: const Icon(
                LucideIcons.settings,
              ),
            )
          : null,
      floatingActionButtonAnimator: FloatingActionButtonAnimator.scaling,
      floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
      body: BlocBuilder<GitaBloc, GitaState>(
        builder: (context, state) {
          if (state.isLoading) {
            return Center(
              child: AnimatedText(
                text:
                    'हरे कृष्ण हरे कृष्ण\nकृष्ण कृष्ण हरे हरे\nहरे राम हरे राम\nराम राम हरे हरे॥',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primaryContainer,
                    ),
              ),
            );
          }
          final chapters = state.chapters;
          final completed = state.completed;
          return ListView(
            physics: const BouncingScrollPhysics(),
            children: [
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: chapters.length,
                itemBuilder: (context, index) {
                  final chapter = chapters[index];
                  final number = chapter.chapterNumber ?? 0;
                  final done = completed.keys.contains(number);
                  return ExpansionTile(
                    initiallyExpanded: true,
                    title: RichText(
                      text: TextSpan(
                        text: chapter.title(locale),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                        children: [
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: done
                                ? const Icon(LucideIcons.check_check)
                                : const SizedBox(),
                          ),
                        ],
                      ),
                    ),
                    subtitle: Text(
                      chapter.meaning?.meaning(locale) ?? '',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    trailing: Text(
                      chapter.versesCount?.toString() ?? '',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    childrenPadding: const EdgeInsets.all(16),
                    children: [
                      ListTile(
                        title: Text(
                          '${AppLocalizations.of(context)?.chapter(number)}:\n${chapter.title(locale)}',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2,
                                    wordSpacing: 2,
                                  ),
                        ),
                      ),

                      /// summary
                      ListTile(
                        title: Text(
                          chapter.summary?.meaning(locale) ?? '',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      const SizedBox(
                        height: 16,
                      ),

                      /// read chapter
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          backgroundColor:
                              Theme.of(context).colorScheme.primaryContainer,
                          foregroundColor:
                              Theme.of(context).colorScheme.onPrimary,
                          textStyle:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        label: Text(
                          AppLocalizations.of(context)?.read ?? 'Read',
                        ),
                        icon: const Icon(
                          LucideIcons.book,
                        ),
                        onPressed: () => context.pushNamed(
                          'chapter',
                          pathParameters: {
                            'chapter': number.toString(),
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(
                height: 16,
              ),
              Text(
                AppLocalizations.of(context)?.app ?? 'श्रीमद् भगवद् गीता',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
                    ),
              ),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  text: '© ${DateTime.now().year} ',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        fontWeight: FontWeight.bold,
                      ),
                  children: [
                    TextSpan(
                      text: 'Ravi Kovind',
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          final uri = Uri.parse(
                            'https://ravikovind.github.io/',
                          );

                          try {
                            launchUrl(uri);
                          } catch (e) {
                            throw 'There was an error trying to launch the URL: $uri';
                          }
                        },
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Theme.of(context).colorScheme.error,
                            fontWeight: FontWeight.bold,
                          ),
                      children: [
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Icon(
                            LucideIcons.link,
                            size: 16,
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(
                height: 64,
              ),
            ],
          );
        },
      ),
    );
  }
}

/**
compact | wearable | AppBar | FAB
----------------------------------
false   | false    | true   | false
false   | true     | false  | true
true    | false    | true   | false
true    | true     | true   | false

appBar: compact == false && wearable == false? AppBar() : null,
floatingActionButton: wearable == true? FloatingActionButton() : null,
 */
