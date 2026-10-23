import 'package:flutter/material.dart';
import 'screens/builder_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'state/cv_controller.dart';
import 'services/onboarding_service.dart';
import 'services/premium_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PremiumService.initialize();
  final controller = CvController();
  await controller.load();
  runApp(CvBuilderApp(controller: controller));
}

class CvBuilderApp extends StatelessWidget {
  const CvBuilderApp({super.key, required this.controller});

  final CvController controller;

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF5B4BE7);
    const ink = Color(0xFF19182B);
    const canvas = Color(0xFFF7F7FC);
    final colors =
        ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.light,
          surface: Colors.white,
        ).copyWith(
          primary: seed,
          secondary: const Color(0xFF7967F2),
          primaryContainer: const Color(0xFFECE9FF),
          onPrimaryContainer: const Color(0xFF312783),
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: const Color(0xFFFAFAFE),
          surfaceContainer: const Color(0xFFF1F0F8),
          outline: const Color(0xFFDAD9E5),
          outlineVariant: const Color(0xFFE9E8F0),
        );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Resumely',
      theme: ThemeData(
        colorScheme: colors,
        fontFamily: 'PlusJakartaSans',
        useMaterial3: true,
        scaffoldBackgroundColor: canvas,
        textTheme: ThemeData.light().textTheme
            .apply(bodyColor: ink, displayColor: ink)
            .copyWith(
              headlineSmall: const TextStyle(
                fontSize: 23,
                height: 1.2,
                fontWeight: FontWeight.w800,
                letterSpacing: -.5,
              ),
              titleMedium: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
              bodyMedium: const TextStyle(fontSize: 14, height: 1.5),
            ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontFamily: 'PlusJakartaSans',
            color: ink,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Color(0xFFE4E2EC)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Color(0xFFE4E2EC)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: seed, width: 1.8),
          ),
          filled: true,
          fillColor: Colors.white,
          labelStyle: const TextStyle(color: Color(0xFF686679)),
          hintStyle: const TextStyle(color: Color(0xFF9A98A8)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFE9E8F0)),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(48, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(48, 48),
            foregroundColor: ink,
            side: const BorderSide(color: Color(0xFFE1DFEA)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        dividerTheme: const DividerThemeData(color: Color(0xFFE9E8F0)),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: canvas,
          surfaceTintColor: Colors.transparent,
          showDragHandle: true,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
        ),
      ),
      home: OnboardingWrapper(controller: controller),
    );
  }
}

class OnboardingWrapper extends StatefulWidget {
  const OnboardingWrapper({super.key, required this.controller});

  final CvController controller;

  @override
  State<OnboardingWrapper> createState() => _OnboardingWrapperState();
}

class _OnboardingWrapperState extends State<OnboardingWrapper> {
  bool _isLoading = true;
  bool _hasSeenOnboarding = false;

  @override
  void initState() {
    super.initState();
    _checkOnboardingStatus();
  }

  Future<void> _checkOnboardingStatus() async {
    final hasSeen = await OnboardingService.hasSeenOnboarding();
    if (mounted) {
      setState(() {
        _hasSeenOnboarding = hasSeen;
        _isLoading = false;
      });
    }
  }

  void _navigateToBuilder() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => BuilderScreen(controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF8F7FF),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_hasSeenOnboarding) {
      return SplashScreen(
        destination: BuilderScreen(controller: widget.controller),
      );
    }

    return OnboardingScreen(onComplete: _navigateToBuilder);
  }
}
