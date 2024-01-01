import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gita/core/utils/extenstions.dart';
import 'package:gita/gita/gita_bloc.dart';
import 'package:gita/localization/localization_bloc.dart';
import 'package:gita/theme/theme_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:gita/widgets/animated_text.dart';
import 'package:go_router/go_router.dart';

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
          IconButton(
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.brightness_6_rounded
                  : Icons.brightness_2_sharp,
            ),
            onPressed: () =>
                BlocProvider.of<ThemeBloc>(context).add(ToggleTheme()),
          ),

          /// switch between languages app_localizations dropdown
          PopupMenuButton<Locale>(
            icon: const Icon(
              Icons.translate_rounded,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.0),
            ),
            onSelected: (locale) =>
                BlocProvider.of<LocalizationBloc>(context).add(
              ChangeLanguage(locale: locale),
            ),
            itemBuilder: (context) {
              return AppLocalizations.supportedLocales.map(
                (locale) {
                  return PopupMenuItem<Locale>(
                    value: locale,
                    child: Text(
                      locale.languageCodeInEnglish,
                    ),
                  );
                },
              ).toList();
            },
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
          return ListView.builder(
            itemCount: chapters.length,
            itemBuilder: (context, index) {
              final chapter = chapters[index];
              final number = chapter.chapterNumber ?? 0;
              final done = completed.keys.contains(number);
              return ExpansionTile(
                leading: Text(
                  number.toString(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                title: RichText(
                  text: TextSpan(
                    text: chapter.title(locale),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    children: [
                      TextSpan(
                        text: done ? '  ✓' : '',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                    ],
                  ),
                ),
                subtitle: Text(
                  chapter.meaning?.meaning(locale) ?? '',
                  style: Theme.of(context).textTheme.bodyMedium,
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
                      '${AppLocalizations.of(context)?.chapter(number)}: ${chapter.title(locale)}',
                      style: Theme.of(context).textTheme.bodyMedium,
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
          );
        },
      ),
    );
  }
}
