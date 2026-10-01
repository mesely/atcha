import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import 'tokens.dart';
import 'typography.dart';

/// Material 3 as plumbing only: every visible default is re-skinned from the
/// tokens so nothing renders with stock Material colors, ripples or shapes.
ThemeData buildAtchaTheme(Brightness brightness) {
  final c = AtchaColors.of(brightness);
  const t = AtchaType.standard;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.surfaceInverse,
    onPrimary: c.textOnInverse,
    primaryContainer: c.surfaceSecondary,
    onPrimaryContainer: c.textPrimary,
    secondary: c.textSecondary,
    onSecondary: c.backgroundPrimary,
    secondaryContainer: c.surfaceSecondary,
    onSecondaryContainer: c.textPrimary,
    tertiary: c.accentPrimary,
    onTertiary: c.textOnInverse,
    tertiaryContainer: c.accentSubtle,
    onTertiaryContainer: c.accentPrimary,
    error: c.error,
    onError: c.backgroundPrimary,
    surface: c.backgroundPrimary,
    onSurface: c.textPrimary,
    onSurfaceVariant: c.textSecondary,
    surfaceDim: c.backgroundSecondary,
    surfaceBright: c.surfacePrimary,
    surfaceContainerLowest: c.surfacePrimary,
    surfaceContainerLow: c.surfacePrimary,
    surfaceContainer: c.surfaceSecondary,
    surfaceContainerHigh: c.surfaceElevated,
    surfaceContainerHighest: c.surfaceElevated,
    inverseSurface: c.surfaceInverse,
    onInverseSurface: c.textOnInverse,
    inversePrimary: c.textOnInverse,
    outline: c.borderStrong,
    outlineVariant: c.borderSubtle,
    shadow: const Color(0xFF000000),
    scrim: c.scrim,
    surfaceTint: Colors.transparent,
  );

  TextStyle tint(TextStyle style, Color color) => style.copyWith(color: color);

  final textTheme = TextTheme(
    displayLarge: tint(t.numeral, c.textPrimary),
    displayMedium: tint(t.display, c.textPrimary),
    displaySmall: tint(t.headline, c.textPrimary),
    headlineLarge: tint(t.headline, c.textPrimary),
    headlineMedium: tint(t.quote, c.textPrimary),
    headlineSmall: tint(t.quote, c.textPrimary),
    titleLarge: tint(t.title, c.textPrimary),
    titleMedium: tint(t.bodyStrong, c.textPrimary),
    titleSmall: tint(t.label, c.textPrimary),
    bodyLarge: tint(t.body, c.textPrimary),
    bodyMedium: tint(t.body, c.textPrimary),
    bodySmall: tint(t.bodySmall, c.textSecondary),
    labelLarge: tint(t.label, c.textPrimary),
    labelMedium: tint(t.caption, c.textSecondary),
    labelSmall: tint(t.caption, c.textTertiary),
  );

  final fieldBorder = OutlineInputBorder(
    borderRadius: AtchaRadius.mdAll,
    borderSide: BorderSide(color: c.surfaceSecondary),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: AtchaType.sansFamily,
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    scaffoldBackgroundColor: c.backgroundPrimary,
    canvasColor: c.backgroundPrimary,
    cardColor: c.surfacePrimary,
    dividerColor: c.borderSubtle,
    disabledColor: c.textTertiary,
    hintColor: c.textTertiary,
    // No ink: presses are acknowledged by scale + tint in AtchaPressable.
    splashFactory: NoSplash.splashFactory,
    splashColor: Colors.transparent,
    highlightColor: c.pressOverlay,
    hoverColor: c.pressOverlay,
    focusColor: c.borderStrong.withValues(alpha: 0.12),
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    iconTheme: IconThemeData(color: c.textPrimary, size: 22),
    dividerTheme: DividerThemeData(
      color: c.borderSubtle,
      thickness: AtchaSpace.hairline,
      space: AtchaSpace.hairline,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.backgroundPrimary,
      foregroundColor: c.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: AtchaSpace.gutter,
      titleTextStyle: tint(t.title, c.textPrimary),
      iconTheme: IconThemeData(color: c.textPrimary, size: 22),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.textPrimary,
      selectionColor: c.textPrimary.withValues(alpha: 0.16),
      selectionHandleColor: c.textPrimary,
    ),
    cupertinoOverrideTheme: CupertinoThemeData(
      brightness: brightness,
      primaryColor: c.textPrimary,
      scaffoldBackgroundColor: c.backgroundPrimary,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surfaceSecondary,
      hintStyle: tint(t.body, c.textTertiary),
      labelStyle: tint(t.bodySmall, c.textSecondary),
      floatingLabelBehavior: FloatingLabelBehavior.never,
      helperStyle: tint(t.caption, c.textTertiary),
      errorStyle: tint(t.caption, c.error),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AtchaSpace.lg,
        vertical: AtchaSpace.lg,
      ),
      border: fieldBorder,
      enabledBorder: fieldBorder,
      disabledBorder: fieldBorder,
      focusedBorder: fieldBorder.copyWith(
        borderSide: BorderSide(color: c.borderStrong),
      ),
      errorBorder: fieldBorder.copyWith(borderSide: BorderSide(color: c.error)),
      focusedErrorBorder: fieldBorder.copyWith(
        borderSide: BorderSide(color: c.error, width: 1.5),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surfaceElevated,
      modalBackgroundColor: c.surfaceElevated,
      surfaceTintColor: Colors.transparent,
      modalBarrierColor: c.scrim,
      elevation: 0,
      modalElevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: AtchaRadius.lgTop),
      showDragHandle: false,
      clipBehavior: Clip.antiAlias,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surfaceElevated,
      surfaceTintColor: Colors.transparent,
      barrierColor: c.scrim,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: AtchaRadius.lgAll),
      titleTextStyle: tint(t.quote, c.textPrimary),
      contentTextStyle: tint(t.body, c.textSecondary),
    ),
    // Feature code shows feedback with Toast; this only keeps a stray
    // SnackBar on-brand.
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.surfaceInverse,
      contentTextStyle: tint(t.bodySmall, c.textOnInverse),
      actionTextColor: c.textOnInverse,
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: AtchaRadius.mdAll),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.textPrimary,
      linearTrackColor: c.borderSubtle,
      circularTrackColor: Colors.transparent,
      // A stray RefreshIndicator still lands on-brand; use AtchaRefresh.
      refreshBackgroundColor: c.surfaceElevated,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: c.surfaceInverse,
        borderRadius: AtchaRadius.smAll,
      ),
      textStyle: tint(t.caption, c.textOnInverse),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
      },
    ),
    extensions: [c],
  );
}

/// Shorthands used throughout the UI.
extension AtchaContext on BuildContext {
  AtchaColors get colors =>
      Theme.of(this).extension<AtchaColors>() ??
      AtchaColors.of(Theme.of(this).brightness);

  AtchaType get type => AtchaType.standard;

  AppLocalizations get l10n => AppLocalizations.of(this);

  AtchaMotion get motion => AtchaMotion.of(this);
}
