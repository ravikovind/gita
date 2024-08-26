import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gita/core/utils/extenstions.dart';
import 'package:gita/gita/gita_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:gita/widgets/animated_text.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return Scaffold(
      appBar: AppBar(
        leading: Container(
          padding: const EdgeInsets.all(8.0),
          child: const Image(
            image: AssetImage("gita/logo.png"),
          ),
        ),
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context)?.app ?? 'श्रीमद् भगवद् गीता',
          maxLines: 2,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.settings,
            ),
            onPressed: () => context.pushNamed(
              'settings',
            ),
          ),
        ],
      ),
      body: BlocBuilder<GitaBloc, GitaState>(
        builder: (context, state) {
          if (state.isLoading) {
            return Center(
              child: AnimatedText(
                text:
                    'हरे कृष्ण हरे कृष्ण\nकृष्ण कृष्ण हरे हरे\nहरे राम हरे राम\nराम राम हरे हरे॥',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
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
                        style:
                            Theme.of(context).textTheme.displaySmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                        children: [
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: done
                                ? const Icon(Icons.done)
                                : const SizedBox(),
                          ),
                        ],
                      ),
                    ),
                    subtitle: Text(
                      chapter.meaning?.meaning(locale) ?? '',
                      style: Theme.of(context).textTheme.titleLarge,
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
                        ),
                        label: Text(
                          AppLocalizations.of(context)?.read ?? '',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        icon: const Icon(
                          Icons.book,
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
                '${AppLocalizations.of(context)?.app ?? 'श्रीमद् भगवद् गीता'} v3.0.0',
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
                  text: '© 2024 ',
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
                            Icons.launch_rounded,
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
