import 'package:flutter/material.dart';

/// The 5 calm palette anchors extracted directly from Untiyal's visual design:
/// - Mist White: #E1EBEF
/// - Obsidian Deep Ink: #0B1418
/// - Glacier Sky Blue: #9DC3D7
/// - Deep Ocean Teal: #2A6379
/// - Azure Pacific Blue: #4DA5CB
class AppPalette {
  AppPalette._();

  static const Color mistWhite = Color(0xFFE1EBEF);
  static const Color deepInk = Color(0xFF0B1418);
  static const Color glacierSky = Color(0xFF9DC3D7);
  static const Color oceanTeal = Color(0xFF2A6379);
  static const Color azurePacific = Color(0xFF4DA5CB);
  static const Color destructive = Color(0xFFE05252);
}

/// ThemeExtension providing strongly typed, calm semantic tokens for Light and Dark modes.
class UntiyalThemeColors extends ThemeExtension<UntiyalThemeColors> {
  final bool isDark;
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceSubtle;
  final Color border;
  final Color borderSubtle;

  // Typography
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textFaint;

  // Accents & Actions
  final Color accent;
  final Color accentDim;
  final Color secondary;
  final Color secondaryDim;
  final Color highlight;
  final Color highlightDim;

  // Status & Badges
  final Color badgeBg;
  final Color badgeText;
  final Color urgentBg;
  final Color urgentBorder;
  final Color urgentText;
  final Color overdueBg;
  final Color overdueBorder;
  final Color overdueText;

  // Card Tints
  final Color cardIncome;
  final Color cardExpense;
  final Color cardDeposit;

  const UntiyalThemeColors({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceSubtle,
    required this.border,
    required this.borderSubtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textFaint,
    required this.accent,
    required this.accentDim,
    required this.secondary,
    required this.secondaryDim,
    required this.highlight,
    required this.highlightDim,
    required this.badgeBg,
    required this.badgeText,
    required this.urgentBg,
    required this.urgentBorder,
    required this.urgentText,
    required this.overdueBg,
    required this.overdueBorder,
    required this.overdueText,
    required this.cardIncome,
    required this.cardExpense,
    required this.cardDeposit,
  });

  static const dark = UntiyalThemeColors(
    isDark: true,
    background: AppPalette.deepInk, // #0B1418
    surface: Color(0xFF111D23),
    surfaceElevated: Color(0xFF172730),
    surfaceSubtle: Color(0xFF0E171C),
    border: Color(0xFF1E3643),
    borderSubtle: Color(0xFF14252E),
    textPrimary: AppPalette.mistWhite, // #E1EBEF
    textSecondary: AppPalette.glacierSky, // #9DC3D7
    textMuted: Color(0xFF688E9E),
    textFaint: Color(0xFF43616D),
    accent: AppPalette.azurePacific, // #4DA5CB
    accentDim: Color(0x294DA5CB),
    secondary: AppPalette.oceanTeal, // #2A6379
    secondaryDim: Color(0x472A6379),
    highlight: AppPalette.glacierSky, // #9DC3D7
    highlightDim: Color(0x249DC3D7),
    badgeBg: Color(0x662A6379),
    badgeText: AppPalette.glacierSky,
    urgentBg: Color(0x2E4DA5CB),
    urgentBorder: AppPalette.azurePacific,
    urgentText: AppPalette.mistWhite,
    overdueBg: Color(0x592A6379),
    overdueBorder: AppPalette.glacierSky,
    overdueText: AppPalette.mistWhite,
    cardIncome: Color(0x1F4DA5CB),
    cardExpense: Color(0x332A6379),
    cardDeposit: Color(0x1F9DC3D7),
  );

  static const light = UntiyalThemeColors(
    isDark: false,
    background: AppPalette.mistWhite, // #E1EBEF
    surface: Color(0xFFF1F7F9),
    surfaceElevated: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFE4EEF2),
    border: Color(0xFFCADCE4),
    borderSubtle: Color(0xFFD6E5EC),
    textPrimary: AppPalette.deepInk, // #0B1418
    textSecondary: AppPalette.oceanTeal, // #2A6379
    textMuted: Color(0xFF527A8B),
    textFaint: Color(0xFF85A5B4),
    accent: AppPalette.oceanTeal, // #2A6379
    accentDim: Color(0x242A6379),
    secondary: AppPalette.azurePacific, // #4DA5CB
    secondaryDim: Color(0x334DA5CB),
    highlight: AppPalette.oceanTeal,
    highlightDim: Color(0x1A2A6379),
    badgeBg: Color(0x739DC3D7),
    badgeText: AppPalette.deepInk,
    urgentBg: Color(0x292A6379),
    urgentBorder: AppPalette.oceanTeal,
    urgentText: AppPalette.deepInk,
    overdueBg: Color(0x404DA5CB),
    overdueBorder: AppPalette.oceanTeal,
    overdueText: AppPalette.deepInk,
    cardIncome: Color(0x1F4DA5CB),
    cardExpense: Color(0x1A2A6379),
    cardDeposit: Color(0x389DC3D7),
  );

  @override
  UntiyalThemeColors copyWith({
    bool? isDark,
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceSubtle,
    Color? border,
    Color? borderSubtle,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? textFaint,
    Color? accent,
    Color? accentDim,
    Color? secondary,
    Color? secondaryDim,
    Color? highlight,
    Color? highlightDim,
    Color? badgeBg,
    Color? badgeText,
    Color? urgentBg,
    Color? urgentBorder,
    Color? urgentText,
    Color? overdueBg,
    Color? overdueBorder,
    Color? overdueText,
    Color? cardIncome,
    Color? cardExpense,
    Color? cardDeposit,
  }) {
    return UntiyalThemeColors(
      isDark: isDark ?? this.isDark,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      border: border ?? this.border,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      textFaint: textFaint ?? this.textFaint,
      accent: accent ?? this.accent,
      accentDim: accentDim ?? this.accentDim,
      secondary: secondary ?? this.secondary,
      secondaryDim: secondaryDim ?? this.secondaryDim,
      highlight: highlight ?? this.highlight,
      highlightDim: highlightDim ?? this.highlightDim,
      badgeBg: badgeBg ?? this.badgeBg,
      badgeText: badgeText ?? this.badgeText,
      urgentBg: urgentBg ?? this.urgentBg,
      urgentBorder: urgentBorder ?? this.urgentBorder,
      urgentText: urgentText ?? this.urgentText,
      overdueBg: overdueBg ?? this.overdueBg,
      overdueBorder: overdueBorder ?? this.overdueBorder,
      overdueText: overdueText ?? this.overdueText,
      cardIncome: cardIncome ?? this.cardIncome,
      cardExpense: cardExpense ?? this.cardExpense,
      cardDeposit: cardDeposit ?? this.cardDeposit,
    );
  }

  @override
  UntiyalThemeColors lerp(ThemeExtension<UntiyalThemeColors>? other, double t) {
    if (other is! UntiyalThemeColors) return this;
    return UntiyalThemeColors(
      isDark: t < 0.5 ? isDark : other.isDark,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textFaint: Color.lerp(textFaint, other.textFaint, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentDim: Color.lerp(accentDim, other.accentDim, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondaryDim: Color.lerp(secondaryDim, other.secondaryDim, t)!,
      highlight: Color.lerp(highlight, other.highlight, t)!,
      highlightDim: Color.lerp(highlightDim, other.highlightDim, t)!,
      badgeBg: Color.lerp(badgeBg, other.badgeBg, t)!,
      badgeText: Color.lerp(badgeText, other.badgeText, t)!,
      urgentBg: Color.lerp(urgentBg, other.urgentBg, t)!,
      urgentBorder: Color.lerp(urgentBorder, other.urgentBorder, t)!,
      urgentText: Color.lerp(urgentText, other.urgentText, t)!,
      overdueBg: Color.lerp(overdueBg, other.overdueBg, t)!,
      overdueBorder: Color.lerp(overdueBorder, other.overdueBorder, t)!,
      overdueText: Color.lerp(overdueText, other.overdueText, t)!,
      cardIncome: Color.lerp(cardIncome, other.cardIncome, t)!,
      cardExpense: Color.lerp(cardExpense, other.cardExpense, t)!,
      cardDeposit: Color.lerp(cardDeposit, other.cardDeposit, t)!,
    );
  }
}

extension ThemeContextExtension on BuildContext {
  UntiyalThemeColors get colors =>
      Theme.of(this).extension<UntiyalThemeColors>() ?? UntiyalThemeColors.dark;
}
