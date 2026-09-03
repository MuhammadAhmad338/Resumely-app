import 'package:flutter/material.dart';
import 'screens/builder_screen.dart';
import 'screens/splash_screen.dart';
import 'state/cv_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = CvController();
  await controller.load();
  runApp(CvBuilderApp(controller: controller));
}

class CvBuilderApp extends StatelessWidget {
  const CvBuilderApp({super.key, required this.controller});

  final CvController controller;

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF635BFF);
    const ink = Color(0xFF17172B);
    final colors = ColorScheme.fromSeed(seedColor: seed, surface: Colors.white);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CV Builder',
      theme: ThemeData(
        colorScheme: colors,
        fontFamily: 'Manrope',
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
        textTheme: ThemeData.light().textTheme.apply(
          fontFamily: 'Manrope',
          bodyColor: ink,
          displayColor: ink,
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontFamily: 'Manrope',
            color: ink,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE1E3EC)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE1E3EC)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: seed, width: 1.6),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 1,
          shadowColor: Colors.black.withValues(alpha: .08),
          color: Colors.white,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          height: 70,
          backgroundColor: Colors.white,
          indicatorColor: seed.withValues(alpha: .14),
          labelTextStyle: const WidgetStatePropertyAll(
            TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
      home: SplashScreen(destination: BuilderScreen(controller: controller)),
    );
  }
}
