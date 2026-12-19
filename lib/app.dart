import 'package:flutter/material.dart';

import 'ui/shell/app_shell.dart';

class NusaKampusApp extends StatelessWidget {
  const NusaKampusApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF0F195C);
    const background = Color(0xFFF9FBFF);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
      surface: const Color(0xFFF9FBFF),
    ).copyWith(
      primary: const Color(0xFF0F195C),
      onPrimary: Colors.white,
      secondary: const Color(0xFF353DAF),
      onSecondary: Colors.white,
      tertiary: const Color(0xFF7098D1),
      onTertiary: const Color(0xFF0F195C),
      surface: const Color(0xFFF9FBFF),
      onSurface: const Color(0xFF0F195C),
      surfaceContainerHighest: const Color(0xFFE8F2FE),
      outline: const Color(0xFF7098D1),
      outlineVariant: const Color(0xFFD0E4FE),
    );

    return MaterialApp(
      title: 'NusaKampus',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: background,
        fontFamily: 'Roboto',
        textTheme: ThemeData.light().textTheme.apply(
              bodyColor: const Color(0xFF0F195C),
              displayColor: const Color(0xFF0F195C),
            ),
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: Color(0xFF0F195C),
          elevation: 0,
          centerTitle: false,
        ),
        navigationBarTheme: const NavigationBarThemeData(
          height: 76,
          backgroundColor: Colors.white,
          indicatorColor: Color(0xFFD0E4FE),
          elevation: 8,
          shadowColor: Color(0x1A0F195C),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        ),
        segmentedButtonTheme: SegmentedButtonThemeData(
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith<Color?>(
              (states) => states.contains(WidgetState.selected)
                  ? const Color(0xFFD0E4FE)
                  : Colors.white,
            ),
            foregroundColor: WidgetStateProperty.resolveWith<Color?>(
              (states) => states.contains(WidgetState.selected)
                  ? primary
                  : const Color(0xFF353DAF),
            ),
            side: WidgetStateProperty.all(
              const BorderSide(color: Color(0xFFD0E4FE)),
            ),
            shape: WidgetStateProperty.all(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            padding: WidgetStateProperty.all(
              const EdgeInsets.symmetric(horizontal: 7, vertical: 13),
            ),
          ),
        ),
        checkboxTheme: CheckboxThemeData(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          side: const BorderSide(color: Color(0xFF7098D1), width: 1.5),
        ),
        cardColor: Colors.white,
        splashColor: primary.withValues(alpha: 0.08),
        highlightColor: primary.withValues(alpha: 0.04),
      ),
      home: const AppShell(),
    );
  }
}
