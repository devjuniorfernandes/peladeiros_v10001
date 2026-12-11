import 'package:firebase_core/firebase_core.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/config/app_router.dart';
import 'core/services/app_providers.dart';
import 'core/services/fcm_service.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'shared/widgets/app_update_overlay.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ProviderScope(child: PeladeirosApp()));
}

class PeladeirosApp extends ConsumerStatefulWidget {
  const PeladeirosApp({super.key});

  @override
  ConsumerState<PeladeirosApp> createState() => _PeladeirosAppState();
}

class _PeladeirosAppState extends ConsumerState<PeladeirosApp> {
  bool _fcmInitialized = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(authSessionProvider.notifier).bootstrap());
  }

  Future<void> _initFcmOnce() async {
    if (_fcmInitialized) return;
    _fcmInitialized = true;
    final fcm = FcmService(
      apiClient: ref.read(apiClientProvider),
      onDeepLinkRoute: (route) => ref.read(appRouterProvider).push(route),
    );
    await fcm.initialize();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    ref.listen<AuthSessionState>(authSessionProvider, (_, next) {
      if (next.status == AuthStatus.authenticated) {
        _initFcmOnce();
      }
    });

    return MaterialApp.router(
      title: 'Peladeiros',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(themeModeProvider),
      locale: const Locale('pt', 'AO'),
      supportedLocales: const [Locale('pt', 'AO'), Locale('pt', 'PT')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) {
        return AppUpdateOverlay(child: child ?? const SizedBox.shrink());
      },
    );
  }
}
