import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:roommate_finder/screens/auth/login_screen.dart';
import 'package:roommate_finder/screens/auth/splash_screen.dart';
import 'package:roommate_finder/screens/home/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Supabase Credentials
  // Pass keys at build time via --dart-define (never hardcode in source):
  //   flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co --dart-define=SUPABASE_ANON_KEY=eyJ...
  //   flutter build apk --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
  // For local development, create a run configuration in your IDE with these --dart-define values.
  const supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: '');
  const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');

  bool isSupabaseConfigured = false;

  if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
    debugPrint('❌ Supabase credentials missing. Pass via --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...');
  } else {
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
      );
      isSupabaseConfigured = true;
      debugPrint('✅ Supabase initialized successfully.');
    } catch (e) {
      debugPrint('❌ Failed to initialize Supabase: $e');
    }
  }

  bool hasLoggedInBefore = false;
  try {
    final prefs = await SharedPreferences.getInstance();
    hasLoggedInBefore = prefs.getBool('has_logged_in') ?? false;
  } catch (e) {
    debugPrint('Failed to initialize SharedPreferences: $e');
  }

  bool hasActiveSession = false;
  if (isSupabaseConfigured) {
    try {
      hasActiveSession =
          Supabase.instance.client.auth.currentSession != null;
    } catch (e) {
      debugPrint('Failed to check active session: $e');
    }
  }

  runApp(
    MyApp(
      hasLoggedInBefore: hasLoggedInBefore,
      hasActiveSession: hasActiveSession,
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool hasLoggedInBefore;
  final bool hasActiveSession;

  const MyApp({
    super.key,
    required this.hasLoggedInBefore,
    required this.hasActiveSession,
  });

  @override
  Widget build(BuildContext context) {
    Widget startScreen;

    if (hasActiveSession) {
      startScreen = const HomeScreen();
    } else if (hasLoggedInBefore) {
      startScreen = const LoginScreen();
    } else {
      startScreen = const SplashScreen();
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Roommate Finder',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D0D0D),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFCBA35C),
          secondary: Color(0xFF7A1F35),
          surface: Color(0xFF1A1717),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A1717),
          foregroundColor: Color(0xFFCBA35C),
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF7A1F35),
            foregroundColor: Colors.white,
          ),
        ),
      ),
      home: startScreen,
    );
  }
}