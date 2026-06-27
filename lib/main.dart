import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';  // ← ADD THIS
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/language_provider.dart';
import 'config/app_localizations.dart';
import 'config/app_colors.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';
import 'services/federated_learning_service.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp();
  
  // Initialize SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  
  // Get saved language preference
  final savedLanguage = prefs.getString('language_code') ?? 'en';
  
  runApp(
    MyApp(
      savedLanguage: savedLanguage,
    ),
  );
}

class MyApp extends StatelessWidget {
  final String savedLanguage;
  
  const MyApp({
    super.key,
    required this.savedLanguage,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Language Provider
        ChangeNotifierProvider(create: (_) => LanguageProvider()..setLanguage(savedLanguage)),
        // Auth Service
        ChangeNotifierProvider(create: (_) => AuthService()),
        // Database Service
        ChangeNotifierProvider(create: (_) => DatabaseService()),
        // Federated Learning Service
        ChangeNotifierProvider(create: (_) => FederatedLearningService()),
      ],
      child: Consumer<LanguageProvider>(
        builder: (context, languageProvider, _) {
          return MaterialApp(
            title: 'AgroFL',
            debugShowCheckedModeBanner: false,
            locale: languageProvider.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,    // ← ADD THIS
              GlobalWidgetsLocalizations.delegate,     // ← ADD THIS
              GlobalCupertinoLocalizations.delegate,   // ← ADD THIS
            ],
            supportedLocales: const [
              Locale('en', ''),
              Locale('ur', ''),
            ],
            theme: ThemeData(
              primaryColor: AppColors.primary,
              scaffoldBackgroundColor: AppColors.background,
              useMaterial3: true,
              
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.white,
                elevation: 0,
                centerTitle: false,
                iconTheme: IconThemeData(color: AppColors.primary),
                titleTextStyle: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary, width: 2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.error),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primary,
                primary: AppColors.primary,
                secondary: AppColors.secondary,
                error: AppColors.error,
              ),
            ),
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}