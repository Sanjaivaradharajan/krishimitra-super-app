import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'providers/theme_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/auth_provider.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/auth/email_verification_screen.dart';
import 'screens/home/main_shell.dart';

Future<void> main() async {
  // Ensure Flutter bindings are ready before any async setup runs.
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase using the platform-specific options generated
  // by the FlutterFire CLI. See lib/firebase_options.dart for setup
  // instructions if this project hasn't been configured yet.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // In development, a misconfigured firebase_options.dart is the
    // most common cause of failure here. We don't crash the app;
    // screens that depend on Firebase will surface their own errors
    // (e.g. "Please configure Firebase") once those are built out.
    debugPrint('Firebase initialization failed: $e');
  }

  final themeProvider = ThemeProvider();
  final localeProvider = LocaleProvider();
  final authProvider = AuthProvider();
  await Future.wait([
    themeProvider.loadTheme(),
    localeProvider.loadLocale(),
  ]);

  runApp(
    KrishiMitraApp(
      themeProvider: themeProvider,
      localeProvider: localeProvider,
      authProvider: authProvider,
    ),
  );
}

/// Root widget of the KrishiMitra app.
/// Wires up global providers (theme, locale, and — in later parts —
/// auth) and configures the MaterialApp shell.
class KrishiMitraApp extends StatelessWidget {
  final ThemeProvider themeProvider;
  final LocaleProvider localeProvider;
  final AuthProvider authProvider;

  const KrishiMitraApp({
    super.key,
    required this.themeProvider,
    required this.localeProvider,
    required this.authProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ChangeNotifierProvider<LocaleProvider>.value(value: localeProvider),
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
      ],
      child: Consumer2<ThemeProvider, LocaleProvider>(
        builder: (context, theme, locale, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: theme.themeMode,
            locale: locale.locale,
            supportedLocales: AppConstants.supportedLanguages
                .map((lang) => Locale(lang['code']!))
                .toList(),
            home: const AppEntryPoint(),
          );
        },
      ),
    );
  }
}

/// Decides what the very first screen the user sees is.
/// Shows the splash animation first, then hands off to [AuthGate],
/// which watches [AuthProvider.status] and routes to the right place:
/// Welcome (signed out), Email Verification (signed in but unverified),
/// or Home (signed in and verified) — this is what powers auto-login.
class AppEntryPoint extends StatefulWidget {
  const AppEntryPoint({super.key});

  @override
  State<AppEntryPoint> createState() => _AppEntryPointState();
}

class _AppEntryPointState extends State<AppEntryPoint> {
  bool _splashDone = false;

  @override
  Widget build(BuildContext context) {
    if (!_splashDone) {
      return SplashScreen(
        onFinished: () => setState(() => _splashDone = true),
      );
    }
    return const AuthGate();
  }
}

/// Watches [AuthProvider.status] and shows the matching screen.
/// This single widget is what makes auto-login work: on app restart,
/// Firebase's persisted session fires the auth-state listener inside
/// AuthProvider before this widget even builds its first real frame,
/// so a returning, verified user lands straight on [MainShell].
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.watch<AuthProvider>().status;

    switch (status) {
      case AuthStatus.unknown:
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      case AuthStatus.unauthenticated:
        return const WelcomeScreen();
      case AuthStatus.emailNotVerified:
        return const EmailVerificationScreen();
      case AuthStatus.authenticated:
        return const MainShell();
    }
  }
}
