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
import 'package:gita/core/utils/hydrated_cipher.dart';
import 'package:gita/core/utils/storage_cleanup_stub.dart'
    if (dart.library.io) 'package:gita/core/utils/storage_cleanup_io.dart';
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
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb, PlatformDispatcher;
import 'package:path_provider/path_provider.dart';

/// [main] is the entry point of the application.
Future<void> main() async {
  /// [WidgetsFlutterBinding.ensureInitialized] is used to ensure that the Flutter binding is initialized.
  WidgetsFlutterBinding.ensureInitialized();

  /// [usePathUrlStrategy] is used to set the url path strategy of the application.
  if (kIsWeb) usePathUrlStrategy();
  if (kIsWeb) GoRouter.optionURLReflectsImperativeAPIs = true;

  await _initHydratedStorage();
  await _initOptionalFirebase();
  await _initEdgeAi();

  return runApp(const MyApp());
}

Future<void> _initHydratedStorage() async {
  if (kIsWeb) {
    // Web has no OS keychain for FlutterSecureStorage to anchor a per-device
    // secret to (its backing store is already origin-scoped localStorage,
    // equally readable via devtools regardless of the cipher password), so
    // it keeps the password it always used.
    final key = sha256.convert(utf8.encode(kLegacyCipherPassword)).bytes;
    HydratedBloc.storage = await HydratedStorage.build(
      storageDirectory: HydratedStorageDirectory.web,
      encryptionCipher: HydratedAesCipher(key),
    );
    return;
  }

  final isLinux = defaultTargetPlatform == TargetPlatform.linux;
  final dir = isLinux
      ? await getApplicationSupportDirectory()
      : await getApplicationDocumentsDirectory();
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
  final dirPath = dir.path;
  // Linux (incl. the Snap Store build) is excluded from the new per-device
  // secret: flutter_secure_storage needs libsecret there, and under the
  // Snap's strict confinement it also needs a password-manager-service
  // plug wired up — without it, writes fail silently and every launch
  // would mint a fresh password, wiping the user's saved box each session.
  final password = isLinux
      ? kLegacyCipherPassword
      : await resolveCipherPassword(dirPath);
  final cipher = HydratedAesCipher(sha256.convert(utf8.encode(password)).bytes);
  try {
    HydratedBloc.storage = await HydratedStorage.build(
      storageDirectory: HydratedStorageDirectory(dirPath),
      encryptionCipher: cipher,
    );
  } catch (_) {
    // Recover automatically if an existing Hive box is corrupted or uses an older cipher.
    await clearCorruptedHydratedBox(dirPath);
    HydratedBloc.storage = await HydratedStorage.build(
      storageDirectory: HydratedStorageDirectory(dirPath),
      encryptionCipher: cipher,
    );
  }
}

Future<void> _initOptionalFirebase() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    // Firebase is optional on platforms without configuration (e.g. Linux).
    return;
  }

  final crashlyticsSupported = !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);
  if (!crashlyticsSupported) return;

  FlutterError.onError = (errorDetails) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };
}

Future<void> _initEdgeAi() async {
  if (kIsWeb) return;
  try {
    await FlutterEdgeAi.initialize(
      inferenceEngines: const [
        LlamaEngineProvider(),
        LiteRtLmEngine(),
      ],
      embeddingBackends: const [
        LlamaEmbeddingBackend(),
      ],
    );
  } catch (_) {}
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
