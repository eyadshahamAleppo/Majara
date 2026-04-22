import 'package:ecommerce_app/screens/home_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'screens/onboarding.dart';
import 'screens/login.dart';
import 'providers/theme.dart';
import 'theme/index.dart'; // ← single import for all theme files

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final prefs = await SharedPreferences.getInstance();
  // TODO: remove the line below once you want onboarding shown once only
  await prefs.setBool('seen_onboarding', true);
  final seenOnboarding = prefs.getBool('seen_onboarding') ?? false;

  FlutterNativeSplash.remove();

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: MyApp(seenOnboarding: seenOnboarding),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool seenOnboarding;
  const MyApp({super.key, required this.seenOnboarding});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'Majara',
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.themeMode,
      // ↓ All theme tokens now come from AppTheme — no more inline ThemeData
      theme:     AppTheme.light,
      darkTheme: AppTheme.dark,
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasData) return const HomeScreen();
          return seenOnboarding
              ? const LoginScreen()
              : const OnboardingScreen();
        },
      ),
      routes: {
        '/onboarding': (_) => const OnboardingScreen(),
        '/login'     : (_) => const LoginScreen(),
        '/home'      : (_) => const HomeScreen(),
      },
    );
  }
}