import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:gita/core/route/routes.dart';
import 'package:gita/core/utils/contants.dart';
import 'package:gita/core/utils/extenstions.dart';
import 'package:gita/core/utils/theme.dart';
import 'package:gita/l10n/app_localizations.dart';
import 'package:gita/localization/localization_bloc.dart';
import 'package:gita/theme/theme_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.settings ?? "Settings",
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (kIsWeb)
              ExpansionTile(
                title: const Text(
                  "Mobile Versions",
                ),
                subtitle: Text(
                  "Download the app on your mobile device to get the best experience.",
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2.4,
                        wordSpacing: 2.4,
                      ),
                ),
                children: [
                  ListTile(
                    title: const Text(
                      "Android, Tab, Android TV & Wear OS(Watch)",
                    ),
                    subtitle: Text(
                      "Download & Install from Google Play Store",
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.4,
                            wordSpacing: 2.4,
                          ),
                    ),
                    trailing: const Icon(LucideIcons.share),
                    onTap: () async {
                      final uri = Uri.parse(
                        'https://play.app.goo.gl/?link=https://$kAndroidURL',
                      );
                      await launchUrl(uri);
                    },
                  ),
                  ListTile(
                    title: const Text(
                      "Windows",
                    ),
                    subtitle: Text(
                      "Coming Soon",
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .error
                                .withValues(alpha: 0.8),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.4,
                            wordSpacing: 2.4,
                          ),
                    ),
                    trailing: const Icon(LucideIcons.share),
                  ),
                  ListTile(
                    title: const Text(
                      "iOS, MacOS & iPadOS",
                    ),
                    subtitle: Text(
                      "Coming Soon",
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .error
                                .withValues(alpha: 0.8),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.4,
                            wordSpacing: 2.4,
                          ),
                    ),
                    trailing: const Icon(LucideIcons.share),
                  ),
                ],
              )
            else
              ListTile(
                title: Text(
                  AppLocalizations.of(context)?.webVersion ?? "Web Version",
                ),
                subtitle: Text(
                  "shrimadbhagavadgita.web.app",
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2.4,
                        wordSpacing: 2.4,
                      ),
                ),
                trailing: const Icon(LucideIcons.share),
                onTap: () async {
                  final uri = Uri(
                    path: 'shrimadbhagavadgita.web.app',
                    scheme: 'https',
                  );
                  await launchUrl(uri);
                },
              ),
            ExpansionTile(
              title: Text(
                AppLocalizations.of(context)?.theme ?? 'Theme',
              ),
              childrenPadding: EdgeInsets.zero,
              children: [
                ...ThemeMode.values.map(
                  (mode) => RadioListTile<ThemeMode>(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      mode.name == 'system'
                          ? AppLocalizations.of(context)?.themeSystem ??
                              'System'
                          : mode.name == 'light'
                              ? AppLocalizations.of(context)?.themeLight ??
                                  'Light'
                              : mode.name == 'dark'
                                  ? AppLocalizations.of(context)?.themeDark ??
                                      'Dark'
                                  : mode.name.capitalize,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    value: mode,
                    groupValue: context.read<ThemeBloc>().state.$1,
                    onChanged: (value) {
                      if (value == null) return;
                      context.read<ThemeBloc>().add(SetTheme(mode: value));
                    },
                  ),
                ),
              ],
            ),
            ExpansionTile(
              title: Text(
                AppLocalizations.of(context)?.fontSize ?? 'Font Size',
              ),
              childrenPadding: EdgeInsets.zero,
              children: [
                ...TextSizeMode.values.map(
                  (mode) => RadioListTile<TextSizeMode>(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      mode.name == 'small'
                          ? AppLocalizations.of(context)?.fontSizeSmall ??
                              'Small'
                          : mode.name == 'normal'
                              ? AppLocalizations.of(context)?.fontSizeNormal ??
                                  'Normal'
                              : mode.name == 'large'
                                  ? AppLocalizations.of(context)
                                          ?.fontSizeLarge ??
                                      'Large'
                                  : mode.name == 'xl'
                                      ? AppLocalizations.of(context)
                                              ?.fontSizeXl ??
                                          'Extra Large'
                                      : mode.name.capitalize,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    value: mode,
                    groupValue: context.read<ThemeBloc>().state.$2,
                    onChanged: (value) {
                      if (value == null) return;
                      context.read<ThemeBloc>().add(SetFontSize(mode: value));
                    },
                  ),
                ),
              ],
            ),
            ExpansionTile(
              title: Text(
                AppLocalizations.of(context)?.language ?? 'Language',
              ),
              childrenPadding: EdgeInsets.zero,
              children: AppLocalizations.supportedLocales
                  .map(
                    (locale) => RadioListTile<Locale>(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        locale.languageCodeInEnglish,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      value: locale,
                      groupValue: Localizations.localeOf(context),
                      onChanged: (value) {
                        if (value == null) return;
                        BlocProvider.of<LocalizationBloc>(context).add(
                          ChangeLanguage(locale: value),
                        );
                      },
                    ),
                  )
                  .toList(),
            ),
            ListTile(
              title: Text(
                AppLocalizations.of(context)?.about ?? "About",
              ),
              trailing: const Icon(LucideIcons.book_type),
              onTap: () => context.pushNamed(kAboutUsRoute),
            ),
            ListTile(
              title: Text(
                AppLocalizations.of(context)?.privacyPolicy ?? "Privacy Policy",
              ),
              trailing: const Icon(LucideIcons.globe_lock),
              onTap: () => context.pushNamed(kPrivacyPolicyRoute),
            ),
            ListTile(
              title: Text(
                AppLocalizations.of(context)?.termsOfService ??
                    "Terms of Service",
              ),
              trailing: const Icon(LucideIcons.book_copy),
              onTap: () => context.pushNamed(kTermsAndConditionsRoute),
            ),
            ListTile(
              title: Text(
                AppLocalizations.of(context)?.contactUs ?? "Contact us",
              ),
              trailing: const Icon(LucideIcons.contact),
              onTap: () => context.pushNamed(kContactUsRoute),
            ),
            ListTile(
              title: Text(
                AppLocalizations.of(context)?.license ?? "License",
              ),
              trailing: const Icon(LucideIcons.book),
              onTap: () async => showLicensePage(
                context: context,
                applicationName:
                    'Bhagavad Gita(श्रीमद् भगवद् गीता [Gita - The Song of The Lord])',
                applicationVersion: '3.0.0',
                applicationIcon: const SizedBox(
                  height: 100.0,
                  width: 100.0,
                  child: Image(
                    image: AssetImage('gita/logo.png'),
                  ),
                ),
              ),
            ),
            const SizedBox(
              height: 64.0,
            ),
            Text(
              "Crafted with ❤️ in India 🇮🇳",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                  ),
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
                      color:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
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
                          LucideIcons.share,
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
        ),
      ),
    );
  }
}
