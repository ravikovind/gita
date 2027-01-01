import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:gita/core/utils/extenstions.dart';
import 'package:gita/core/utils/responsive.dart';
import 'package:gita/data/models/shloka.dart';
import 'package:gita/gita/gita_bloc.dart';
import 'package:gita/l10n/app_localizations.dart';
import 'package:gita/widgets/not_found.dart';
import 'package:gita/widgets/share_card_sheet.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

enum _ShareAction { image, text }

class ShlokaPage extends StatelessWidget {
  const ShlokaPage({
    super.key,
    required this.verse,
    required this.chapter,
  });
  final int chapter;
  final int verse;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final state = context.watch<GitaBloc>().state;
    final chapters = state.chapters;
    final completed = state.completed;

    final chapter = chapters.firstWhere(
      (element) => element.chapterNumber == this.chapter,
    );
    final shloka = chapter.shlokas.firstWhere(
      (element) => element.verseNumber == verse,
      orElse: () => const Shloka(),
    );

    if (shloka.verseNumber == null) {
      return const NotFound();
    }

    final number = chapter.chapterNumber ?? 0;
    final completedVerses = completed[number] ?? <int>[];
    final done = completedVerses.contains(verse);
    final mobile = compact(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          shloka.metaOf(locale),
          maxLines: 2,
        ),
        actions: [
          Checkbox.adaptive(
            value: done,
            onChanged: (value) {
              if (value == true) {
                context.read<GitaBloc>().add(MarkedAsRead(chapter.copyWith(shlokas: [
                      Shloka(
                        verseNumber: verse,
                      ),
                      ...chapter.shlokas.where((element) =>
                          completedVerses.contains(element.verseNumber))
                    ])));
                return;
              }
              context.read<GitaBloc>().add(
                    MarkedAsUnRead(
                      chapter.copyWith(
                          shlokas: [
                        ...chapter.shlokas.where(
                          (element) =>
                              completedVerses.contains(element.verseNumber),
                        )
                      ]..removeWhere(
                              (element) => element.verseNumber == verse)),
                    ),
                  );
            },
          ),

          /// share button
          PopupMenuButton<_ShareAction>(
            icon: const Icon(LucideIcons.share),
            onSelected: (action) async {
              final url =
                  'https://shrimadbhagavadgita.web.app/chapter/$number/verse/$verse';
              final title = shloka.metaOf(locale);
              final sanskrit = (shloka.shlok ?? '').trim();
              final translation = (locale.languageCode == 'hi'
                      ? (shloka.htsrsd ?? shloka.htstma ?? shloka.etsga ?? '')
                      : (shloka.etsga ??
                          shloka.etssa ??
                          shloka.englishmeaning ??
                          ''))
                  .trim();

              if (action == _ShareAction.image) {
                await ShareCardSheet.show(
                  context,
                  reference: 'Chapter $number · Verse $verse',
                  sanskrit: sanskrit,
                  translation: translation,
                  footer: 'Shared via Gita AI',
                  fileName: 'gita-$number-$verse.png',
                  shareText: url,
                  isHindi: locale.languageCode == 'hi',
                );
                return;
              }

              final shareText = [
                title,
                if (sanskrit.isNotEmpty) '',
                if (sanskrit.isNotEmpty) sanskrit,
                if (translation.isNotEmpty) '',
                if (translation.isNotEmpty) translation,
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
                ShareParams(text: shareText, subject: title),
              );
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: _ShareAction.image,
                child: Row(
                  children: [
                    Icon(LucideIcons.image),
                    SizedBox(width: 12.0),
                    Text('Share as image'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: _ShareAction.text,
                child: Row(
                  children: [
                    Icon(LucideIcons.type),
                    SizedBox(width: 12.0),
                    Text('Share as text'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        physics: const BouncingScrollPhysics(),
        children: [
          if (mobile)
            const Image(
              image: AssetImage("gita/krishna.png"),
              fit: BoxFit.contain,
            ),
          const SizedBox(
            height: 16.0,
          ),
          SelectableText(
            shloka.shlok ?? '',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          Builder(
            builder: (context) {
              if (locale.languageCode == 'hi') {
                return Column(
                  children: [
                    const SizedBox(
                      height: 16.0,
                    ),
                    ExpansionTile(
                      initiallyExpanded: true,
                      title: SelectableText(
                        '${shloka.metahi ?? ''} अनुवाद/टिप्पणी',
                      ),
                      children: [
                        ListTile(
                          title: SelectableText(
                            'अनुवाद',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        if (shloka.htsrsd != null)
                          Column(
                            children: [
                              ListTile(
                                title: SelectableText(
                                  '${shloka.htsrsd ?? ''}\n\n -----\n**Swami Ramsukhdas Ji**\n-----\n',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              const Divider(),
                            ],
                          ),
                        if (shloka.htstma != null)
                          Column(
                            children: [
                              ListTile(
                                title: SelectableText(
                                  '${shloka.htstma ?? ''}\n\n -----\n**Swami Tejomayananda Saraswati Ji**\n-----\n',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              const Divider(),
                            ],
                          ),
                        ListTile(
                          title: SelectableText(
                            'टिप्पणी',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        if (shloka.hcsrsd != null)
                          Column(
                            children: [
                              ListTile(
                                title: SelectableText(
                                  '${shloka.hcsrsd ?? ''}\n\n -----\n**Swami Ramsukhdas Ji**\n-----\n',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              const Divider(),
                            ],
                          ),
                        if (shloka.hcsca != null)
                          Column(
                            children: [
                              ListTile(
                                title: SelectableText(
                                  '${shloka.hcsca ?? ''}\n\n -----\n**Swami Chinmayananda Saraswati Ji**\n-----\n',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              const Divider(),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(
                      height: 16.0,
                    ),
                    if (shloka.transliteration != null)
                      ListTile(
                        title: SelectableText(
                          shloka.englishmeaning ?? '',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    const SizedBox(
                      height: 16.0,
                    ),
                    if (shloka.transliteration != null)
                      ListTile(
                        title: SelectableText(
                          shloka.transliteration ?? '',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    const SizedBox(
                      height: 16.0,
                    ),
                    ExpansionTile(
                      title: SelectableText(
                          '${shloka.meta ?? ''} Translation/Commentary'),
                      children: [
                        ListTile(
                          title: SelectableText(
                            'Translation',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        if (shloka.etsga != null)
                          Column(
                            children: [
                              ListTile(
                                title: SelectableText(
                                  '${shloka.etsga ?? ''}\n\n -----\n**Swami Gambirananda Ji**\n-----\n',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              const Divider(),
                            ],
                          ),
                        if (shloka.etssa != null)
                          Column(
                            children: [
                              ListTile(
                                title: SelectableText(
                                  '${shloka.etssa ?? ''}\n\n -----\n**Swami Sivananda Ji Maharaj**\n-----\n',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              const Divider(),
                            ],
                          ),
                        if (shloka.etdss != null)
                          Column(
                            children: [
                              ListTile(
                                title: SelectableText(
                                  '${shloka.etdss ?? ''}\n\n -----\n**Dr. S. Sankaranarayan Ji**\n-----\n',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              const Divider(),
                            ],
                          ),

                        // Commentary
                        ListTile(
                          title: SelectableText(
                            'Commentary',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        /*
                        /// [ecssa]  English Commentary by **Swami Sivananda Ji Maharaj**
      String? ecssa;
            
      /// [scetsga]  English Commentary (Trans.) By **Sri Shankaracharya Ji**
      String? scetsga;
            
      /// [scetdss]  English Commentary (Trans.) By **Dr. S. Sankaranarayan Ji**
      String? scetdss;
            
      /// [scetssa]  English Commentary (Trans.) By **Ramanuja Ji**
      String? scetssa;
            
      /// [chakravarthi]  English Commentary By **Vishwanath Chakravarti Thakur Ji**
      String? chakravarthi;
            
      /// [rudra]  English Commentary by Rudra Vaishnava Sampradaya
      String? rudra;
            
      /// [brahma]  English Commentary by Brahma Vaishnava Sampradaya
      String? brahma;
            
      /// [shri]  English Commentary by Shri Vaishnava Sampradaya
      String? shri;
            
      /// [kumar]  English Commentary by Kumara Vaishnava Sampradaya
      String? kumar;
                        */
                        if (shloka.ecssa != null)
                          Column(
                            children: [
                              ListTile(
                                title: SelectableText(
                                  '${shloka.ecssa ?? ''}\n\n -----\n**Swami Sivananda Ji Maharaj**\n-----\n',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              const Divider(),
                            ],
                          ),

                        if (shloka.scetsga != null)
                          Column(
                            children: [
                              ListTile(
                                title: SelectableText(
                                  '${shloka.scetsga ?? ''}\n\n -----\n**Sri Shankaracharya Ji**\n-----\n',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        if (shloka.scetdss != null)
                          Column(
                            children: [
                              ListTile(
                                title: SelectableText(
                                  '${shloka.scetdss ?? ''}\n\n -----\n**Dr. S. Sankaranarayan Ji**\n-----\n',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),

                        if (shloka.scetssa != null)
                          Column(
                            children: [
                              ListTile(
                                title: SelectableText(
                                  '${shloka.scetssa ?? ''}\n\n -----\n**Ramanuja Ji**\n-----\n',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),

                        if (shloka.chakravarthi != null)
                          Column(
                            children: [
                              ListTile(
                                title: SelectableText(
                                  '${shloka.chakravarthi ?? ''}\n\n -----\n**Vishwanath Chakravarti Thakur Ji**\n-----\n',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),

                        if (shloka.rudra != null)
                          Column(
                            children: [
                              ListTile(
                                title: SelectableText(
                                  '${shloka.rudra ?? ''}\n\n -----\n**Rudra Vaishnava Sampradaya**\n-----\n',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),

                        if (shloka.brahma != null)
                          Column(
                            children: [
                              ListTile(
                                title: SelectableText(
                                  '${shloka.brahma ?? ''}\n\n -----\n**Brahma Vaishnava Sampradaya**\n-----\n',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  if (shloka.transliteration != null)
                    ListTile(
                      title: SelectableText(
                        shloka.englishmeaning ?? '',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  const SizedBox(
                    height: 16.0,
                  ),
                  if (shloka.transliteration != null)
                    ListTile(
                      title: SelectableText(
                        shloka.transliteration ?? '',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  const SizedBox(
                    height: 16.0,
                  ),
                  ExpansionTile(
                    initiallyExpanded: true,
                    title: SelectableText(
                        '${shloka.meta ?? ''} Translation/Commentary'),
                    children: [
                      ListTile(
                        title: SelectableText(
                          'Translation',
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                      if (shloka.etsga != null)
                        Column(
                          children: [
                            ListTile(
                              title: SelectableText(
                                '${shloka.etsga ?? ''}\n\n -----\n**Swami Gambirananda Ji**\n-----\n',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            const Divider(),
                          ],
                        ),
                      if (shloka.etssa != null)
                        Column(
                          children: [
                            ListTile(
                              title: SelectableText(
                                '${shloka.etssa ?? ''}\n\n -----\n**Swami Sivananda Ji Maharaj**\n-----\n',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            const Divider(),
                          ],
                        ),
                      if (shloka.etdss != null)
                        Column(
                          children: [
                            ListTile(
                              title: SelectableText(
                                '${shloka.etdss ?? ''}\n\n -----\n**Dr. S. Sankaranarayan Ji**\n-----\n',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            const Divider(),
                          ],
                        ),

                      // Commentary
                      ListTile(
                        title: SelectableText(
                          'Commentary',
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                      /*
                        /// [ecssa]  English Commentary by **Swami Sivananda Ji Maharaj**
      String? ecssa;
            
      /// [scetsga]  English Commentary (Trans.) By **Sri Shankaracharya Ji**
      String? scetsga;
            
      /// [scetdss]  English Commentary (Trans.) By **Dr. S. Sankaranarayan Ji**
      String? scetdss;
            
      /// [scetssa]  English Commentary (Trans.) By **Ramanuja Ji**
      String? scetssa;
            
      /// [chakravarthi]  English Commentary By **Vishwanath Chakravarti Thakur Ji**
      String? chakravarthi;
            
      /// [rudra]  English Commentary by Rudra Vaishnava Sampradaya
      String? rudra;
            
      /// [brahma]  English Commentary by Brahma Vaishnava Sampradaya
      String? brahma;
            
      /// [shri]  English Commentary by Shri Vaishnava Sampradaya
      String? shri;
            
      /// [kumar]  English Commentary by Kumara Vaishnava Sampradaya
      String? kumar;
                        */
                      if (shloka.ecssa != null)
                        Column(
                          children: [
                            ListTile(
                              title: SelectableText(
                                '${shloka.ecssa ?? ''}\n\n -----\n**Swami Sivananda Ji Maharaj**\n-----\n',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            const Divider(),
                          ],
                        ),

                      if (shloka.scetsga != null)
                        Column(
                          children: [
                            ListTile(
                              title: SelectableText(
                                '${shloka.scetsga ?? ''}\n\n -----\n**Sri Shankaracharya Ji**\n-----\n',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      if (shloka.scetdss != null)
                        Column(
                          children: [
                            ListTile(
                              title: SelectableText(
                                '${shloka.scetdss ?? ''}\n\n -----\n**Dr. S. Sankaranarayan Ji**\n-----\n',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),

                      if (shloka.scetssa != null)
                        Column(
                          children: [
                            ListTile(
                              title: SelectableText(
                                '${shloka.scetssa ?? ''}\n\n -----\n**Ramanuja Ji**\n-----\n',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),

                      if (shloka.chakravarthi != null)
                        Column(
                          children: [
                            ListTile(
                              title: SelectableText(
                                '${shloka.chakravarthi ?? ''}\n\n -----\n**Vishwanath Chakravarti Thakur Ji**\n-----\n',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),

                      if (shloka.rudra != null)
                        Column(
                          children: [
                            ListTile(
                              title: SelectableText(
                                '${shloka.rudra ?? ''}\n\n -----\n**Rudra Vaishnava Sampradaya**\n-----\n',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),

                      if (shloka.brahma != null)
                        Column(
                          children: [
                            ListTile(
                              title: SelectableText(
                                '${shloka.brahma ?? ''}\n\n -----\n**Brahma Vaishnava Sampradaya**\n-----\n',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(
                    height: 16.0,
                  ),
                  ExpansionTile(
                    title: SelectableText(
                      '${shloka.metahi ?? ''} अनुवाद/टिप्पणी',
                    ),
                    children: [
                      ListTile(
                        title: SelectableText(
                          'अनुवाद',
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                      if (shloka.htsrsd != null)
                        Column(
                          children: [
                            ListTile(
                              title: SelectableText(
                                '${shloka.htsrsd ?? ''}\n\n -----\n**Swami Ramsukhdas Ji**\n-----\n',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            const Divider(),
                          ],
                        ),
                      if (shloka.htstma != null)
                        Column(
                          children: [
                            ListTile(
                              title: SelectableText(
                                '${shloka.htstma ?? ''}\n\n -----\n**Swami Tejomayananda Saraswati Ji**\n-----\n',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            const Divider(),
                          ],
                        ),
                      ListTile(
                        title: SelectableText(
                          'टिप्पणी',
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                      if (shloka.hcsrsd != null)
                        Column(
                          children: [
                            ListTile(
                              title: SelectableText(
                                '${shloka.hcsrsd ?? ''}\n\n -----\n**Swami Ramsukhdas Ji**\n-----\n',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            const Divider(),
                          ],
                        ),
                      if (shloka.hcsca != null)
                        Column(
                          children: [
                            ListTile(
                              title: SelectableText(
                                '${shloka.hcsca ?? ''}\n\n -----\n**Swami Chinmayananda Saraswati Ji**\n-----\n',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            const Divider(),
                          ],
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
