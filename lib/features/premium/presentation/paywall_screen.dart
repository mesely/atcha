import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/legal_links.dart';
import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/time/clock.dart';
import '../../../design/design.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../data/entitlement_repository.dart';
import '../data/purchase_coordinator.dart';
import '../data/store_gateway.dart';
import '../domain/entitlement.dart';
import '../domain/store.dart';
import 'widgets/paywall_parts.dart';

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

/// What the paywall has to say about the last purchase or restore.
enum _NoticeKind { pending, failed, nothingToRestore }

@immutable
class _Notice {
  const _Notice(this.kind, this.message);

  final _NoticeKind kind;
  final String message;
}

/// Opened only from locked content or Settings, never before the first
/// reveal or inside one. Prices are the store's; premium starts only when
/// the server has verified the purchase.
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key, this.source, this.returnOnSuccess = false});

  /// Where the paywall was opened from (analytics only).
  final String? source;

  /// Opened from something locked: after a verified purchase it closes with
  /// `true` so that thing opens. Closing it otherwise returns to where it
  /// was opened, unchanged.
  final bool returnOnSuccess;

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  String? _selected;
  bool _busy = false;
  bool _restoring = false;
  bool _celebrate = false;
  _Notice? _notice;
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

  bool _purchaseReturned = false;

  void _onOutcome(PurchaseOutcome o) {
    if (!mounted || _purchaseReturned) return;
    final l10n = context.l10n;
    _restoreTimeout?.cancel();
    setState(() {
      _busy = false;
      _restoring = false;
      _notice = switch (o) {
        PurchaseVerified() => null,
        PurchasePending() => _Notice(_NoticeKind.pending, l10n.premiumPending),
        PurchaseCanceled() => null,
        PurchaseFailed(:final problem) => _Notice(
          problem == PurchaseProblem.pending
              ? _NoticeKind.pending
              : _NoticeKind.failed,
          purchaseProblemText(l10n, problem),
        ),
      };
      if (o is PurchaseVerified && o.entitlement.paid) _celebrate = true;
    });
    if (o is PurchaseVerified && o.entitlement.paid) {
      unawaited(AtchaHaptics.success());
      Toast.show(
        context,
        l10n.premiumWelcome,
        kind: ToastKind.success,
        bottomOffset: AtchaSpace.x5l + AtchaSpace.x3l,
      );
      if (widget.returnOnSuccess) {
        _purchaseReturned = true;
        unawaited(
          Future<void>.delayed(const Duration(milliseconds: 900), () {
            if (mounted &&
                (ModalRoute.of(context)?.isCurrent ?? false) &&
                Navigator.of(context).canPop()) {
              Navigator.of(context).pop(true);
            }
          }),
        );
      }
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
          _notice = _Notice(
            _NoticeKind.failed,
            context.l10n.premiumStoreUnavailable,
          );
        });
      }
    }
  }

  Future<void> _restore() async {
    setState(() {
      _busy = true;
      _restoring = true;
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
            _restoring = false;
            _notice = _Notice(
              _NoticeKind.nothingToRestore,
              context.l10n.premiumNothingToRestore,
            );
          });
        }
      });
    } on Object {
      if (mounted) {
        setState(() {
          _busy = false;
          _restoring = false;
          _notice = _Notice(
            _NoticeKind.failed,
            context.l10n.premiumStoreUnavailable,
          );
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

  Widget? _noticePanel(AppLocalizations l10n) {
    final n = _notice;
    if (n == null) return null;
    return PurchaseStatusPanel(
      key: ValueKey(n.message),
      object: switch (n.kind) {
        _NoticeKind.pending => 'moon',
        _NoticeKind.failed => 'letter',
        _NoticeKind.nothingToRestore => 'key',
      },
      hue: switch (n.kind) {
        _NoticeKind.pending => AtHue.lav,
        _NoticeKind.failed => AtHue.coral,
        _NoticeKind.nothingToRestore => AtHue.kraft,
      },
      title: switch (n.kind) {
        _NoticeKind.pending => l10n.premiumPendingTitle,
        _NoticeKind.failed => l10n.premiumErrorTitle,
        _NoticeKind.nothingToRestore => l10n.premiumRestoreTitle,
      },
      message: n.message,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final entitlement = ref.watch(entitlementProvider).value;
    // A paid couple sees its membership; a couple in the three-day preview
    // still sees the plans (buying keeps everything open after it ends).
    if (entitlement != null && entitlement.isPremium && entitlement.paid) {
      return ActivePremium(
        entitlement: entitlement,
        onManage: _manage,
        celebrate: _celebrate,
      );
    }
    final session = ref.watch(sessionProvider).value;
    final partner = session?.isConnected == true
        ? session?.partner?.firstName
        : null;
    final products = ref.watch(storeProductsProvider);
    final list = products.value ?? const [];
    final now = ref.watch(clockProvider)();
    final locale = Localizations.localeOf(context).toLanguageTag();
    String renewal(Duration period) =>
        DateFormat.yMMMMd(locale).format(now.add(period));
    // No plan is pushed: the shortest commitment comes first and selected.
    final selected = _selected ?? (list.isEmpty ? null : list.first.id);
    final selectedProduct = list.where((p) => p.id == selected).firstOrNull;
    final storeDown = products.hasValue && list.isEmpty;
    // Without a store the reason sits right above the disabled button.
    final panel = storeDown
        ? PurchaseStatusPanel(
            object: 'bell',
            hue: AtHue.kraft,
            title: l10n.premiumStoreUnavailableShort,
            message: l10n.premiumStoreUnavailable,
            action: Align(
              alignment: Alignment.centerLeft,
              child: AtButton(
                label: l10n.commonRetry,
                kind: AtButtonKind.canvas,
                small: true,
                expand: false,
                onPressed: () => ref.invalidate(storeProductsProvider),
              ),
            ),
          )
        : _noticePanel(l10n);

    return AtPage(
      exit: AtchaPageExit.close,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedSize(
            duration: context.motion.base,
            curve: context.motion.curve,
            alignment: Alignment.bottomCenter,
            child: panel == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: panel,
                  ),
          ),
          if (selectedProduct != null) ...[
            Text(
              '${selectedProduct.isYearly ? l10n.premiumYearly : l10n.premiumMonthly} · ${selectedProduct.price}',
              key: const ValueKey('premium_selected_plan'),
              textAlign: TextAlign.center,
              style: AtType.small.copyWith(
                color: at.ivory,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              // The total and the renewal date on the same screen (report 5).
              selectedProduct.isYearly
                  ? l10n.premiumYearlyRenewal(
                      selectedProduct.price,
                      renewal(const Duration(days: 365)),
                    )
                  : l10n.premiumMonthlyRenewal(
                      selectedProduct.price,
                      renewal(const Duration(days: 30)),
                    ),
              key: const ValueKey('premium_selected_renewal'),
              textAlign: TextAlign.center,
              style: AtType.cap.copyWith(color: at.ivory2),
            ),
            const SizedBox(height: 10),
          ],
          AtButton(
            label: l10n.premiumContinue,
            kind: AtButtonKind.hue,
            onPressed: selected == null || _busy ? null : () => _buy(selected),
          ),
          const SizedBox(height: 4),
          Opacity(
            opacity: _busy || storeDown ? .5 : 1,
            child: AtLink(
              _restoring ? l10n.premiumRestoreTitle : l10n.premiumRestore,
              onPressed: _busy || storeDown ? null : _restore,
            ),
          ),
        ],
      ),
      children: [
        PaywallHero(
          eyebrow: l10n.premiumEyebrow,
          title: l10n.paywallBoardTitle,
          lead: l10n.premiumLead,
        ),
        if (entitlement?.inPreview ?? false) ...[
          const SizedBox(height: 16),
          PreviewNote(endsAt: entitlement!.previewExpiresAt),
        ],
        const SizedBox(height: 20),
        ForBothNote(
          yourImage: ref.watch(myAvatarImageProvider),
          partnerImage: partner == null
              ? null
              : ref.watch(partnerAvatarImageProvider),
          title: l10n.premiumForBoth,
          detail: partner == null
              ? l10n.premiumForBothSolo
              : l10n.premiumForBothDetail(partner),
        ),
        AtSectionHeader(l10n.premiumFeaturesTitle, top: 30, bottom: 4),
        PremiumPlusList(features: premiumFeatures(context)),
        const SizedBox(height: 22),
        PremiumFreeCard(
          title: l10n.premiumFreeTitle,
          items: [
            l10n.premiumFreeToday,
            l10n.premiumFreeWeekly,
            l10n.premiumFreeTalk,
            l10n.premiumFreeMemories,
            l10n.premiumFreeDays,
            l10n.premiumFreeUs,
            l10n.premiumFreeYou,
          ],
        ),
        if (!storeDown)
          AtSectionHeader(l10n.premiumPlansTitle, top: 30, bottom: 12)
        else
          const SizedBox(height: 26),
        if (products.isLoading && !products.hasValue)
          Skeleton(
            child: Column(
              children: [
                for (var i = 0; i < 2; i++) ...[
                  const SkeletonBox(
                    height: 76,
                    radius: BorderRadius.all(Radius.circular(22)),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          )
        else if (!storeDown)
          for (final p in list) ...[
            PlanCard(
              title: p.isYearly ? l10n.premiumYearly : l10n.premiumMonthly,
              detail: p.isYearly
                  ? l10n.premiumYearlyDetail
                  : l10n.premiumMonthlyDetail,
              // The store's own localized price; never written by the app.
              price: p.price,
              selected: p.id == selected,
              onPressed: _busy ? null : () => setState(() => _selected = p.id),
            ),
            const SizedBox(height: 12),
          ],
        const SizedBox(height: 12),
        Text(
          l10n.premiumTerms,
          textAlign: TextAlign.center,
          style: AtType.cap.copyWith(color: at.ivory3),
        ),
        const LegalLinks(),
      ],
    );
  }
}

/// Already premium: the membership on a taped paper, and what is now open to
/// the two of you. No price, no guilt.
class ActivePremium extends ConsumerWidget {
  const ActivePremium({
    super.key,
    required this.entitlement,
    required this.onManage,
    this.celebrate = false,
  });

  final Entitlement entitlement;
  final VoidCallback onManage;

  /// Just bought in this visit: a short celebration.
  final bool celebrate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final at = context.at;
    final session = ref.watch(sessionProvider).value;
    final partnerName = session?.partner?.firstName;
    final partner = partnerName == null || partnerName.isEmpty
        ? l10n.partnerFallbackName
        : partnerName;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final expires = entitlement.expiresAt;
    final who = entitlement.purchasedByMe
        ? l10n.premiumActiveByMe
        : l10n.premiumActiveByPartner(partner);
    final when = expires == null
        ? null
        : (entitlement.willRenew ? l10n.premiumRenews : l10n.premiumEnds)(
            DateFormat.yMMMMd(locale).format(expires.toLocal()),
          );
    final plan = entitlement.isManual
        ? l10n.premiumPrivateBeta
        : switch (entitlement.productId) {
            PremiumProducts.yearly => l10n.premiumYearly,
            PremiumProducts.monthly => l10n.premiumMonthly,
            _ => null,
          };

    void open(PremiumFeature f) {
      final route = f.route;
      if (route == null) return;
      // Tabs are switched to, never pushed.
      if (route == Routes.play ||
          route == Routes.timeline ||
          route == Routes.today) {
        context.go(route);
      } else {
        unawaited(context.push<Object?>(route));
      }
    }

    return AtPage(
      exit: AtchaPageExit.close,
      bottom: entitlement.purchasedByMe && !entitlement.isManual
          ? AtButton(
              label: l10n.premiumManage,
              kind: AtButtonKind.ghost,
              icon: AtIcons.link,
              onPressed: onManage,
            )
          : null,
      children: [
        PaywallHero(
          eyebrow: celebrate ? l10n.premiumSuccessEyebrow : l10n.premiumEyebrow,
          title: l10n.paywallBoardActiveTitle,
          lead: who,
          overlay: celebrate
              ? const Positioned(
                  right: 14,
                  top: -26,
                  child: AtSticker(
                    tilt: 9,
                    child: AtObject('star', AtHue.saffron, size: 56),
                  ),
                )
              : null,
        ),
        const SizedBox(height: 20),
        _Membership(
          plan: plan,
          when: when,
          footer: entitlement.purchasedByMe || session?.isConnected != true
              ? null
              : l10n.premiumActiveManagedBy(partner),
          yourImage: ref.watch(myAvatarImageProvider),
          partnerImage: ref.watch(partnerAvatarImageProvider),
        ).atchaEntrance(index: 1),
        AtSectionHeader(l10n.premiumActiveUnlocked, top: 30, bottom: 4),
        PremiumFeatureList(
          onOpen: open,
          features: premiumFeatures(
            context,
            routes: const {
              'sunset': Routes.today,
              'cards': Routes.play,
              'mug': Routes.dateIdeas,
              'star': Routes.guides,
            },
          ),
        ),
        const SizedBox(height: 16),
        if (!entitlement.purchasedByMe)
          Text(
            l10n.premiumTerms,
            textAlign: TextAlign.center,
            style: AtType.cap.copyWith(color: at.ivory3),
          ),
      ],
    );
  }
}

/// The membership paper: the plan, the renewal line and the two of you.
class _Membership extends StatelessWidget {
  const _Membership({
    required this.plan,
    required this.when,
    required this.footer,
    this.yourImage,
    this.partnerImage,
  });

  final String? plan;
  final String? when;
  final String? footer;
  final ImageProvider? yourImage;
  final ImageProvider? partnerImage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    return AtPaper(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
      tapes: const [AtTapeSpec(AtHue.lav, left: 28, tilt: -4)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const AtObject('star', AtHue.saffron, size: 34),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  l10n.settingsPremium,
                  style: AtType.lead.copyWith(
                    fontSize: 21,
                    height: 26 / 21,
                    color: at.ink,
                  ),
                ),
              ),
              if (plan != null)
                Text(
                  plan!,
                  style: AtType.small.copyWith(
                    color: at.ink2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          if (when != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                AtIcon(AtIcons.calendar, size: 18, color: at.ink2),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    when!,
                    style: AtType.small.copyWith(color: at.ink2),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              AtAvPair(
                onPaper: true,
                first:
                    yourImage ??
                    const AssetImage('assets/atcha/cast/avatar_hilo.webp'),
                second:
                    partnerImage ??
                    const AssetImage('assets/atcha/cast/avatar_selo.webp'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  footer ?? l10n.settingsPremiumActiveDetail,
                  style: AtType.cap.copyWith(color: at.ink2),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
