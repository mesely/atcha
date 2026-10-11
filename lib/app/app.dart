import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/realtime/couple_pulse.dart';
import '../design/design.dart';
import '../features/home_widget/widget_sync.dart';
import '../features/memories/presentation/memory_providers.dart';
import '../features/notifications/presentation/push_coordinator.dart';
import '../features/premium/data/purchase_coordinator.dart';
import '../l10n/generated/app_localizations.dart';
import 'env.dart';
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

/// Turkish first; English only when the device asks for it.
Locale resolveAtchaLocale(Locale? device, Iterable<Locale> supported) =>
    device?.languageCode == 'en' ? const Locale('en') : const Locale('tr');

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
    ref.watch(widgetSyncProvider);
    final memories = ref.watch(memoriesProvider).value;
    // Sign the first gallery thumbnails while another tab is visible.
    for (final memory in (memories ?? const []).take(6)) {
      if (memory.photos.isNotEmpty) {
        ref.watch(photoUrlProvider(memory.photos.first.storagePath));
      }
    }
    final variant = ref.watch(themeChoiceProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      // The chosen theme in both system modes (it is not a light/dark
      // pair: both themes are a lit world with paper on it).
      theme: _themes[variant],
      color: AtchaColors.forVariant(variant).wine900,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: _delegates,
      localeResolutionCallback: resolveAtchaLocale,
      routerConfig: ref.watch(routerProvider),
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
      supportedLocales: AppLocalizations.supportedLocales,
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
