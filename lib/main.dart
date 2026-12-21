import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'services/app_update.dart';
import 'services/auth_service.dart';
import 'services/checkin_service.dart';
import 'services/task_service.dart';
import 'services/analytics_service.dart';
import 'services/analytics_observer.dart';
import 'screens/login_screen.dart';
import 'screens/site_engineer/se_shell.dart';
import 'screens/manager/manager_shell.dart';
import 'screens/role_dashboard.dart';
import 'models/user_profile.dart';
import 'theme/app_palette.dart';
import 'widgets/construction_backdrop.dart';
import 'widgets/journey_loader.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('✅ Firebase initialized');
  } catch (e) {
    debugPrint('❌ Firebase initialization failed: $e');
  }

  // Initialize Analytics (Firebase + Mixpanel)
  await AnalyticsService.instance.initialize(
    mixpanelToken: 'YOUR_MIXPANEL_TOKEN_HERE', // Replace with your actual token
  );

  // Saved theme (Dark / Regular / Light) must be known before the first frame.
  final themeController = await ThemeController.load();
  SystemChrome.setSystemUIOverlayStyle(AppTheme.overlayStyle);

  // Initialise auth (restores JWT + profile from SharedPreferences)
  final auth = AuthService();
  await auth.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeController),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(create: (_) => CheckInService()),
        ChangeNotifierProvider(create: (_) => TaskStore()),
      ],
      child: const CmsSiteManagerApp(),
    ),
  );
}

class CmsSiteManagerApp extends StatefulWidget {
  const CmsSiteManagerApp({super.key});

  @override
  State<CmsSiteManagerApp> createState() => _CmsSiteManagerAppState();
}

class _CmsSiteManagerAppState extends State<CmsSiteManagerApp> {
  late final ThemeController _theme = context.read<ThemeController>();
  late AppThemeMode _shown = _theme.mode;
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    _theme.addListener(_onThemeChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppUpdate.prompt(messenger: _messengerKey.currentState);
    });
  }

  @override
  void dispose() {
    _theme.removeListener(_onThemeChanged);
    super.dispose();
  }

  void _onThemeChanged() {
    if (_shown == _theme.mode) return;
    setState(() => _shown = _theme.mode);
    // Colours are read while widgets are built, so rebuild the whole app once
    // after the new palette is active (keeps the current screen and its state).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) rebuildAllChildren(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SolarOps',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messengerKey,
      theme: AppTheme.themeFor(_shown),
      home: const _Root(),
      navigatorObservers: [
        AnalyticsNavigationObserver(),
      ],
    );
  }
}

/// ── Role-based routing ────────────────────────────────────────────────────
///
///  Not logged in      → LoginScreen
///  Site Engineer      → SiteEngineerShell (time, check-in, task progress with AI, history)
///  Team Lead          → ManagerShell (team attendance + analyses)
///  Project Manager    → ManagerShell (+ projects)
///  Superadmin         → ManagerShell (+ full database explorer)
///  Anything else      → RoleDashboard
class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (_, auth, __) {
        if (auth.loading) return const _Splash();
        if (!auth.isLoggedIn) return const LoginScreen();

        switch (auth.profile!.appRole) {
          case AppRole.superAdmin:
          case AppRole.projectManager:
          case AppRole.teamLead:
            return const ManagerShell();
          case AppRole.siteEngineer:
            return const SiteEngineerShell();
          case AppRole.other:
            return const RoleDashboard();
        }
      },
    );
  }
}

// ── Splash ────────────────────────────────────────────────────────────────

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    // Shown while signing in and while the saved session is restored: the S-shaped
    // route draws itself through all milestones, so the waiting time looks purposeful.
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: ConstructionBackdrop(
        child: SafeArea(
        child: LayoutBuilder(builder: (context, c) {
          final h = (c.maxHeight - 340).clamp(200.0, 320.0).toDouble();
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Image.asset(
                    'assets/images/solarops_logo.png',
                    width: 220,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 8),
                  Text('Solar Site Monitoring & Operations',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceCard.withOpacity(0.88),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppTheme.border),
                      boxShadow: AppTheme.cardShadow,
                    ),
                    child: JourneyLoader(height: h),
                  ),
                  const SizedBox(height: 16),
                  Text('Preparing your workspace…',
                      style: TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3)),
                ]),
              ),
            ),
          );
        }),
        ),
      ),
    );
  }
}
