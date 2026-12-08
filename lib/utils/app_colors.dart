import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppColors {
  AppColors._();

  static const Color ink = Color(0xFF2B2B2B); // charcoal text
  /// اللون الرئيسي للهوية (برغندي) — للأزرار والعناصر النشطة والأسعار.
  static const Color primary = Color(0xFF7A2338);
  static const Color primaryDark = Color(0xFF5A1828);
  /// خلفية فاتحة من اللون الرئيسي (مؤشرات التبويب، الأيقونات، الخيارات المحددة).
  static const Color primarySoft = Color(0xFFF6E8EB);
  static const Color paper = Color(0xFFFBFAF8); // off-white background
  static const Color surface = Colors.white;
  static const Color sand = Color(0xFFF4EFE8); // soft beige fill
  static const Color stone = Color(0xFFE8DFD2); // warm neutral accent
  static const Color line = Color(0xFFECE6DD);
  static const Color muted = Color(0xFF77726A);
  static const Color subtle = Color(0xFFA9A39A);
  static const Color star = Color(0xFFC9A66B);
  static const Color success = Color(0xFF6E8F76);
  static const Color danger = Color(0xFFB4534B);
  static const Color warning = Color(0xFFC9963F);
}

class AppRadius {
  AppRadius._();

  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 28;
}

class AppShadows {
  AppShadows._();

  static const List<BoxShadow> soft = [
    BoxShadow(color: Color(0x0D2B2B2B), blurRadius: 24, offset: Offset(0, 8)),
  ];
  static const List<BoxShadow> tiny = [
    BoxShadow(color: Color(0x0F2B2B2B), blurRadius: 8, offset: Offset(0, 2)),
  ];
}

class AppTheme {
  AppTheme._();

  static ThemeData build() {
    const scheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primarySoft,
      onPrimaryContainer: AppColors.primaryDark,
      secondary: AppColors.stone,
      onSecondary: AppColors.ink,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.muted,
      error: AppColors.danger,
      onError: Colors.white,
      outline: AppColors.line,
      outlineVariant: AppColors.line,
      surfaceTint: Colors.transparent,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: AppColors.paper,
      surfaceContainer: AppColors.sand,
      surfaceContainerHigh: AppColors.sand,
      surfaceContainerHighest: AppColors.sand,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Plex',
      scaffoldBackgroundColor: AppColors.paper,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
    );

    TextStyle t(
        double size,
        FontWeight w, {
          double h = 1.4,
          double ls = 0,
          Color c = AppColors.ink,
        }) => TextStyle(
      fontFamily: 'Plex',
      fontSize: size.sp,
      fontWeight: w,
      height: h,
      letterSpacing: ls,
      color: c,
    );

    final text = TextTheme(
      displayLarge: t(34, FontWeight.w600, h: 1.2, ls: -0.5),
      displayMedium: t(30, FontWeight.w600, h: 1.2, ls: -0.4),
      displaySmall: t(26, FontWeight.w600, h: 1.25, ls: -0.3),
      headlineLarge: t(26, FontWeight.w600, h: 1.25, ls: -0.3),
      headlineMedium: t(22, FontWeight.w600, h: 1.3, ls: -0.2),
      headlineSmall: t(20, FontWeight.w600, h: 1.3, ls: -0.1),
      titleLarge: t(18, FontWeight.w600),
      titleMedium: t(16, FontWeight.w500),
      titleSmall: t(14, FontWeight.w500),
      bodyLarge: t(16, FontWeight.w400, h: 1.6),
      bodyMedium: t(14, FontWeight.w400, h: 1.6),
      bodySmall: t(12, FontWeight.w400, h: 1.5, c: AppColors.muted),
      labelLarge: t(14, FontWeight.w600),
      labelMedium: t(12, FontWeight.w500),
      labelSmall: t(11, FontWeight.w500, ls: 0.2, c: AppColors.muted),
    );

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: c, width: w),
    );

    final stadium = const StadiumBorder();

    return base.copyWith(
      textTheme: base.textTheme.merge(text),
      iconTheme: const IconThemeData(color: AppColors.ink),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: t(17, FontWeight.w600),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: AppColors.line),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        hintStyle: t(14, FontWeight.w400, c: AppColors.subtle),
        labelStyle: t(14, FontWeight.w400, c: AppColors.muted),
        errorStyle: t(12, FontWeight.w400, c: AppColors.danger),
        prefixIconColor: AppColors.muted,
        suffixIconColor: AppColors.muted,
        border: border(AppColors.line),
        enabledBorder: border(AppColors.line),
        focusedBorder: border(AppColors.primary, 1.2),
        errorBorder: border(AppColors.danger),
        focusedErrorBorder: border(AppColors.danger, 1.2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.sand,
          disabledForegroundColor: AppColors.subtle,
          elevation: 0,
          minimumSize: const Size.fromHeight(54),
          shape: stadium,
          textStyle: t(15, FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: AppColors.stone),
          shape: stadium,
          textStyle: t(15, FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: t(14, FontWeight.w600),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: AppColors.sand,
        selectedColor: AppColors.primary,
        disabledColor: AppColors.sand,
        side: BorderSide.none,
        shape: stadium,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        labelStyle: t(13, FontWeight.w500),
        secondaryLabelStyle: t(13, FontWeight.w500, c: Colors.white),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.primarySoft,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStatePropertyAll(t(11, FontWeight.w500)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.stone,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected)
              ? AppColors.primary
              : Colors.transparent,
        ),
        side: const BorderSide(color: AppColors.subtle, width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.subtle,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.sand,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.primary,
        selectionColor: Color(0x337A2338),
        selectionHandleColor: AppColors.primary,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        elevation: 0,
        contentTextStyle: t(14, FontWeight.w400, c: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.line,
        thickness: 1,
        space: 1,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}