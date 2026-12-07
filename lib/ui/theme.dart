import 'package:flutter/material.dart';
import '../domain/app_controller.dart';
import '../domain/models.dart';

abstract final class Palette {
  static const ink = Color(0xFF183E3A);
  static const green = Color(0xFF17685B);
  static const mint = Color(0xFFDCEFE4);
  static const paper = Color(0xFFFAFBF7);
  static const line = Color(0xFFDCE3DB);
  static const muted = Color(0xFF576A63);
  static const amber = Color(0xFF855B21);
}

ThemeData appTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: Palette.green,
    primary: Palette.green,
    surface: Palette.paper,
    onSurface: Palette.ink,
    outline: Palette.line,
    secondary: Palette.ink,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Palette.paper,
    fontFamily: 'Manrope',
    fontFamilyFallback: const ['NotoSansKR'],
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 32,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.1,
      ),
      headlineMedium: TextStyle(
        fontSize: 27,
        height: 1.3,
        fontWeight: FontWeight.w700,
        letterSpacing: -.7,
      ),
      titleLarge: TextStyle(
        fontSize: 21,
        height: 1.4,
        fontWeight: FontWeight.w700,
        letterSpacing: -.3,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        height: 1.5,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: TextStyle(fontSize: 16, height: 1.6),
      bodyMedium: TextStyle(fontSize: 14, height: 1.6),
      bodySmall: TextStyle(fontSize: 12, height: 1.5),
      labelLarge: TextStyle(
        fontSize: 14,
        height: 1.5,
        fontWeight: FontWeight.w700,
      ),
    ).apply(bodyColor: Palette.ink, displayColor: Palette.ink),
    appBarTheme: const AppBarTheme(
      backgroundColor: Palette.paper,
      foregroundColor: Palette.ink,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      scrolledUnderElevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: Palette.green,
        side: const BorderSide(color: Palette.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      alignLabelWithHint: true,
      contentPadding: const EdgeInsets.all(16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Palette.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Palette.line),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: Palette.line,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Palette.ink,
      contentTextStyle: TextStyle(color: Colors.white),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Palette.paper,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Palette.mint,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    ),
  );
}

extension Words on AppController {
  String t(String en, String ko) => locale == 'ko' ? ko : en;
  String stageLabel(String value) => switch (value) {
    'before' => t('Before arrival', '입국 전'),
    'arrival' => t('Settling in', '정착하기'),
    _ => t('Semester life', '학기 생활'),
  };
  String typeLabel(String value) => switch (value) {
    'degree' => t('Degree student', '학위 과정'),
    'exchange' => t('Exchange student', '교환 과정'),
    'language' => t('Language student', '어학 과정'),
    _ => t('Not sure yet', '아직 미정'),
  };
  String statusLabel(TaskStatus value) => switch (value) {
    TaskStatus.todo => t('To do', '준비 전'),
    TaskStatus.doing => t('In progress', '진행 중'),
    TaskStatus.done => t('Marked done by you', '내가 완료로 표시'),
    TaskStatus.skipped => t('Not needed', '필요하지 않음'),
  };
  String dateLabel(DateTime date) {
    if (locale == 'ko') {
      return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
    }
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

IconData categoryIcon(String category) => switch (category) {
  'immigration' => Icons.badge_outlined,
  'housing' => Icons.home_outlined,
  'health' => Icons.health_and_safety_outlined,
  'daily-life' => Icons.account_balance_outlined,
  'academic' => Icons.calendar_month_outlined,
  'funding' => Icons.school_outlined,
  _ => Icons.description_outlined,
};
