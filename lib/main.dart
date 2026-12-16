import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:roommate_finder/screens/auth/login_screen.dart';
import 'package:roommate_finder/screens/auth/splash_screen.dart';
import 'package:roommate_finder/screens/home/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Supabase Credentials
  // For release builds, pass keys via --dart-define:
  // flutter build apk --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
  const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://qrtqvreqwbbdbaunjvvz.supabase.co',
  );
  const supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFydHF2cmVxd2JiZGJhdW5qdnZ6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODIxMTQxNDAsImV4cCI6MjA5NzY5MDE0MH0.kB6c3-iA0KcRBBgc6mxWkVjjogveQGmuUo4z_p1qQEs',
  );

  bool isSupabaseConfigured = false;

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