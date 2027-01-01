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
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: Container(
          padding: const EdgeInsets.all(8.0),
          child: const Image(
            image: AssetImage("gita/logo.png"),
          ),
        ),
        title: Text(
          AppLocalizations.of(context)?.app ?? 'श्रीमद् भगवद् गीता',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton.outlined(
            tooltip: 'Verse Reels',
            onPressed: () => context.pushNamed(
              kReelsRoute,
            ),
            icon: const Icon(
              LucideIcons.clapperboard,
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
      floatingActionButton: FloatingActionButton.extended(
        tooltip: AppLocalizations.of(context)?.askGita ?? 'Gita AI',
        onPressed: () => context.pushNamed(kAskGitaRoute),
        icon: const Icon(LucideIcons.sparkles),
        label: Text(AppLocalizations.of(context)?.askGita ?? 'Gita AI'),
      ),
      body: BlocBuilder<GitaBloc, GitaState>(
        builder: (context, state) {
          if (state.busy) {
            return Center(
              child: AnimatedText(
                text:
                    'हरे कृष्ण हरे कृष्ण\nकृष्ण कृष्ण हरे हरे\nहरे राम हरे राम\nराम राम हरे हरे॥',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.primaryContainer,
                    ),
              ),
            );
          }
          final chapters = state.chapters;
          final completed = state.completed;
          return ListView.builder(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: 88),
            physics: const BouncingScrollPhysics(),
            itemCount: chapters.length,
            itemBuilder: (context, index) {
              final chapter = chapters[index];
              final number = chapter.chapterNumber ?? 0;
              final done = completed.keys.contains(number);
              final chapterLabel =
                  AppLocalizations.of(context)?.chapter(number) ??
                      'Chapter $number';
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
                        color: colors.outline,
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
                    title: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color:
                                colors.primaryContainer.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            chapterLabel,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colors.onPrimaryContainer,
                                ),
                          ),
                        ),
                        Text(
                          chapter.title(locale),
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2,
                                    wordSpacing: 2,
                                  ),
                        ),
                      ],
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
                        color: colors.primary,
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
                            color: colors.primary,
                          ),
                    ),
                    icon: Icon(
                      LucideIcons.book,
                      color: colors.primary,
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
