import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/analytics/analytics.dart';
import '../../../design/design.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../session/presentation/session_controller.dart';
import '../data/entitlement_repository.dart';
import '../data/purchase_coordinator.dart';
import '../data/store_gateway.dart';
import '../domain/entitlement.dart';
import '../domain/store.dart';

/// Store products with their store-localized prices; empty when the store
/// is unavailable.
final storeProductsProvider = FutureProvider.autoDispose<List<StoreProduct>>((
  ref,
) async {
  final store = ref.watch(storeGatewayProvider);
  if (!await store.isAvailable()) return const [];
  return store.products();
});

String purchaseProblemText(AppLocalizations l10n, PurchaseProblem p) =>
    switch (p) {
      PurchaseProblem.pending => l10n.premiumPending,
      PurchaseProblem.receiptInUse => l10n.premiumReceiptInUse,
      PurchaseProblem.invalidReceipt => l10n.premiumInvalid,
      PurchaseProblem.unavailable => l10n.premiumTryLater,
      PurchaseProblem.unknown => l10n.premiumUnknownError,
    };

/// Opened only from locked content or Settings, never before the first
/// reveal or inside one. Prices are the store's; premium starts only when
/// the server has verified the purchase.
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key, this.source});

  /// Where the paywall was opened from (analytics only).
  final String? source;

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  String? _selected;
  bool _busy = false;
  String? _notice;
  StreamSubscription<PurchaseOutcome>? _outcomes;
  Timer? _restoreTimeout;

  @override
  void initState() {
    super.initState();
    unawaited(
      ref
          .read(analyticsProvider)
          .track(
            AnalyticsEvent.premiumViewed,
            props: {AnalyticsProp.source: widget.source ?? 'unknown'},
          ),
    );
    _outcomes = ref
        .read(purchaseCoordinatorProvider)
        .outcomes
        .listen(_onOutcome);
    // The partner may have subscribed since this was last read.
    unawaited(Future.microtask(() => ref.invalidate(entitlementProvider)));
  }

  @override
  void dispose() {
    unawaited(_outcomes?.cancel());
    _restoreTimeout?.cancel();
    super.dispose();
  }

  void _onOutcome(PurchaseOutcome o) {
    if (!mounted) return;
    final l10n = context.l10n;
    _restoreTimeout?.cancel();
    setState(() {
      _busy = false;
      _notice = switch (o) {
        PurchaseVerified() => null,
        PurchasePending() => l10n.premiumPending,
        PurchaseCanceled() => null,
        PurchaseFailed(:final problem) => purchaseProblemText(l10n, problem),
      };
    });
    if (o is PurchaseVerified && o.entitlement.isPremium) {
      Toast.show(context, l10n.premiumWelcome, kind: ToastKind.success);
    }
  }

  Future<void> _buy(String productId) async {
    setState(() {
      _busy = true;
      _notice = null;
    });
    unawaited(
      ref
          .read(analyticsProvider)
          .track(
            AnalyticsEvent.purchaseStarted,
            props: {AnalyticsProp.productId: productId},
          ),
    );
    try {
      await ref.read(storeGatewayProvider).buy(productId);
      // The outcome arrives through the coordinator.
    } on Object {
      if (mounted) {
        setState(() {
          _busy = false;
          _notice = context.l10n.premiumStoreUnavailable;
        });
      }
    }
  }

  Future<void> _restore() async {
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await ref.read(storeGatewayProvider).restore();
      // Stores deliver restored transactions on the purchase stream; when
      // there are none, nothing arrives at all.
      _restoreTimeout = Timer(const Duration(seconds: 8), () {
        if (mounted && _busy) {
          setState(() {
            _busy = false;
            _notice = context.l10n.premiumNothingToRestore;
          });
        }
      });
    } on Object {
      if (mounted) {
        setState(() {
          _busy = false;
          _notice = context.l10n.premiumStoreUnavailable;
        });
      }
    }
  }

  Future<void> _manage() async {
    final ios =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
    await launchUrl(
      Uri.parse(
        ios
            ? 'https://apps.apple.com/account/subscriptions'
            : 'https://play.google.com/store/account/subscriptions',
      ),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entitlement = ref.watch(entitlementProvider).value;
    if (entitlement != null && entitlement.isPremium) {
      return _ActivePremium(entitlement: entitlement, onManage: _manage);
    }
    final products = ref.watch(storeProductsProvider);
    final list = products.value ?? const [];
    // No plan is pushed: the shortest commitment comes first and selected.
    final selected = _selected ?? (list.isEmpty ? null : list.first.id);
    final storeDown = products.hasValue && list.isEmpty;

    return AtchaPage(
      exit: AtchaPageExit.close,
      notice: _notice,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AtchaButton.primary(
            label: l10n.premiumContinue,
            loading: _busy,
            onPressed: selected == null || _busy ? null : () => _buy(selected),
          ),
          const SizedBox(height: AtchaSpace.sm),
          AtchaButton.tertiary(
            label: l10n.premiumRestore,
            expand: true,
            onPressed: _busy || storeDown ? null : _restore,
          ),
        ],
      ),
      children: [
        AtchaPageTitle(
          eyebrow: Eyebrow(l10n.premiumEyebrow),
          title: l10n.premiumTitle,
          lead: l10n.premiumLead,
        ),
        const SizedBox(height: AtchaSpace.x2l),
        for (final b in [
          l10n.premiumBenefitPacks,
          l10n.premiumBenefitRounds,
          l10n.premiumBenefitPhotos,
          l10n.premiumBenefitIdeas,
        ]) ...[_Benefit(text: b), const SizedBox(height: AtchaSpace.md)],
        const SizedBox(height: AtchaSpace.xl),
        SectionHeader(title: l10n.premiumPlansTitle),
        const SizedBox(height: AtchaSpace.md),
        if (products.isLoading && !products.hasValue)
          Skeleton(
            child: Column(
              children: [
                for (var i = 0; i < 2; i++) ...[
                  const SkeletonBox(height: 64, radius: AtchaRadius.mdAll),
                  const SizedBox(height: AtchaSpace.sm),
                ],
              ],
            ),
          )
        else if (storeDown)
          StatusLine(
            kind: StatusKind.offline,
            label: l10n.premiumStoreUnavailableShort,
            detail: l10n.premiumStoreUnavailable,
            onRetry: () => ref.invalidate(storeProductsProvider),
          )
        else
          for (final p in list) ...[
            ChoiceOption(
              label: p.isYearly ? l10n.premiumYearly : l10n.premiumMonthly,
              // The store's own localized price; never written by the app.
              detail: p.price,
              selected: p.id == selected,
              onPressed: _busy ? null : () => setState(() => _selected = p.id),
            ),
            const SizedBox(height: AtchaSpace.sm),
          ],
        const SizedBox(height: AtchaSpace.lg),
        Text(
          l10n.premiumTerms,
          style: context.type.caption.copyWith(
            color: context.colors.textTertiary,
          ),
        ),
      ],
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
            AtchaIcons.check,
            size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(width: AtchaSpace.md),
        Expanded(
          child: Text(
            text,
            style: context.type.body.copyWith(color: colors.textPrimary),
          ),
        ),
      ],
    );
  }
}

/// Already premium: who opened it and until when; no price, no guilt.
class _ActivePremium extends ConsumerWidget {
  const _ActivePremium({required this.entitlement, required this.onManage});

  final Entitlement entitlement;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final partner = ref.watch(sessionProvider).value?.partner?.firstName ?? '';
    final locale = Localizations.localeOf(context).toLanguageTag();
    final expires = entitlement.expiresAt;
    final who = entitlement.purchasedByMe
        ? l10n.premiumActiveByMe
        : l10n.premiumActiveByPartner(
            partner.isEmpty ? l10n.partnerFallbackName : partner,
          );
    final when = expires == null
        ? null
        : (entitlement.willRenew ? l10n.premiumRenews : l10n.premiumEnds)(
            DateFormat.yMMMMd(locale).format(expires.toLocal()),
          );
    return AtchaPage(
      exit: AtchaPageExit.close,
      bottom: entitlement.purchasedByMe
          ? AtchaButton.secondary(
              label: l10n.premiumManage,
              onPressed: onManage,
            )
          : null,
      children: [
        AtchaPageTitle(
          eyebrow: Eyebrow(l10n.premiumEyebrow, accentDot: true),
          title: l10n.premiumActiveTitle,
          lead: who,
        ),
        if (when != null) ...[
          const SizedBox(height: AtchaSpace.lg),
          Text(
            when,
            style: context.type.body.copyWith(color: colors.textSecondary),
          ),
        ],
      ],
    );
  }
}
