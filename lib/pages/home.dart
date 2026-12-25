import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:gita/core/route/routes.dart';
import 'package:gita/core/utils/extenstions.dart';
import 'package:gita/gita/gita_bloc.dart';
import 'package:gita/l10n/app_localizations.dart';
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
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primaryContainer,
              ),
        ),
        actions: [
          IconButton.outlined(
            tooltip: 'Ask Gita',
            onPressed: () => context.pushNamed(
              kAskGitaRoute,
            ),
            icon: const Icon(
              LucideIcons.sparkles,
            ),
          ),
          const SizedBox(width: 8),
          IconButton.outlined(
            onPressed: () => context.pushNamed(
              kSettingsRoute,
            ),
            icon: const Icon(
              LucideIcons.settings,
            ),
          ),
        ],
      ),
      floatingActionButtonAnimator: FloatingActionButtonAnimator.scaling,
      floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
      body: BlocBuilder<GitaBloc, GitaState>(
        builder: (context, state) {
          if (state.busy) {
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
          return ListView.builder(
            shrinkWrap: true,
            physics: const BouncingScrollPhysics(),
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
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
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
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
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
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.primary,
                        width: 2,
                      ),
                      textStyle:
                          Theme.of(context).textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    label: Text(
                      AppLocalizations.of(context)?.read ?? 'Read',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                    icon:  Icon(
                      LucideIcons.book,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    onPressed: () => context.pushNamed(
                      kChapterRoute,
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
