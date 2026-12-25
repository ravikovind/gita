import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:gita/core/route/routes.dart';
import 'package:gita/core/utils/extenstions.dart';
import 'package:gita/data/models/chapter.dart';
import 'package:gita/gita/gita_bloc.dart';
import 'package:gita/l10n/app_localizations.dart';
import 'package:gita/widgets/not_found.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class ChapterPage extends StatelessWidget {
  const ChapterPage({
    super.key,
    required this.chapter,
  });

  final int chapter;

  @override
  build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final state = context.watch<GitaBloc>().state;
    final chapters = state.chapters;
    final completed = state.completed;
    final chapter = chapters.firstWhere(
      (element) => element.chapterNumber == this.chapter,
      orElse: () => const Chapter(),
    );

    if (chapter.chapterNumber == null) {
      return const NotFound();
    }

    final number = chapter.chapterNumber ?? 0;
    final shlokas = chapter.shlokas;
    final done = completed.keys.contains(number);
    final completedVerses = completed[number] ?? <int>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "${AppLocalizations.of(context)?.chapter(number) ?? "अध्याय [Chapter] ${chapter.chapterNumber}"}: ${chapter.title(locale)}",
          maxLines: 2,
        ),
        actions: [
          Checkbox.adaptive(
            value: done,
            onChanged: (value) {
              if (value == true) {
                context.read<GitaBloc>().add(MarkedAsRead(chapter.copyWith(
                    shlokas: shlokas
                        .where((element) =>
                            completedVerses.contains(element.verseNumber))
                        .toList())));
              } else {
                context.read<GitaBloc>().add(MarkedAsUnRead(chapter.copyWith(
                    shlokas: shlokas
                        .where((element) =>
                            completedVerses.contains(element.verseNumber))
                        .toList())));
              }
            },
          ),

          /// share button
          IconButton(
            onPressed: () async {
              final url = 'https://shrimadbhagavadgita.web.app/chapter/$number';
              final subject =
                  '${AppLocalizations.of(context)?.chapter(number) ?? "Chapter $number"}: ${chapter.title(locale)}';
              final meaning = chapter.meaning?.meaning(locale) ?? '';
              final summary = (chapter.summary?.meaning(locale) ?? '').trim();
              final excerpt = summary.length > 220
                  ? '${summary.substring(0, 220)}...'
                  : summary;
              final shareText = [
                subject,
                if (meaning.isNotEmpty) meaning,
                if (excerpt.isNotEmpty) '',
                if (excerpt.isNotEmpty) excerpt,
                '',
                url,
              ].join('\n');

              if (kIsWeb) {
                await Clipboard.setData(ClipboardData(text: shareText));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppLocalizations.of(context)?.askGitaCopied ?? 'Copied',
                    ),
                  ),
                );
                return;
              }

              await SharePlus.instance.share(
                ShareParams(text: shareText, subject: subject),
              );
            },
            icon: const Icon(LucideIcons.share),
          ),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        children: [
          SelectableText(
            "${AppLocalizations.of(context)?.chapter(number) ?? "अध्याय [Chapter] ${chapter.chapterNumber}"} : \n${chapter.title(locale)}\n\n${AppLocalizations.of(context)?.meaning ?? ""} : \n${chapter.meaning?.meaning(locale)}\n\n${AppLocalizations.of(context)?.summary ?? ""} :\n${chapter.summary?.meaning(locale)}",
          ),
          const SizedBox(
            height: 16.0,
          ),
          Text(
            AppLocalizations.of(context)?.allShlokas ?? "श्लोक [Verse]",
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primaryContainer,
                ),
          ),
          ListView.builder(
            itemCount: shlokas.length,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemBuilder: (BuildContext context, int index) {
              final shlok = shlokas[index];
              final verse = shlok.verseNumber ?? 0;
              final done = completedVerses.contains(verse);
              return ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () => context.pushNamed(
                  kVerseRoute,
                  pathParameters: {
                    'chapter': number.toString(),
                    'verse': verse.toString(),
                  },
                ),
                trailing: Text(
                  AppLocalizations.of(context)?.read ?? "",
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: done
                            ? Theme.of(context).colorScheme.primaryContainer
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                ),
                title: RichText(
                  text: TextSpan(
                    text: AppLocalizations.of(context)?.shloka(verse) ??
                        "श्लोक [Verse] $verse",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    children: [
                      TextSpan(
                        text: done ? " ✓" : "",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.normal,
                              color: Theme.of(context)
                                  .colorScheme
                                  .primaryContainer,
                            ),
                      ),
                    ],
                  ),
                ),
                subtitle: Text(
                  shlok.metaOf(locale),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              );
            },
          ),
          const SizedBox(
            height: 16.0,
          ),
        ],
      ),
    );
  }
}
