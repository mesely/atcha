import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design/design.dart';
import '../features/notifications/presentation/push_coordinator.dart';
import '../features/premium/data/purchase_coordinator.dart';
import '../l10n/generated/app_localizations.dart';
import 'env.dart';
import 'router.dart';

const _delegates = <LocalizationsDelegate<Object>>[
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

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
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: buildAtchaTheme(Brightness.light),
      darkTheme: buildAtchaTheme(Brightness.dark),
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
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAtchaTheme(Brightness.light),
      darkTheme: buildAtchaTheme(Brightness.dark),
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
