import 'package:animations/animations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/generated/app_localizations.dart';
import 'components/backdrop.dart';
import 'motion.dart';
import 'responsive.dart';
import 'tokens.dart';
import 'typography.dart';

/// The one ATCHA theme. [brightness] is accepted for the `theme` /
/// `darkTheme` slots, but both return the same wine world: ATCHA no longer
/// turns white in light mode.
///
/// Material is plumbing only: every visible default (selection colors,
/// scrollbars, dialogs, sheets, tooltips, progress indicators, page
/// transitions) is re-skinned from the tokens, and there is no ink.
ThemeData buildAtchaTheme([Brightness brightness = Brightness.dark]) {
  const c = AtchaColors.wine;
  const t = AtchaType.standard;

  const scheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AtchaPalette.ivory50,
    onPrimary: AtchaPalette.wine900,
    primaryContainer: AtchaPalette.wine700,
    onPrimaryContainer: AtchaPalette.ivory50,
    secondary: AtchaPalette.rose300,
    onSecondary: AtchaPalette.wine900,
    secondaryContainer: AtchaPalette.wine600,
    onSecondaryContainer: AtchaPalette.ivory50,
    tertiary: AtchaPalette.champagne,
    onTertiary: AtchaPalette.wine900,
    tertiaryContainer: AtchaPalette.wine700,
    onTertiaryContainer: AtchaPalette.champagne,
    error: AtchaPalette.terracotta,
    onError: AtchaPalette.wine900,
    surface: AtchaPalette.wine900,
    onSurface: AtchaPalette.ivory50,
    onSurfaceVariant: AtchaPalette.textSecondaryOnWine,
    surfaceDim: AtchaPalette.wine950,
    surfaceBright: AtchaPalette.wine700,
    surfaceContainerLowest: AtchaPalette.wine950,
    surfaceContainerLow: AtchaPalette.wine850,
    surfaceContainer: AtchaPalette.wine800,
    surfaceContainerHigh: AtchaPalette.wine700,
    surfaceContainerHighest: AtchaPalette.wine600,
    inverseSurface: AtchaPalette.ivory100,
    onInverseSurface: AtchaPalette.onPaper,
    inversePrimary: AtchaPalette.wine500,
    outline: Color(0x52FBF5EE),
    outlineVariant: Color(0x1FFBF5EE),
    shadow: Color(0xFF100306),
    scrim: Color(0x99170609),
    surfaceTint: Colors.transparent,
  );

  TextStyle tint(TextStyle style, Color color) => style.copyWith(color: color);

  final textTheme = TextTheme(
    displayLarge: tint(t.numeral, c.textPrimary),
    displayMedium: tint(t.display, c.textPrimary),
    displaySmall: tint(t.title1, c.textPrimary),
    headlineLarge: tint(t.title1, c.textPrimary),
    headlineMedium: tint(t.title2, c.textPrimary),
    headlineSmall: tint(t.title3, c.textPrimary),
    titleLarge: tint(t.title3, c.textPrimary),
    titleMedium: tint(t.headline, c.textPrimary),
    titleSmall: tint(t.buttonSmall, c.textPrimary),
    bodyLarge: tint(t.body, c.textPrimary),
    bodyMedium: tint(t.body, c.textPrimary),
    bodySmall: tint(t.subhead, c.textSecondary),
    labelLarge: tint(t.button, c.textPrimary),
    labelMedium: tint(t.caption, c.textSecondary),
    labelSmall: tint(t.caption, c.textTertiary),
  );

  final fieldBorder = OutlineInputBorder(
    borderRadius: AtchaRadius.mdAll,
    borderSide: BorderSide(color: c.borderSubtle),
  );

  // No ripple anywhere: a raw Material button still presses quietly.
  final quietButton = ButtonStyle(
    splashFactory: NoSplash.splashFactory,
    overlayColor: WidgetStatePropertyAll(c.pressOverlay),
    textStyle: WidgetStatePropertyAll(t.button),
    shape: const WidgetStatePropertyAll(StadiumBorder()),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    fontFamily: AtchaType.sansFamily,
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    // Transparent: every route paints an AtchaBackdrop beneath its page
    // (see AtchaPageTransitionsBuilder), so scaffolds sit on the wine world.
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: c.backgroundPrimary,
    cardColor: c.surfacePrimary,
    dividerColor: c.borderSubtle,
    disabledColor: c.textTertiary,
    hintColor: c.textTertiary,
    splashFactory: NoSplash.splashFactory,
    splashColor: Colors.transparent,
    highlightColor: Colors.transparent,
    hoverColor: c.pressOverlay,
    focusColor: c.borderStrong.withValues(alpha: 0.14),
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    iconTheme: IconThemeData(color: c.textPrimary, size: 22),
    primaryIconTheme: IconThemeData(color: c.textPrimary, size: 22),
    dividerTheme: DividerThemeData(
      color: c.borderSubtle,
      thickness: AtchaSpace.hairline,
      space: AtchaSpace.hairline,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: c.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: AtchaSpace.gutter,
      titleTextStyle: tint(t.headline, c.textPrimary),
      iconTheme: IconThemeData(color: c.textPrimary, size: 22),
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.rose,
      selectionColor: c.rose.withValues(alpha: 0.32),
      selectionHandleColor: c.rose,
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(c.textPrimary.withValues(alpha: 0.22)),
      trackColor: const WidgetStatePropertyAll(Colors.transparent),
      trackBorderColor: const WidgetStatePropertyAll(Colors.transparent),
      thickness: const WidgetStatePropertyAll(4),
      radius: const Radius.circular(AtchaRadius.pill),
      crossAxisMargin: 3,
      mainAxisMargin: 6,
    ),
    cupertinoOverrideTheme: CupertinoThemeData(
      brightness: Brightness.dark,
      primaryColor: c.rose,
      primaryContrastingColor: c.wine900,
      scaffoldBackgroundColor: c.backgroundPrimary,
      barBackgroundColor: c.glass,
      textTheme: CupertinoTextThemeData(
        primaryColor: c.rose,
        textStyle: tint(t.body, c.textPrimary),
        actionTextStyle: tint(t.body, c.rose),
        navTitleTextStyle: tint(t.headline, c.textPrimary),
        navLargeTitleTextStyle: tint(t.title1, c.textPrimary),
        pickerTextStyle: tint(t.title3, c.textPrimary),
        dateTimePickerTextStyle: tint(
          t.title3.copyWith(fontWeight: FontWeight.w500),
          c.textPrimary,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surfacePrimary,
      hintStyle: tint(t.body, c.textTertiary),
      labelStyle: tint(t.subhead, c.textSecondary),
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
        borderSide: BorderSide(color: c.borderStrong.withValues(alpha: 0.7)),
      ),
      errorBorder: fieldBorder.copyWith(borderSide: BorderSide(color: c.error)),
      focusedErrorBorder: fieldBorder.copyWith(
        borderSide: BorderSide(color: c.error, width: 1.5),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: Colors.transparent,
      modalBackgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      modalBarrierColor: c.scrim,
      elevation: 0,
      modalElevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: AtchaRadius.xlTop),
      showDragHandle: false,
      clipBehavior: Clip.antiAlias,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surfacePrimary,
      surfaceTintColor: Colors.transparent,
      barrierColor: c.scrim,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: AtchaRadius.lgAll),
      titleTextStyle: tint(t.title3, c.textPrimary),
      contentTextStyle: tint(t.body, c.textSecondary),
    ),
    // Feature code shows feedback with Toast; this only keeps a stray
    // SnackBar on-brand.
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.surfaceElevated,
      contentTextStyle: tint(t.subhead, c.textPrimary),
      actionTextColor: c.rose,
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: AtchaRadius.mdAll),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.textPrimary,
      linearTrackColor: c.textPrimary.withValues(alpha: 0.14),
      circularTrackColor: Colors.transparent,
      refreshBackgroundColor: c.surfaceElevated,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: AtchaRadius.smAll,
        border: Border.all(color: c.glassBorder),
      ),
      textStyle: tint(t.caption, c.textPrimary),
    ),
    textButtonTheme: TextButtonThemeData(
      style: quietButton.copyWith(
        foregroundColor: WidgetStatePropertyAll(c.textPrimary),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: quietButton.copyWith(
        backgroundColor: WidgetStatePropertyAll(c.paperHighlight),
        foregroundColor: WidgetStatePropertyAll(c.wine900),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: quietButton.copyWith(
        foregroundColor: WidgetStatePropertyAll(c.textPrimary),
        side: WidgetStatePropertyAll(BorderSide(color: c.glassBorder)),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        splashFactory: NoSplash.splashFactory,
        overlayColor: WidgetStatePropertyAll(c.pressOverlay),
        foregroundColor: WidgetStatePropertyAll(c.textPrimary),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStatePropertyAll(c.paperHighlight),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.rose : c.surfaceElevated,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.rose : Colors.transparent,
      ),
      checkColor: WidgetStatePropertyAll(c.wine900),
      side: BorderSide(color: c.textTertiary, width: 1.5),
      shape: const RoundedRectangleBorder(borderRadius: AtchaRadius.xsAll),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.rose : c.textTertiary,
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.iOS: AtchaPageTransitionsBuilder.cupertino(),
        TargetPlatform.macOS: AtchaPageTransitionsBuilder.cupertino(),
        TargetPlatform.android: AtchaPageTransitionsBuilder.sharedAxis(),
        TargetPlatform.fuchsia: AtchaPageTransitionsBuilder.sharedAxis(),
        TargetPlatform.linux: AtchaPageTransitionsBuilder.sharedAxis(),
        TargetPlatform.windows: AtchaPageTransitionsBuilder.sharedAxis(),
      },
    ),
    extensions: const [c],
  );
}

/// Page transitions with the wine world under every page.
///
/// Each route paints its own [AtchaBackdrop] beneath the page, so the
/// transparent scaffolds sit on gradient, glow and grain, and a pushed page
/// carries its own backdrop as it moves (no flash of an empty frame).
///
/// - iOS and macOS: the Cupertino slide (keeps the edge swipe back).
/// - Everywhere else: a horizontal shared-axis transition (a short slide
///   with a fade), which reads as "forward" without the Material zoom.
class AtchaPageTransitionsBuilder extends PageTransitionsBuilder {
  const AtchaPageTransitionsBuilder.cupertino() : _cupertino = true;
  const AtchaPageTransitionsBuilder.sharedAxis() : _cupertino = false;

  final bool _cupertino;

  static const PageTransitionsBuilder _ios = CupertinoPageTransitionsBuilder();
  static const PageTransitionsBuilder _axis = SharedAxisPageTransitionsBuilder(
    transitionType: SharedAxisTransitionType.horizontal,
    fillColor: AtchaPalette.wine900,
  );

  PageTransitionsBuilder get _inner => _cupertino ? _ios : _axis;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      _inner.delegatedTransition;

  @override
  Duration get transitionDuration => _inner.transitionDuration;

  @override
  Duration get reverseTransitionDuration => _inner.reverseTransitionDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _inner.buildTransitions<T>(
    route,
    context,
    animation,
    secondaryAnimation,
    AtchaBackdrop(child: child),
  );
}

/// Shorthands used throughout the UI.
extension AtchaContext on BuildContext {
  AtchaColors get colors =>
      Theme.of(this).extension<AtchaColors>() ?? AtchaColors.wine;

  AtchaType get type => AtchaType.standard;

  AppLocalizations get l10n => AppLocalizations.of(this);

  AtchaMotion get motion => AtchaMotion.of(this);

  /// Whether the platform asks for reduced motion.
  bool get reduceMotion => AtchaMotion.isReduced(this);

  /// The current width class.
  AtchaBreakpoint get breakpoint => AtchaBreakpoint.of(this);
}
