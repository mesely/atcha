import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/realtime/couple_pulse.dart';
import '../design/art/love.dart';
import '../design/design.dart';
import '../features/home_widget/widget_sync.dart';
import '../features/notifications/presentation/push_coordinator.dart';
import '../features/premium/data/purchase_coordinator.dart';
import '../features/session/data/profile_locale_sync.dart';
import '../features/session/presentation/avatar_providers.dart';
import '../features/session/presentation/session_controller.dart';
import '../features/together/data/presence.dart';
import '../l10n/generated/app_localizations.dart';
import '../l10n/locale_registry.dart';
import 'app_locale.dart';
import 'env.dart';
import 'keyboard_dismiss.dart';
import 'router.dart';
import 'theme_choice.dart';

const _delegates = <LocalizationsDelegate<Object>>[
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

final _themes = {
  for (final v in AtchaThemeVariant.values) v: buildAtchaTheme(v),
};

/// Starts decoding the backdrop grain before the first frame needs it, and
/// lists the bundled fonts' licenses on the licenses page.
void _prepareDesign() {
  AtchaTextures.ensureLoaded();
  registerAtchaFontLicenses();
}

class AtchaApp extends ConsumerWidget {
  const AtchaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // App-wide: store transactions can arrive at any time (renewals,
    // Ask-to-Buy approvals, restores) and are verified with the server.
    ref
      ..watch(purchaseCoordinatorProvider)
      // Keeps the device registered and opens tapped notifications.
      ..watch(pushCoordinatorProvider);
    _prepareDesign();
    // One realtime channel per couple, open on every screen (also when a
    // notification opens a pushed route before the tabs exist).
    ref.watch(pulseListenerProvider);
    // Şu an buradayız: announce this phone to the partner while Atcha is open.
    ref.watch(partnerPresenceProvider);
    // Both faces start loading from the first frame (from disk after the first time).
    ref.watch(avatarWarmupProvider);
    // A kiss over the day's card only for a couple that opened flirty content.
    final intimate =
        ref.watch(sessionProvider).value?.couple?.flirtyEnabled ?? false;
    if (intimate != loveIntimateScenes) {
      loveIntimateScenes = intimate;
      loveReroll();
    }
    // Scenes with or without the Hilo & Selo pair (Ayarlar).
    loveFigures = ref.watch(sceneFiguresProvider);
    ref.watch(widgetSyncProvider);
    ref.watch(profileLocaleSyncProvider);
    final variant = ref.watch(themeChoiceProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      // The chosen theme in both system modes (it is not a light/dark
      // pair: both themes are a lit world with paper on it).
      theme: _themes[variant],
      color: AtchaColors.forVariant(variant).wine900,
      // The language chosen in Ayarlar, else the phone's (resolved against
      // the registry, English when Atcha does not speak it).
      locale: ref.watch(appLocaleProvider),
      supportedLocales: supportedAtchaLocales,
      localizationsDelegates: _delegates,
      localeResolutionCallback: resolveAtchaLocale,
      routerConfig: ref.watch(routerProvider),
      // Dragging any vertical list closes the keyboard.
      builder: (context, child) =>
          KeyboardDismissOnDrag(child: child ?? const SizedBox.shrink()),
    );
  }
}

/// Shown instead of the app when the build is missing its Supabase config.
class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    _prepareDesign();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _themes[AtchaThemeVariant.red],
      color: AtchaColors.red.wine900,
      supportedLocales: supportedAtchaLocales,
      localizationsDelegates: _delegates,
      localeResolutionCallback: resolveAtchaLocale,
      home: Builder(
        builder: (context) => Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AtchaSpace.gutter),
              child: Center(
                child: ErrorState(
                  title: context.l10n.envMissingTitle,
                  message:
                      '${context.l10n.envMissingBody}\n\n${Env.problems.join(', ')}',
                  onRetry: null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
