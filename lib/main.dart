import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gita/data/repositories/repository.dart';
import 'package:gita/data/services/service.dart';
import 'package:gita/gita/gita_bloc.dart';
import 'package:gita/localization/localization_bloc.dart';
import 'package:gita/pages/home.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:gita/theme/theme_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry, kIsWeb;
import 'package:path_provider/path_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// [LicenseRegistry] is used to add the license of the application.
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['google_fonts'], license);
  });

  /// init hydrated bloc
  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: kIsWeb
        ? HydratedStorage.webStorageDirectory
        : await getTemporaryDirectory(),
  );
  runApp(
    const MyApp(),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          /// gita bloc
          BlocProvider<GitaBloc>(
            create: (context) => GitaBloc(
              repository: RepositoryImpl(service: Service()),
            )..add(Chapters()),
          ),

          /// theme bloc
          BlocProvider<ThemeBloc>(
            create: (context) => ThemeBloc(),
          ),

          /// localization
          BlocProvider<LocalizationBloc>(
            create: (context) => LocalizationBloc(),
          ),
        ],
        child: BlocBuilder<ThemeBloc, ThemeMode>(
          builder: (context, mode) {
            return BlocBuilder<LocalizationBloc, LocalizationState>(
              builder: (context, state) {
                return MaterialApp(
                  debugShowCheckedModeBanner: false,
                  locale: state.locale,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  onGenerateTitle: (context) =>
                      AppLocalizations.of(context)?.app ?? "Bhagavad Gita",
                  theme: ThemeData(
                    useMaterial3: true,
                    fontFamily: 'Mukta',
                    brightness: Brightness.light,
                  ),
                  darkTheme: ThemeData(
                    useMaterial3: true,
                    fontFamily: 'Mukta',
                    brightness: Brightness.dark,
                  ),
                  themeMode: mode,
                  home: const HomePage(),
                );
              },
            );
          },
        ),
      );
}
