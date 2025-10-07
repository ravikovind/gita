import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:gita/core/utils/contants.dart';
import 'package:gita/core/utils/extenstions.dart';
import 'package:gita/core/utils/theme.dart';
import 'package:gita/l10n/app_localizations.dart';
import 'package:gita/localization/localization_bloc.dart';
import 'package:gita/theme/theme_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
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
            ListTile(
              title: Text(
                AppLocalizations.of(context)?.about ?? "About",
              ),
              trailing: const Icon(LucideIcons.book_type),
              onTap: () => showModalBottomSheet(
                context: context,
                elevation: 40.0,
                shape: const RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.only(topRight: Radius.circular(32.0)),
                ),
                builder: (context) {
                  return Container(
                    padding: const EdgeInsets.all(16.0),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ListTile(
                              trailing: TextButton(
                            onPressed: () => context.pop(),
                            child: const Text(
                              "Close",
                              style: TextStyle(fontSize: 20.0),
                            ),
                          )),
                          const SizedBox(
                            height: 32.0,
                          ),
                          Text(
                            "卐       ॐ       卐",
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primaryContainer,
                                ),
                          ),
                          SizedBox(
                            height: MediaQuery.of(context).size.width * 0.10,
                          ),
                          Text(
                            "bhagavadgītā\n[श्रीमद् भगवद् गीता]",
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primaryContainer,
                                ),
                          ),
                          Text(
                            "Gita - The Song of The Lord",
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primaryContainer,
                                ),
                          ),
                          const SizedBox(
                            height: 16.0,
                          ),
                          const Text(
                            'The Bhagavad Gita (Sanskrit: भगवद्गीता।, lit. "The Song of God"),\noften referred to as the Gita, is a 701-verse Hindu scripture that is part of the epic Mahabharata (chapters 23–40 of Bhishma Parva), dated to the second century BCE. It is considered to be one of the main holy scriptures for Hinduism.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(
                            height: 16.0,
                          ),
                          Text(
                            "Developed by",
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primaryContainer,
                                ),
                          ),
                          ExpansionTile(
                            title: const Text("Pt. Prashant Tripathi"),
                            subtitle:
                                const Text("Programmer • Developer • Learner"),
                            children: [
                              const Text(
                                "प्रशांत त्रिपाठी\nProgrammer • Developer • Desginer • Learner\nWorking at : TCS\nExperience Level: 6+ years\nInterested in: Technology, Sarcasm, Knowledge.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16.0,
                                ),
                              ),
                              Text(
                                "Special Thanks For Sharing Bhagavad Gita API DATA",
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primaryContainer,
                                    ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final uri = Uri(
                                    path: 'github.com/ptprashanttripathi',
                                    scheme: 'https',
                                  );
                                  await launchUrl(uri);
                                },
                                icon: Icon(LucideIcons.contact,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primaryContainer),
                                label: Text(
                                  "Contact",
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primaryContainer,
                                      ),
                                ),
                              ),
                              const SizedBox(
                                height: 12.0,
                              )
                            ],
                          ),
                          ExpansionTile(
                            title: const Text("Ravi Kovind"),
                            subtitle:
                                const Text("Lead Developer in E-Com Startup"),
                            children: [
                              const Text(
                                "NIT Allahabad Graduate(2021). \nDeveloper • Designer • Learner\nWorking in E-Com Startup\nExperience Level: 3+ years\nInterested in: Technology, startups, businesses, Mobile Application Development.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16.0,
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final uri = Uri(
                                    path: 'ravikovind.github.io',
                                    scheme: 'https',
                                  );
                                  await launchUrl(uri);
                                },
                                icon: Icon(LucideIcons.contact,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primaryContainer),
                                label: Text(
                                  "Contact",
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primaryContainer,
                                      ),
                                ),
                              ),
                              const SizedBox(
                                height: 12.0,
                              )
                            ],
                          ),

                          /// Deependra Bahadur R
                          ExpansionTile(
                            title: const Text("Deependra Bahadur R"),
                            subtitle: const Text("Backend Lead at TingTing"),
                            children: [
                              const Text(
                                "Working at: TingTing\nExperience Level: 2+ years\nInterested in: Mobile Application Development, NodeJs, AI.",
                                textAlign: TextAlign.center,
                              ),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final uri = Uri(
                                    path:
                                        'www.linkedin.com/in/deependra-bahadur-r-b69904221',
                                    scheme: 'https',
                                  );
                                  await launchUrl(uri);
                                },
                                icon: Icon(
                                  LucideIcons.contact,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primaryContainer,
                                ),
                                label: Text(
                                  "Contact",
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primaryContainer,
                                      ),
                                ),
                              ),
                              const SizedBox(
                                height: 12.0,
                              )
                            ],
                          ),
                          const SizedBox(
                            height: 24.0,
                          ),
                          Text(
                            "Crafted with ❤️ in India 🇮🇳",
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                          Text(
                            AppLocalizations.of(context)?.app ?? 'श्रीमद् भगवद् गीता',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(
                            height: 16.0,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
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
                AppLocalizations.of(context)?.rateThisApp ?? "Rate this app",
              ),
              trailing: const Icon(LucideIcons.receipt),
              onTap: () async {
                final uri = Uri.parse(
                  'https://$kAndroidURL',
                );
                await launchUrl(uri);
              },
            ),
            ListTile(
              title: Text(
                AppLocalizations.of(context)?.reportProblem ?? "Report Problem",
              ),
              trailing: const Icon(LucideIcons.bug),
              onTap: () async {
                final uri = Uri.parse(
                  'mailto:joiamore.help@gmail.com?subject=Problem%20Report:%20Bhagavad%20Gita%20Application&body=Please%20describe%20your%20problem%20here',
                );
                await launchUrl(uri);
              },
            ),

            /// share app
            ListTile(
              title: Text(
                AppLocalizations.of(context)?.shareThisApp ?? "Share this app",
              ),
              trailing: const Icon(LucideIcons.share),
              onTap: () async {
                if (kIsWeb) {
                  final uri = Uri(
                    path: 'shrimadbhagavadgita.web.app',
                    scheme: 'https',
                  );
                  await launchUrl(uri);
                  return;
                }
                final text =
                    "Hey, It's a great app to read Bhagavad Gita. Download it from https://$kAndroidURL\nAlso available on Web: https://shrimadbhagavadgita.web.app";
                final params = ShareParams(text: text);
                await SharePlus.instance.share(params);
              },
            ),

            ExpansionTile(
              title: Text(
                AppLocalizations.of(context)?.privacyPolicy ?? "Privacy Policy",
              ),
              trailing: const Icon(LucideIcons.globe_lock),
              children: const [
                Text(
                  "**Privacy Policy**\nRavi Kovind built the bhagavad gita app as a Free app with Pt. Prashant Tripathi's Bhagavad Gita API DATA. This SERVICE is provided by Ravi Kovind at no cost and is intended for use as is. This page is used to inform visitors regarding my policies with the collection, use, and disclosure of Personal Information if anyone decided to use my Service. If you choose to use my Service, then you agree to the collection and use of information in relation to this policy. The Personal Information that I collect is used for providing and improving the Service. I will not use or share your information with anyone except as described in this Privacy Policy. The terms used in this Privacy Policy have the same meanings as in our Terms and Conditions, which is accessible at bhagavad gita unless otherwise defined in this Privacy Policy. **Information Collection and Use** For a better experience, while using our Service, I may require you to provide us with certain personally identifiable information, including but not limited to Nothing. The information that I request will be retained on your device and is not collected by me in any way. The app does use third party services that may collect information used to identify you. Link to privacy policy of third party service providers used by the app *   [Google Play Services]\n(https://www.google.com/policies/privacy/) **Log Data** I want to inform you that whenever you use my Service, in a case of an error in the app I collect data and information (through third party products) on your phone called Log Data. This Log Data may include information such as your device Internet Protocol (“IP”) address, device name, operating system version, the configuration of the app when utilizing my Service, the time and date of your use of the Service, and other statistics. **Cookies** Cookies are files with a small amount of data that are commonly used as anonymous unique identifiers. These are sent to your browser from the websites that you visit and are stored on your device's internal memory. This Service does not use these “cookies” explicitly. However, the app may use third party code and libraries that use “cookies” to collect information and improve their services. You have the option to either accept or refuse these cookies and know when a cookie is being sent to your device. If you choose to refuse our cookies, you may not be able to use some portions of this Service. **Service Providers** I may employ third-party companies and individuals due to the following reasons: *   To facilitate our Service; *   To provide the Service on our behalf; *   To perform Service-related services; or *   To assist us in analyzing how our Service is used. I want to inform users of this Service that these third parties have access to your Personal Information. The reason is to perform the tasks assigned to them on our behalf. However, they are obligated not to disclose or use the information for any other purpose. **Security** I value your trust in providing us your Personal Information, thus we are striving to use commercially acceptable means of protecting it. But remember that no method of transmission over the internet, or method of electronic storage is 100% secure and reliable, and I cannot guarantee its absolute security. **Links to Other Sites** This Service may contain links to other sites. If you click on a third-party link, you will be directed to that site. Note that these external sites are not operated by me. Therefore, I strongly advise you to review the Privacy Policy of these websites. I have no control over and assume no responsibility for the content, privacy policies, or practices of any third-party sites or services. **Children’s Privacy** These Services do not address anyone under the age of 13. I do not knowingly collect personally identifiable information from children under 13 years of age. In the case I discover that a child under 13 has provided me with personal information, I immediately delete this from our servers. If you are a parent or guardian and you are aware that your child has provided us with personal information, please contact me so that I will be able to do necessary actions. **Changes to This Privacy Policy** I may update our Privacy Policy from time to time. Thus, you are advised to review this page periodically for any changes. I will notify you of any changes by posting the new Privacy Policy on this page. This policy is effective as of 2021-05-03 **Contact Us** If you have any questions or suggestions about my Privacy Policy, do not hesitate to contact me at joiamore.help@gmail.com. This privacy policy page was created at [privacypolicytemplate.net] (https://privacypolicytemplate.net) and modified/generated by [App Privacy Policy Generator] (https://app-privacy-policy-generator.nisrulz.com/)",
                  textAlign: TextAlign.center,
                ),
                SizedBox(
                  height: 8.0,
                ),
                Text("Developed with ❤️ in India  🇮🇳"),
                SizedBox(
                  height: 16.0,
                ),
              ],
            ),
            ListTile(
              title: Text(
                AppLocalizations.of(context)?.contactUs ?? "Contact us",
              ),
              trailing: const Icon(LucideIcons.contact),
              onTap: () async {
                final uri = Uri.parse(
                  'mailto:joiamore.help@gmail.com?subject?Bhagavad%20Gita%20App&body=Hey%20Ravi,%20I%20have%20a%20question%20about%20the%20app',
                );
                await launchUrl(uri);
              },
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

            ListTile(
              title: Text(
                AppLocalizations.of(context)?.contribute ?? "Contribute",
              ),
              trailing: const Icon(LucideIcons.heart),
              onTap: () async {
                final uri = Uri.parse(
                  'mailto:joiamore.help@gmail.com?subject=Contribute%20to%20Bhagavad%20Gita%20App&body=Hey%20Ravi,%20I%20want%20to%20contribute%20to%20this%20project',
                );
                await launchUrl(uri);
              },
            ),
            const SizedBox(
              height: 24.0,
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
