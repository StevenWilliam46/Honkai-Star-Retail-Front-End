import 'package:flutter/material.dart';

/// "Astral Express" visual theme:
/// blue-black space background, gold accents, cut-corner glass panels,
/// and 3/4/5-star rarity colors.
class AppTheme {
  AppTheme._();

  // ---------- Base palette ----------
  static const Color bgDeep = Color(0xFF060912);
  static const Color bgNavy = Color(0xFF0D1324);
  static const Color bgIndigo = Color(0xFF161C3A);
  static const Color panel = Color(0xE6121A2E);
  static const Color panelSolid = Color(0xFF131B2F);
  static const Color panelHi = Color(0xFF1C2643);

  static const Color gold = Color(0xFFD9B871);
  static const Color goldLight = Color(0xFFF3DFAE);
  static const Color goldDark = Color(0xFF9C7A42);
  static const Color cream = Color(0xFFECE4D2);
  static const Color ink = Color(0xFF151824);

  static const Color info = Color(0xFF7FB7F0);
  static const Color warning = Color(0xFFF0B45A);

  // ---------- Rarity ----------
  static const Color rarity5 = Color(0xFFE6A84A);
  static const Color rarity5Deep = Color(0xFF8E5A22);
  static const Color rarity4 = Color(0xFFAE85F2);
  static const Color rarity4Deep = Color(0xFF4F318E);
  static const Color rarity3 = Color(0xFF6AA6E6);
  static const Color rarity3Deep = Color(0xFF274C83);

  // ---------- Legacy names (used across many files) ----------
  static const Color primary = gold;
  static const Color secondary = info;
  static const Color accent = gold;
  static const Color accentGlow = goldLight;
  static const Color success = Color(0xFF72D6B6);
  static const Color successColor = success;
  static const Color error = Color(0xFFEB6F6F);
  static const Color errorColor = error;
  static const Color background = bgDeep;
  static const Color cardBg = panelSolid;
  static const Color textPrimary = Color(0xFFF2EEE6);
  static const Color textSecondary = Color(0xFFA9B1C6);
  static const Color textMuted = Color(0xFF6A7390);
  static const Color cardBorder = Color(0x40D9B871);
  static const Color lineSoft = Color(0x1FFFFFFF);

  // ---------- Gradients ----------
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldLight, gold, goldDark],
  );

  static const LinearGradient creamGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF7F1E3), Color(0xFFDCCFB3)],
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7FB7F0), Color(0xFF3B6CB4)],
  );

  static const LinearGradient bgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgIndigo, bgNavy, bgDeep],
    stops: [0, 0.45, 1],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xF21C2643), Color(0xF20F1528)],
  );

  static LinearGradient rarityGradient(int stars) {
    final c = rarityColors(stars);
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [c.$2.withValues(alpha: 0.35), c.$2, c.$1],
      stops: const [0, 0.55, 1],
    );
  }

  /// (light color, dark color)
  static (Color, Color) rarityColors(int stars) {
    switch (stars) {
      case 5:
        return (rarity5, rarity5Deep);
      case 4:
        return (rarity4, rarity4Deep);
      default:
        return (rarity3, rarity3Deep);
    }
  }

  // ---------- Shapes ----------
  /// Panel with cut top-left and bottom-right corners.
  static BeveledRectangleBorder chamfer({
    double cut = 12,
    BorderSide side = const BorderSide(color: cardBorder),
  }) {
    return BeveledRectangleBorder(
      side: side,
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(cut),
        bottomRight: Radius.circular(cut),
      ),
    );
  }

  // ---------- Shadows ----------
  static const BoxShadow shadowSm = BoxShadow(
    color: Color(0x33000000),
    blurRadius: 6,
    offset: Offset(0, 2),
  );
  static const BoxShadow shadowMd = BoxShadow(
    color: Color(0x4D000000),
    blurRadius: 14,
    offset: Offset(0, 6),
  );
  static const BoxShadow shadowLg = BoxShadow(
    color: Color(0x66000000),
    blurRadius: 24,
    offset: Offset(0, 10),
  );
  static BoxShadow glow(Color c, {double alpha = 0.35, double blur = 18}) =>
      BoxShadow(
        color: c.withValues(alpha: alpha),
        blurRadius: blur,
      );

  // ---------- Typography ----------
  static const TextStyle display = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w300,
    color: textPrimary,
    letterSpacing: 6,
    height: 1.1,
  );

  static const TextStyle headingLarge = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    letterSpacing: 2,
  );

  static const TextStyle headingMedium = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    letterSpacing: 1.5,
  );

  static const TextStyle headingSmall = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    letterSpacing: 0.5,
  );

  static const TextStyle eyebrow = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: gold,
    letterSpacing: 3,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w400,
    color: textSecondary,
    height: 1.45,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: textSecondary,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 10.5,
    fontWeight: FontWeight.w500,
    color: textMuted,
    letterSpacing: 0.5,
  );

  static const TextStyle buttonText = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.5,
    color: ink,
  );

  // ---------- ThemeData ----------
  static ThemeData get theme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDeep,
      colorScheme: const ColorScheme.dark(
        primary: gold,
        onPrimary: ink,
        secondary: info,
        surface: panelSolid,
        onSurface: textPrimary,
        error: error,
      ),
    );

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: BorderSide(color: c, width: w),
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 2,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0x99080C18),
        hintStyle: const TextStyle(color: textMuted),
        labelStyle: const TextStyle(color: textSecondary),
        floatingLabelStyle: const TextStyle(color: gold),
        prefixIconColor: gold,
        suffixIconColor: textSecondary,
        errorStyle: const TextStyle(color: error),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: border(lineSoft),
        enabledBorder: border(lineSoft),
        focusedBorder: border(gold, 1.4),
        errorBorder: border(error),
        focusedErrorBorder: border(error, 1.4),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: panelHi,
        contentTextStyle: const TextStyle(color: textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: chamfer(cut: 8),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: panelSolid,
        shape: chamfer(cut: 16),
        titleTextStyle: const TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
        contentTextStyle: bodyMedium,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: panelSolid,
        modalBackgroundColor: panelSolid,
      ),
      dividerTheme: const DividerThemeData(color: lineSoft, thickness: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: gold),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: gold),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          side: const BorderSide(color: cardBorder),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: panelHi,
        shape: chamfer(cut: 8),
      ),
    );
  }
}

/// Formats a number as Rupiah: 299000 -> "Rp 299,000"
String formatRupiah(num value) {
  final s = value.round().toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]},',
  );
  return 'Rp $s';
}
