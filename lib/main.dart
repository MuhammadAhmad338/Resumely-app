import 'package:flutter/material.dart';
import 'screens/builder_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'state/cv_controller.dart';
import 'services/onboarding_service.dart';
import 'services/premium_service.dart';
import 'services/telemetry.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Telemetry.init();
  await PremiumService.initialize();
  final controller = CvController();
  await controller.load();
  runApp(CvBuilderApp(controller: controller));
}

class CvBuilderApp extends StatelessWidget {
  const CvBuilderApp({super.key, required this.controller});

  final CvController controller;

  static const font = 'GoogleSansFlex';

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF5B4BE7);
    const ink = Color(0xFF16152A);
    const muted = Color(0xFF6B6980);
    const canvas = Color(0xFFF6F6FB);
    const line = Color(0xFFE6E5EF);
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
          onSurface: ink,
          onSurfaceVariant: muted,
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: const Color(0xFFFAFAFE),
          surfaceContainer: const Color(0xFFF1F0F8),
          surfaceContainerHigh: const Color(0xFFECEBF4),
          outline: const Color(0xFFDAD9E5),
          outlineVariant: line,
        );

    TextStyle t(
      double size,
      FontWeight weight, {
      double? height,
      double ls = 0,
    }) => TextStyle(
      fontFamily: font,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: ls,
    );

    final textTheme = TextTheme(
      displaySmall: t(34, FontWeight.w700, height: 1.12, ls: -1),
      headlineMedium: t(28, FontWeight.w700, height: 1.15, ls: -.7),
      headlineSmall: t(23, FontWeight.w700, height: 1.2, ls: -.45),
      titleLarge: t(20, FontWeight.w700, height: 1.25, ls: -.3),
      titleMedium: t(16, FontWeight.w600, height: 1.3, ls: -.1),
      titleSmall: t(14, FontWeight.w600, height: 1.3),
      bodyLarge: t(16, FontWeight.w400, height: 1.5),
      bodyMedium: t(14, FontWeight.w400, height: 1.5),
      bodySmall: t(12, FontWeight.w400, height: 1.45),
      labelLarge: t(14, FontWeight.w600, ls: .1),
      labelMedium: t(12, FontWeight.w600, ls: .2),
      labelSmall: t(11, FontWeight.w600, ls: .4),
    ).apply(bodyColor: ink, displayColor: ink, fontFamily: font);

    final rounded14 = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorObservers: Telemetry.navigatorObservers,
      title: 'CV Builder Tool',
      theme: ThemeData(
        colorScheme: colors,
        fontFamily: font,
        useMaterial3: true,
        scaffoldBackgroundColor: canvas,
        textTheme: textTheme,
        splashFactory: InkSparkle.splashFactory,
        appBarTheme: AppBarTheme(
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          foregroundColor: ink,
          centerTitle: false,
          titleTextStyle: t(19, FontWeight.w700, ls: -.3).copyWith(color: ink),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: seed, width: 1.6),
          ),
          filled: true,
          fillColor: Colors.white,
          prefixIconColor: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? seed
                : const Color(0xFF9A98AC),
          ),
          labelStyle: t(14, FontWeight.w500).copyWith(color: muted),
          floatingLabelStyle: t(14, FontWeight.w600).copyWith(color: seed),
          hintStyle: t(
            14,
            FontWeight.w400,
          ).copyWith(color: const Color(0xFFA3A1B3)),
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
            side: const BorderSide(color: line),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(48, 50),
            shape: rounded14,
            textStyle: t(15, FontWeight.w600, ls: .1),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(48, 48),
            foregroundColor: ink,
            side: const BorderSide(color: line),
            shape: rounded14,
            textStyle: t(14, FontWeight.w600),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            shape: rounded14,
            textStyle: t(14, FontWeight.w600),
          ),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          height: 70,
          elevation: 0,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          indicatorColor: colors.primaryContainer,
          indicatorShape: const StadiumBorder(),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              size: 22,
              color: states.contains(WidgetState.selected) ? seed : muted,
            ),
          ),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) =>
                t(
                  12,
                  states.contains(WidgetState.selected)
                      ? FontWeight.w700
                      : FontWeight.w500,
                ).copyWith(
                  color: states.contains(WidgetState.selected) ? ink : muted,
                ),
          ),
        ),
        navigationRailTheme: NavigationRailThemeData(
          selectedLabelTextStyle: t(12, FontWeight.w700).copyWith(color: ink),
          unselectedLabelTextStyle: t(
            12,
            FontWeight.w500,
          ).copyWith(color: muted),
          selectedIconTheme: const IconThemeData(color: seed),
          unselectedIconTheme: const IconThemeData(color: muted),
        ),
        chipTheme: ChipThemeData(
          labelStyle: t(12, FontWeight.w600),
          shape: const StadiumBorder(),
          side: const BorderSide(color: line),
        ),
        popupMenuTheme: PopupMenuThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 8,
          shadowColor: const Color(0x2A16152A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: line),
          ),
          textStyle: t(14, FontWeight.w500).copyWith(color: ink),
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: ink,
          elevation: 0,
          contentTextStyle: t(
            14,
            FontWeight.w500,
          ).copyWith(color: Colors.white),
          shape: rounded14,
        ),
        tooltipTheme: TooltipThemeData(
          decoration: BoxDecoration(
            color: ink,
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: t(12, FontWeight.w500).copyWith(color: Colors.white),
        ),
        listTileTheme: ListTileThemeData(
          titleTextStyle: t(14, FontWeight.w600).copyWith(color: ink),
          subtitleTextStyle: t(12, FontWeight.w400).copyWith(color: muted),
          iconColor: muted,
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: seed,
          linearTrackColor: Color(0x1A5B4BE7),
        ),
        dividerTheme: const DividerThemeData(color: line, space: 1),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: canvas,
          surfaceTintColor: Colors.transparent,
          showDragHandle: true,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          titleTextStyle: t(20, FontWeight.w700, ls: -.3).copyWith(color: ink),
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
