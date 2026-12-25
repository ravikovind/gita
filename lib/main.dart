import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart';
import 'package:flutter_edge_ai_llama/flutter_edge_ai_llama.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:gita/core/route/router.dart';
import 'package:gita/core/utils/contants.dart';
import 'package:gita/core/utils/theme.dart';
import 'package:gita/data/repositories/repository.dart';
import 'package:gita/data/services/service.dart';
import 'package:gita/firebase_options.dart';
import 'package:gita/gita/gita_bloc.dart';
import 'package:gita/localization/localization_bloc.dart';
import 'package:gita/rag/bloc/rag_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'l10n/app_localizations.dart';
import 'package:gita/theme/theme_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:flutter/foundation.dart' show kIsWeb, PlatformDispatcher;
import 'package:path_provider/path_provider.dart';

/// [main] is the entry point of the application.
Future<void> main() async {
  try {
    /// [WidgetsFlutterBinding.ensureInitialized] is used to ensure that the Flutter binding is initialized.
    WidgetsFlutterBinding.ensureInitialized();

    /// [usePathUrlStrategy] is used to set the url path strategy of the application.
    if (kIsWeb) usePathUrlStrategy();
    if (kIsWeb) GoRouter.optionURLReflectsImperativeAPIs = true;

    /// [key] is used to encrypt the data of the application.
    final key = sha256.convert(utf8.encode(kPassword)).bytes;

    /// [cipher] is used to encrypt the data of the application.
    final cipher = HydratedAesCipher(key);

    /// hydrated bloc
    HydratedBloc.storage = await HydratedStorage.build(
      storageDirectory: kIsWeb
          ? HydratedStorageDirectory.web
          : HydratedStorageDirectory(
              (await getApplicationDocumentsDirectory()).path,
            ),
      encryptionCipher: cipher,
    );

    /// [firebase] initialize
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    /// [flutter_edge_ai] initialize llama.cpp + LiteRT-LM engines
    await FlutterEdgeAi.initialize(
      inferenceEngines: const [
        LlamaEngineProvider(),
        LiteRtLmEngine(),
      ],
    );

    // non-async exceptions
    FlutterError.onError = (errorDetails) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
    };
    // async exceptions
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  } on Exception catch (_) {}
  return runApp(const MyApp());
}

final theme = MaterialTheme(
  GoogleFonts.muktaTextTheme(),
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          /// theme
          BlocProvider<ThemeBloc>(
            create: (context) => ThemeBloc(),
          ),

          /// localization
          BlocProvider<LocalizationBloc>(
            create: (context) => LocalizationBloc(),
          ),

          /// gita
          BlocProvider<GitaBloc>(
            create: (context) => GitaBloc(
              repository: RepositoryImpl(service: Service()),
            )..add(Chapters()),
          ),

          /// rag
          BlocProvider<RagBloc>(
            create: (context) => RagBloc(),
          ),
        ],
        child: BlocBuilder<ThemeBloc, (ThemeMode, TextSizeMode)>(
          builder: (context, state) {
            final mode = state.$1;
            final size = state.$2;
            return BlocBuilder<LocalizationBloc, LocalizationState>(
              builder: (context, localization) => MaterialApp.router(
                debugShowCheckedModeBanner: false,
                locale: localization.locale,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                onGenerateTitle: (context) =>
                    AppLocalizations.of(context)?.app ?? "Bhagavad Gita",
                theme: theme.light(size),
                darkTheme: theme.dark(size),
                themeMode: mode,
                routerConfig: AppRouter().router,
              ),
            );
          },
        ),
      );
}
