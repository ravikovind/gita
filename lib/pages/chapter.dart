import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gita/core/utils/extenstions.dart';
import 'package:gita/data/models/chapter.dart';
// import 'package:gita/gita/gita_bloc.dart';
import 'package:gita/pages/shloka.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ChapterPage extends StatelessWidget {
  const ChapterPage({
    super.key,
    required this.chapter,
  });

  final Chapter chapter;

  @override
  build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final number = chapter.chapterNumber ?? 0;
    final shloks = chapter.sloks;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "${AppLocalizations.of(context)?.chapter(number) ?? "अध्याय [Chapter] ${chapter.chapterNumber}"}: ${chapter.title(locale)}",
          maxLines: 2,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
      body: ListView(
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
            style: const TextStyle(
              fontSize: 32.0,
              color: Colors.orange,
            ),
          ),
          ListView.builder(
            itemCount: shloks.length,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemBuilder: (BuildContext context, int index) {
              final slok = shloks[index];
              return ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      fullscreenDialog: true,
                      builder: (BuildContext context) {
                        return ShlokaPage(
                          shloka: slok,
                        );
                      },
                    ),
                  );
                },
                trailing: Text(AppLocalizations.of(context)?.read ?? ""),
                title: Text(
                  AppLocalizations.of(context)?.shloka(index + 1) ??
                      "श्लोक [Verse] ${index + 1}",
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                subtitle: Text(
                  slok.metaOf(locale),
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
