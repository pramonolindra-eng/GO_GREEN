import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ============================================================
///  GO GREEN — DESIGN SYSTEM (satu-satunya sumber token UI)
/// ============================================================
///
///  Token:
///   • AppColors     warna            → AppColors.primary
///   • AppSpacing    jarak 4/8/12/16/24/32 → AppSpacing.lg
///   • AppRadius     radius 8/12/16/20     → AppRadius.md
///   • AppShadows    bayangan lembut       → AppShadows.card
///   • AppDurations  animasi 150/250 ms    → AppDurations.fast
///   • AppText       gaya teks Poppins     → AppText.h2
///   • AppFormat     format angka (1.250)  → AppFormat.number(1250)
///
///  Contoh pemakaian:
///   Container(
///     padding: const EdgeInsets.all(AppSpacing.lg),
///     decoration: BoxDecoration(color: AppColors.surface,
///       borderRadius: AppRadius.lgAll, boxShadow: AppShadows.card),
///     child: Text('Halo', style: AppText.h2));
///
///  Catatan kontras (rasio vs latar):
///   • Teks putih di atas primary / dangerDark ≥ 4.5:1.
///   • Teks pada badge memakai varian gelap (primaryDark, warningText,
///     dangerDark) di atas latar container pucat.
///   • `accent` (oranye) HANYA untuk ikon/aksen, bukan teks putih.
class AppColors {
  AppColors._();

  static const primary = Color(0xFF287A4B);
  static const primaryDark = Color(0xFF164B35);
  static const primaryLight = Color(0xFF9BCBA8);
  static const primaryContainer = Color(0xFFE2F0E5);

  static const accent = Color(0xFF829B36);
  static const accentContainer = Color(0xFFF0F3DD);
  static const warningText = Color(0xFF8F4F00);

  static const success = Color(0xFF43A047);
  static const danger = Color(0xFFE53935);
  static const dangerDark = Color(0xFFC62828);
  static const dangerContainer = Color(0xFFFFEBEE);

  static const background = Color(0xFFF5F5EC);
  static const surface = Color(0xFFFFFEF9);
  static const textPrimary = Color(0xFF18372A);
  static const textSecondary = Color(0xFF718078);
  static const border = Color(0xFFE3E8DE);
  static const disabled = Color(0xFFE3E8E3);

  // Alias lama — dipertahankan supaya layar yang belum di-redesign
  // tetap compile. Pakai nama baru di kode baru.
  static const cardBg = surface;
  static const textDark = textPrimary;
  static const textGrey = textSecondary;
}

class AppSpacing {
  AppSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 18;
  static const double xl = 26;
  static const double xxl = 36;
}

class AppRadius {
  AppRadius._();
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 18;
  static const double xl = 22;

  static const smAll = BorderRadius.all(Radius.circular(sm));
  static const mdAll = BorderRadius.all(Radius.circular(md));
  static const lgAll = BorderRadius.all(Radius.circular(lg));
  static const xlAll = BorderRadius.all(Radius.circular(xl));
}

class AppShadows {
  AppShadows._();

  /// Kartu biasa (opacity ≈ 6%).
  static const card = [
    BoxShadow(color: Color(0x10163829), blurRadius: 22, offset: Offset(0, 8)),
  ];

  /// Kartu poin / elemen hero (opacity ≈ 12%).
  static const points = [
    BoxShadow(color: Color(0x33205B3C), blurRadius: 30, offset: Offset(0, 14)),
  ];
}

class AppDurations {
  AppDurations._();
  static const fast = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 250);
}

class AppText {
  AppText._();

  static TextStyle get display => GoogleFonts.poppins(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.25,
    color: AppColors.textPrimary,
  );

  static TextStyle get h1 => GoogleFonts.poppins(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: AppColors.textPrimary,
  );

  static TextStyle get h2 => GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.35,
    color: AppColors.textPrimary,
  );

  static TextStyle get h3 => GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  static TextStyle get body => GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static TextStyle get label => GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  static TextStyle get caption => GoogleFonts.poppins(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.textSecondary,
  );

  /// Angka poin: tabular figures supaya lebar digit tidak "geser".
  static TextStyle number({
    double size = 18,
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.textPrimary,
  }) => GoogleFonts.poppins(
    fontSize: size,
    fontWeight: weight,
    height: 1.2,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

class AppFormat {
  AppFormat._();

  /// 1250 -> "1.250" (format Indonesia).
  static String number(int value) {
    final s = value.abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return value < 0 ? '-$buf' : buf.toString();
  }
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.accent,
      error: AppColors.dangerDark,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      outline: AppColors.border,
    );

    const minTap = Size(64, 48);
    final buttonShape = RoundedRectangleBorder(borderRadius: AppRadius.mdAll);
    const buttonPadding = EdgeInsets.symmetric(
      horizontal: AppSpacing.xl,
      vertical: AppSpacing.md,
    );

    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: TextTheme(
        displayLarge: AppText.display,
        headlineMedium: AppText.h1,
        titleLarge: AppText.h2,
        titleMedium: AppText.h3,
        titleSmall: AppText.label,
        bodyLarge: AppText.body.copyWith(fontSize: 16),
        bodyMedium: AppText.body,
        bodySmall: AppText.caption,
        labelLarge: AppText.label,
        labelMedium: AppText.caption,
        labelSmall: AppText.caption,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: AppText.h2.copyWith(color: Colors.white),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
        elevation: 8,
        selectedLabelStyle: AppText.caption.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: AppText.caption,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.disabled,
          disabledForegroundColor: AppColors.textSecondary,
          minimumSize: minTap,
          padding: buttonPadding,
          elevation: 0,
          shape: buttonShape,
          textStyle: AppText.label,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          disabledForegroundColor: AppColors.textSecondary,
          minimumSize: minTap,
          padding: buttonPadding,
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          shape: buttonShape,
          textStyle: AppText.label,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          shape: buttonShape,
          textStyle: AppText.label,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md + 2,
        ),
        hintStyle: AppText.body.copyWith(color: AppColors.textSecondary),
        errorStyle: AppText.caption.copyWith(color: AppColors.dangerDark),
        errorMaxLines: 2,
        border: inputBorder(AppColors.border),
        enabledBorder: inputBorder(AppColors.border),
        disabledBorder: inputBorder(AppColors.border),
        focusedBorder: inputBorder(AppColors.primary, 2),
        errorBorder: inputBorder(AppColors.dangerDark),
        focusedErrorBorder: inputBorder(AppColors.dangerDark, 2),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.primary,
        checkmarkColor: Colors.white,
        labelStyle: AppText.caption.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: AppText.caption.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
        side: const BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: AppText.body.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
        titleTextStyle: AppText.h2,
        contentTextStyle: AppText.body,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
    );
  }
}
