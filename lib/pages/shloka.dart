import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gita/core/utils/extenstions.dart';
import 'package:gita/gita/gita_bloc.dart';

class ShlokaPage extends StatelessWidget {
  const ShlokaPage({super.key, required this.shloka, required this.chapter});
  final int chapter;
  final int shloka;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final chapters = context.read<GitaBloc>().state.chapters;
    final chapter = chapters.firstWhere(
      (element) => element.chapterNumber == this.chapter,
    );
    final shloks = chapter.shlokas;
    final shloka = shloks[this.shloka - 1];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          shloka.metaOf(locale),
          maxLines: 2,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                'gita/krishna.png',
                fit: BoxFit.cover,
              ),
              const SizedBox(
                height: 16.0,
              ),
              Text(
                shloka.slok ?? '',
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
                          title: Text(
                            '${shloka.metahi ?? ''} अनुवाद/टिप्पणी',
                          ),
                          children: [
                            ListTile(
                              title: Text(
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
                                    title: Text(
                                      '${shloka.htsrsd ?? ''}\n\n -----\n**Swami Ramsukhdas Ji**\n-----\n',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ),
                                  const Divider(),
                                ],
                              ),
                            if (shloka.htstma != null)
                              Column(
                                children: [
                                  ListTile(
                                    title: Text(
                                      '${shloka.htstma ?? ''}\n\n -----\n**Swami Tejomayananda Saraswati Ji**\n-----\n',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ),
                                  const Divider(),
                                ],
                              ),
                            ListTile(
                              title: Text(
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
                                    title: Text(
                                      '${shloka.hcsrsd ?? ''}\n\n -----\n**Swami Ramsukhdas Ji**\n-----\n',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ),
                                  const Divider(),
                                ],
                              ),
                            if (shloka.hcsca != null)
                              Column(
                                children: [
                                  ListTile(
                                    title: Text(
                                      '${shloka.hcsca ?? ''}\n\n -----\n**Swami Chinmayananda Saraswati Ji**\n-----\n',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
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
                            title: Text(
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
                            title: Text(
                              shloka.transliteration ?? '',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        const SizedBox(
                          height: 16.0,
                        ),
                        ExpansionTile(
                          title: Text(
                              '${shloka.meta ?? ''} Translation/Commentary'),
                          children: [
                            ListTile(
                              title: Text(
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
                                    title: Text(
                                      '${shloka.etsga ?? ''}\n\n -----\n**Swami Gambirananda Ji**\n-----\n',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ),
                                  const Divider(),
                                ],
                              ),
                            if (shloka.etssa != null)
                              Column(
                                children: [
                                  ListTile(
                                    title: Text(
                                      '${shloka.etssa ?? ''}\n\n -----\n**Swami Sivananda Ji Maharaj**\n-----\n',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ),
                                  const Divider(),
                                ],
                              ),
                            if (shloka.etdss != null)
                              Column(
                                children: [
                                  ListTile(
                                    title: Text(
                                      '${shloka.etdss ?? ''}\n\n -----\n**Dr. S. Sankaranarayan Ji**\n-----\n',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ),
                                  const Divider(),
                                ],
                              ),

                            // Commentary
                            ListTile(
                              title: Text(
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
                                    title: Text(
                                      '${shloka.ecssa ?? ''}\n\n -----\n**Swami Sivananda Ji Maharaj**\n-----\n',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ),
                                  const Divider(),
                                ],
                              ),

                            if (shloka.scetsga != null)
                              Column(
                                children: [
                                  ListTile(
                                    title: Text(
                                      '${shloka.scetsga ?? ''}\n\n -----\n**Sri Shankaracharya Ji**\n-----\n',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            if (shloka.scetdss != null)
                              Column(
                                children: [
                                  ListTile(
                                    title: Text(
                                      '${shloka.scetdss ?? ''}\n\n -----\n**Dr. S. Sankaranarayan Ji**\n-----\n',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ),
                                ],
                              ),

                            if (shloka.scetssa != null)
                              Column(
                                children: [
                                  ListTile(
                                    title: Text(
                                      '${shloka.scetssa ?? ''}\n\n -----\n**Ramanuja Ji**\n-----\n',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ),
                                ],
                              ),

                            if (shloka.chakravarthi != null)
                              Column(
                                children: [
                                  ListTile(
                                    title: Text(
                                      '${shloka.chakravarthi ?? ''}\n\n -----\n**Vishwanath Chakravarti Thakur Ji**\n-----\n',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ),
                                ],
                              ),

                            if (shloka.rudra != null)
                              Column(
                                children: [
                                  ListTile(
                                    title: Text(
                                      '${shloka.rudra ?? ''}\n\n -----\n**Rudra Vaishnava Sampradaya**\n-----\n',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ),
                                ],
                              ),

                            if (shloka.brahma != null)
                              Column(
                                children: [
                                  ListTile(
                                    title: Text(
                                      '${shloka.brahma ?? ''}\n\n -----\n**Brahma Vaishnava Sampradaya**\n-----\n',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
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
                          title: Text(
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
                          title: Text(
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
                        title:
                            Text('${shloka.meta ?? ''} Translation/Commentary'),
                        children: [
                          ListTile(
                            title: Text(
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
                                  title: Text(
                                    '${shloka.etsga ?? ''}\n\n -----\n**Swami Gambirananda Ji**\n-----\n',
                                    textAlign: TextAlign.center,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                                const Divider(),
                              ],
                            ),
                          if (shloka.etssa != null)
                            Column(
                              children: [
                                ListTile(
                                  title: Text(
                                    '${shloka.etssa ?? ''}\n\n -----\n**Swami Sivananda Ji Maharaj**\n-----\n',
                                    textAlign: TextAlign.center,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                                const Divider(),
                              ],
                            ),
                          if (shloka.etdss != null)
                            Column(
                              children: [
                                ListTile(
                                  title: Text(
                                    '${shloka.etdss ?? ''}\n\n -----\n**Dr. S. Sankaranarayan Ji**\n-----\n',
                                    textAlign: TextAlign.center,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                                const Divider(),
                              ],
                            ),

                          // Commentary
                          ListTile(
                            title: Text(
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
                                  title: Text(
                                    '${shloka.ecssa ?? ''}\n\n -----\n**Swami Sivananda Ji Maharaj**\n-----\n',
                                    textAlign: TextAlign.center,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                                const Divider(),
                              ],
                            ),

                          if (shloka.scetsga != null)
                            Column(
                              children: [
                                ListTile(
                                  title: Text(
                                    '${shloka.scetsga ?? ''}\n\n -----\n**Sri Shankaracharya Ji**\n-----\n',
                                    textAlign: TextAlign.center,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          if (shloka.scetdss != null)
                            Column(
                              children: [
                                ListTile(
                                  title: Text(
                                    '${shloka.scetdss ?? ''}\n\n -----\n**Dr. S. Sankaranarayan Ji**\n-----\n',
                                    textAlign: TextAlign.center,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),

                          if (shloka.scetssa != null)
                            Column(
                              children: [
                                ListTile(
                                  title: Text(
                                    '${shloka.scetssa ?? ''}\n\n -----\n**Ramanuja Ji**\n-----\n',
                                    textAlign: TextAlign.center,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),

                          if (shloka.chakravarthi != null)
                            Column(
                              children: [
                                ListTile(
                                  title: Text(
                                    '${shloka.chakravarthi ?? ''}\n\n -----\n**Vishwanath Chakravarti Thakur Ji**\n-----\n',
                                    textAlign: TextAlign.center,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),

                          if (shloka.rudra != null)
                            Column(
                              children: [
                                ListTile(
                                  title: Text(
                                    '${shloka.rudra ?? ''}\n\n -----\n**Rudra Vaishnava Sampradaya**\n-----\n',
                                    textAlign: TextAlign.center,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),

                          if (shloka.brahma != null)
                            Column(
                              children: [
                                ListTile(
                                  title: Text(
                                    '${shloka.brahma ?? ''}\n\n -----\n**Brahma Vaishnava Sampradaya**\n-----\n',
                                    textAlign: TextAlign.center,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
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
                        title: Text(
                          '${shloka.metahi ?? ''} अनुवाद/टिप्पणी',
                        ),
                        children: [
                          ListTile(
                            title: Text(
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
                                  title: Text(
                                    '${shloka.htsrsd ?? ''}\n\n -----\n**Swami Ramsukhdas Ji**\n-----\n',
                                    textAlign: TextAlign.center,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                                const Divider(),
                              ],
                            ),
                          if (shloka.htstma != null)
                            Column(
                              children: [
                                ListTile(
                                  title: Text(
                                    '${shloka.htstma ?? ''}\n\n -----\n**Swami Tejomayananda Saraswati Ji**\n-----\n',
                                    textAlign: TextAlign.center,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                                const Divider(),
                              ],
                            ),
                          ListTile(
                            title: Text(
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
                                  title: Text(
                                    '${shloka.hcsrsd ?? ''}\n\n -----\n**Swami Ramsukhdas Ji**\n-----\n',
                                    textAlign: TextAlign.center,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                                const Divider(),
                              ],
                            ),
                          if (shloka.hcsca != null)
                            Column(
                              children: [
                                ListTile(
                                  title: Text(
                                    '${shloka.hcsca ?? ''}\n\n -----\n**Swami Chinmayananda Saraswati Ji**\n-----\n',
                                    textAlign: TextAlign.center,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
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
        ),
      ),
    );
  }
}
