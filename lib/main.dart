import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
  primary: Color(0xff8f4e00),
  surfaceTint: Color(0xff8f4e00),
  onPrimary: Color(0xffffffff),
  primaryContainer: Color(0xffffa757),
  onPrimaryContainer: Color(0xff492500),
  secondary: Color(0xff81552d),
  onSecondary: Color(0xffffffff),
  secondaryContainer: Color(0xffffcba1),
  onSecondaryContainer: Color(0xff5d3712),
  tertiary: Color(0xff5c6300),
  onTertiary: Color(0xffffffff),
  tertiaryContainer: Color(0xffb8c43b),
  onTertiaryContainer: Color(0xff2d3100),
  error: Color(0xffba1a1a),
  onError: Color(0xffffffff),
  errorContainer: Color(0xffffdad6),
  onErrorContainer: Color(0xff410002),
  surface: Color(0xfffff8f5),
  onSurface: Color(0xff231a13),
  onSurfaceVariant: Color(0xff554336),
  outline: Color(0xff887364),
  outlineVariant: Color(0xffdbc2b0),
  shadow: Color(0xff000000),
  scrim: Color(0xff000000),
  inverseSurface: Color(0xff392e27),
  inversePrimary: Color(0xffffb77a),
  primaryFixed: Color(0xffffdcc2),
  onPrimaryFixed: Color(0xff2e1500),
  primaryFixedDim: Color(0xffffb77a),
  onPrimaryFixedVariant: Color(0xff6d3a00),
  secondaryFixed: Color(0xffffdcc2),
  onSecondaryFixed: Color(0xff2e1500),
  secondaryFixedDim: Color(0xfff5bb8b),
  onSecondaryFixedVariant: Color(0xff653d18),
  tertiaryFixed: Color(0xffdfec5e),
  onTertiaryFixed: Color(0xff1a1d00),
  tertiaryFixedDim: Color(0xffc3cf45),
  onTertiaryFixedVariant: Color(0xff454b00),
  surfaceDim: Color(0xffe8d7cb),
  surfaceBright: Color(0xfffff8f5),
  surfaceContainerLowest: Color(0xffffffff),
  surfaceContainerLow: Color(0xfffff1e8),
  surfaceContainer: Color(0xfffdebdf),
  surfaceContainerHigh: Color(0xfff7e5d9),
  surfaceContainerHighest: Color(0xfff1dfd3),
);

const darkColorScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xffffcba1),
  surfaceTint: Color(0xffffb77a),
  onPrimary: Color(0xff4c2700),
  primaryContainer: Color(0xfff8932d),
  onPrimaryContainer: Color(0xff361a00),
  secondary: Color(0xfff5bb8b),
  onSecondary: Color(0xff4b2804),
  secondaryContainer: Color(0xff5a340f),
  onSecondaryContainer: Color(0xffffc595),
  tertiary: Color(0xffd0dd52),
  onTertiary: Color(0xff2f3300),
  tertiaryContainer: Color(0xffa7b32a),
  onTertiaryContainer: Color(0xff1f2200),
  error: Color(0xffffb4ab),
  onError: Color(0xff690005),
  errorContainer: Color(0xff93000a),
  onErrorContainer: Color(0xffffdad6),
  surface: Color(0xff1a120b),
  onSurface: Color(0xfff1dfd3),
  onSurfaceVariant: Color(0xffdbc2b0),
  outline: Color(0xffa38d7c),
  outlineVariant: Color(0xff554336),
  shadow: Color(0xff000000),
  scrim: Color(0xff000000),
  inverseSurface: Color(0xfff1dfd3),
  inversePrimary: Color(0xff8f4e00),
  primaryFixed: Color(0xffffdcc2),
  onPrimaryFixed: Color(0xff2e1500),
  primaryFixedDim: Color(0xffffb77a),
  onPrimaryFixedVariant: Color(0xff6d3a00),
  secondaryFixed: Color(0xffffdcc2),
  onSecondaryFixed: Color(0xff2e1500),
  secondaryFixedDim: Color(0xfff5bb8b),
  onSecondaryFixedVariant: Color(0xff653d18),
  tertiaryFixed: Color(0xffdfec5e),
  onTertiaryFixed: Color(0xff1a1d00),
  tertiaryFixedDim: Color(0xffc3cf45),
  onTertiaryFixedVariant: Color(0xff454b00),
  surfaceDim: Color(0xff1a120b),
  surfaceBright: Color(0xff42372f),
  surfaceContainerLowest: Color(0xff140d07),
  surfaceContainerLow: Color(0xff231a13),
  surfaceContainer: Color(0xff271e17),
  surfaceContainerHigh: Color(0xff322820),
  surfaceContainerHighest: Color(0xff3d332b),
);
