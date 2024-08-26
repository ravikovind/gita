import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_microsoft_clarity/flutter_microsoft_clarity.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:gita/core/route/router.dart';
import 'package:gita/data/repositories/repository.dart';
import 'package:gita/data/services/service.dart';
import 'package:gita/gita/gita_bloc.dart';
import 'package:gita/localization/localization_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:gita/theme/theme_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry, kIsWeb;
import 'package:path_provider/path_provider.dart';

Future<void> main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();

    /// [usePathUrlStrategy] is used to set the url path strategy of the application.
    if (kIsWeb) usePathUrlStrategy();
    if (kIsWeb) GoRouter.optionURLReflectsImperativeAPIs = true;

    /// [LicenseRegistry] is used to add the license of the application.
    LicenseRegistry.addLicense(() async* {
      final license = await rootBundle.loadString('fonts/OFL.txt');
      yield LicenseEntryWithLineBreaks(['google_fonts'], license);
    });

    /// init hydrated bloc
    HydratedBloc.storage = await HydratedStorage.build(
      storageDirectory: kIsWeb
          ? HydratedStorage.webStorageDirectory
          : await getApplicationDocumentsDirectory(),
    );

    // var clarity = FlutterMicrosoftClarity();
    // await clarity.initialize('no5zc7hoew');
  } on Exception catch (_) {
    // ignore: avoid_print
    print('Error initializing clarity');
  }
  return runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          /// gita
          BlocProvider<GitaBloc>(
            create: (context) => GitaBloc(
              repository: RepositoryImpl(service: Service()),
            )..add(Chapters()),
          ),

          /// theme
          BlocProvider<ThemeBloc>(
            create: (context) => ThemeBloc(),
          ),

          /// localization
          BlocProvider<LocalizationBloc>(
            create: (context) => LocalizationBloc(),
          ),
        ],
        child: BlocBuilder<ThemeBloc, ThemeMode>(
          builder: (context, mode) =>
              BlocBuilder<LocalizationBloc, LocalizationState>(
            builder: (context, state) => MaterialApp.router(
              debugShowCheckedModeBanner: false,
              locale: state.locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              onGenerateTitle: (context) =>
                  AppLocalizations.of(context)?.app ?? "Bhagavad Gita",
              theme: ThemeData(
                useMaterial3: true,
                fontFamily: 'Mukta',
                colorScheme: lightColorScheme,
                pageTransitionsTheme: PageTransitionsTheme(
                  builders:
                      Map<TargetPlatform, PageTransitionsBuilder>.fromIterable(
                    TargetPlatform.values,
                    value: (_) => const FadeUpwardsPageTransitionsBuilder(),
                  ),
                ),
              ),
              darkTheme: ThemeData(
                useMaterial3: true,
                fontFamily: 'Mukta',
                colorScheme: darkColorScheme,
                pageTransitionsTheme: PageTransitionsTheme(
                  builders:
                      Map<TargetPlatform, PageTransitionsBuilder>.fromIterable(
                    TargetPlatform.values,
                    value: (_) => const FadeUpwardsPageTransitionsBuilder(),
                  ),
                ),
              ),
              themeMode: mode,
              routerConfig: AppRouter().router,
            ),
          ),
        ),
      );
}

const lightColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFFFF9933),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFEADDFF),
  onPrimaryContainer: Color(0xFF21005D),
  secondary: Color(0xFF625B71),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFE8DEF8),
  onSecondaryContainer: Color(0xFF1D192B),
  tertiary: Color(0xFF7D5260),
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFFFD8E4),
  onTertiaryContainer: Color(0xFF31111D),
  error: Color(0xFFB3261E),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFF9DEDC),
  onErrorContainer: Color(0xFF410E0B),
  outline: Color(0xFF79747E),
  surface: Color(0xFFFFFBFE),
  onSurface: Color(0xFF1C1B1F),
  surfaceContainerHighest: Color(0xFFE7E0EC),
  onSurfaceVariant: Color(0xFF49454F),
  inverseSurface: Color(0xFF313033),
  onInverseSurface: Color(0xFFF4EFF4),
  inversePrimary: Color(0xFFD0BCFF),
  shadow: Color(0xFF000000),
  surfaceTint: Color(0xFF6750A4),
  outlineVariant: Color(0xFFCAC4D0),
  scrim: Color(0xFF000000),
);

const darkColorScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFFFF9933),
  onPrimary: Color(0xFF381E72),
  primaryContainer: Color(0xFF4F378B),
  onPrimaryContainer: Color(0xFFEADDFF),
  secondary: Color(0xFFCCC2DC),
  onSecondary: Color(0xFF332D41),
  secondaryContainer: Color(0xFF4A4458),
  onSecondaryContainer: Color(0xFFE8DEF8),
  tertiary: Color(0xFFEFB8C8),
  onTertiary: Color(0xFF492532),
  tertiaryContainer: Color(0xFF633B48),
  onTertiaryContainer: Color(0xFFFFD8E4),
  error: Color(0xFFF2B8B5),
  onError: Color(0xFF601410),
  errorContainer: Color(0xFF8C1D18),
  onErrorContainer: Color(0xFFF9DEDC),
  outline: Color(0xFF938F99),
  surface: Color(0xFF1C1B1F),
  onSurface: Color(0xFFE6E1E5),
  surfaceContainerHighest: Color(0xFF49454F),
  onSurfaceVariant: Color(0xFFCAC4D0),
  inverseSurface: Color(0xFFE6E1E5),
  onInverseSurface: Color(0xFF313033),
  inversePrimary: Color(0xFF6750A4),
  shadow: Color(0xFF000000),
  surfaceTint: Color(0xFFD0BCFF),
  outlineVariant: Color(0xFF49454F),
  scrim: Color(0xFF000000),
);

// project: gita
// clarity - no5zc7hoew
