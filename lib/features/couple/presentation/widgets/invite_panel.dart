import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/supabase/failure.dart';
import '../../../../core/time/clock.dart';
import '../../../../design/design.dart';
import '../../../onboarding/presentation/widgets/flow_layout.dart';
import '../../../session/domain/session_snapshot.dart';
import '../../../session/presentation/session_controller.dart';
import '../../data/couple_repository.dart';
import '../../data/invite_sharer.dart';
import '../../domain/invite.dart';
import 'invite_views.dart';

/// "Davet et": the user's code, the share sheet, and the pending state.
///
/// While visible it refreshes the session every [pollInterval] and when the
/// app resumes, so the inviter sees the partner join without restarting;
/// the [ConnectedMomentListener] around it reacts to that.
class InvitePanel extends ConsumerStatefulWidget {
  const InvitePanel({
    super.key,
    required this.title,
    required this.body,
    required this.source,
    this.topBar,
    this.initialInvite,
    this.manage = false,
    this.onContinue,
    this.onSkip,
    this.onHaveCode,
    this.continueBusy = false,
    this.notice,
  });

  /// The head of the page (the title may carry `<i>accent</i>`).
  final String title;
  final String body;
  final Widget? topBar;

  /// Analytics `source`: where the invite was made (`onboarding`, `connect`).
  final String source;

  /// The pending invite the session already knows about; created otherwise.
  final PendingInvite? initialInvite;

  /// Offer "Yeni bağlantı oluştur" and "Daveti iptal et".
  final bool manage;

  /// Onboarding: moves on once the link is shared.
  final VoidCallback? onContinue;

  /// "Önce tek başıma bakayım".
  final VoidCallback? onSkip;

  /// "Davet kodum var": the other way in, entering a partner's code.
  final VoidCallback? onHaveCode;
  final bool continueBusy;

  /// A problem from the surrounding flow (finishing onboarding failed),
  /// shown just above the actions.
  final String? notice;

  static const pollInterval = Duration(seconds: 15);

  @override
  ConsumerState<InvitePanel> createState() => _InvitePanelState();
}

class _InvitePanelState extends ConsumerState<InvitePanel> {
  InviteCode? _invite;
  AppFailure? _loadError;
  bool _loading = false;
  bool _working = false;
  bool _shared = false;
  bool _cancelled = false;
  bool _copied = false;

  /// What just happened to the code ("Yeni kodun hazır…"), shown inline.
  String? _notice;

  /// Why replacing or cancelling didn't work, shown inline.
  AppFailure? _actionError;
  Timer? _poll;
  Timer? _copiedReset;
  AppLifecycleListener? _lifecycle;
  final _shareKey = GlobalKey();

  /// How long "Kopyalandı" stays before the button reads "Kodu kopyala"
  /// again.
  static const _copiedFor = Duration(seconds: 2);

  @override
  void initState() {
    super.initState();
    final pending = widget.initialInvite;
    if (pending != null &&
        pending.expiresAt.isAfter(ref.read(clockProvider)())) {
      _invite = InviteCode(
        code: pending.code,
        expiresAt: pending.expiresAt.toLocal(),
      );
    } else {
      unawaited(_create());
    }
    _poll = Timer.periodic(InvitePanel.pollInterval, (_) => _refresh());
    _lifecycle = AppLifecycleListener(onResume: _refresh);
  }

  @override
  void dispose() {
    _poll?.cancel();
    _copiedReset?.cancel();
    _lifecycle?.dispose();
    super.dispose();
  }

  void _refresh() {
    if (_invite == null) return;
    unawaited(ref.read(sessionProvider.notifier).refresh());
  }

  Future<void> _create({bool replacing = false}) async {
    setState(() {
      if (replacing) {
        _working = true;
      } else {
        _loading = true;
      }
      _loadError = null;
      _actionError = null;
      _notice = null;
    });
    try {
      final invite = await ref.read(coupleRepositoryProvider).createInvite();
      if (!mounted) return;
      setState(() {
        _invite = invite;
        _cancelled = false;
        _shared = false;
        _copied = false;
        if (replacing) _notice = context.l10n.connectRegenerated;
      });
      unawaited(
        ref
            .read(analyticsProvider)
            .track(
              AnalyticsEvent.partnerInviteCreated,
              props: {AnalyticsProp.source: widget.source},
            ),
      );
      unawaited(ref.read(sessionProvider.notifier).refresh());
    } on Object catch (e) {
      if (!mounted) return;
      final failure = mapError(e);
      setState(() {
        if (replacing) {
          _actionError = failure;
        } else {
          _loadError = failure;
        }
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _working = false;
        });
      }
    }
  }

  Future<void> _cancel() async {
    final l10n = context.l10n;
    final confirmed = await showAtchaConfirm(
      context,
      title: l10n.connectCancelTitle,
      message: l10n.connectCancelBody,
      confirmLabel: l10n.connectCancelInvite,
      cancelLabel: l10n.connectCancelKeep,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _working = true;
      _actionError = null;
      _notice = null;
    });
    try {
      await ref.read(coupleRepositoryProvider).cancelInvite();
      if (!mounted) return;
      setState(() {
        _invite = null;
        _cancelled = true;
      });
      unawaited(ref.read(sessionProvider.notifier).refresh());
    } on Object catch (e) {
      if (mounted) setState(() => _actionError = mapError(e));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _share() async {
    final invite = _invite;
    if (invite == null) return;
    final l10n = context.l10n;
    final box = _shareKey.currentContext?.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    final shared = await ref
        .read(inviteSharerProvider)
        .share(
          text: l10n.connectShareMessage(
            inviteLink(invite.code).toString(),
            formatInviteCode(invite.code),
          ),
          subject: l10n.connectShareSubject,
          origin: origin,
        );
    if (!mounted || !shared) return;
    setState(() => _shared = true);
    _trackShared('link');
  }

  Future<void> _copy() async {
    final invite = _invite;
    if (invite == null) return;
    await ref
        .read(inviteSharerProvider)
        .copy(inviteLink(invite.code).toString());
    if (!mounted) return;
    setState(() => _copied = true);
    _copiedReset?.cancel();
    _copiedReset = Timer(_copiedFor, () {
      if (mounted) setState(() => _copied = false);
    });
    _trackShared('copy');
  }

  void _trackShared(String how) => unawaited(
    ref
        .read(analyticsProvider)
        .track(
          AnalyticsEvent.partnerInviteShared,
          props: {
            AnalyticsProp.source: widget.source,
            AnalyticsProp.format: how,
          },
        ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final invite = _invite;
    final continuing = widget.onContinue != null && _shared;
    final noInvite = invite == null && !_loading && _loadError == null;

    // What the paper holds above its button: the link, or why there is none.
    final Widget slot;
    if (_loading) {
      slot = const _LinkSkeleton();
    } else if (_loadError != null) {
      slot = PaperNote(_loadError!.message(l10n), problem: true);
    } else if (invite == null) {
      slot = PaperNote(
        _cancelled ? l10n.connectCancelled : l10n.connectNoInvite,
      );
    } else {
      slot = InviteLinkField(invite: invite, copied: _copied, onCopy: _copy);
    }

    final Widget button;
    if (_loadError != null) {
      button = FlowButton(label: l10n.commonRetry, onPressed: _create);
    } else if (noInvite) {
      button = FlowButton(
        label: l10n.connectCreate,
        onPressed: _working ? null : _create,
      );
    } else if (continuing) {
      button = FlowButton(
        label: l10n.commonContinue,
        onPressed: widget.continueBusy ? null : widget.onContinue,
      );
    } else {
      button = KeyedSubtree(
        key: _shareKey,
        child: FlowButton(
          label: l10n.connectShare,
          onPressed: invite == null || _working ? null : _share,
        ),
      );
    }

    final aside = <Widget>[
      if (_notice != null) PaperNote(_notice!, success: true),
      if (_actionError != null)
        PaperNote(_actionError!.message(l10n), problem: true),
      if (widget.notice != null) PaperNote(widget.notice!, problem: true),
    ];

    final links = <Widget>[
      if (continuing)
        KeyedSubtree(
          key: _shareKey,
          child: AtLink(l10n.connectShareAgain, onPressed: _share),
        )
      else if (widget.onSkip != null)
        AtLink(
          l10n.connectSkipAlone,
          onPressed: widget.continueBusy ? null : widget.onSkip,
        ),
      if (widget.manage && invite != null) ...[
        AtLink(
          l10n.connectRegenerate,
          onPressed: _working ? null : () => _create(replacing: true),
        ),
        AtLink(l10n.connectCancelInvite, onPressed: _working ? null : _cancel),
      ],
      if (widget.onHaveCode != null)
        AtLink(l10n.connectHaveCode, onPressed: widget.onHaveCode),
    ];

    return FlowLayout(
      topBar: widget.topBar,
      children: [
        FlowHeader(title: widget.title, body: widget.body),
        SizedBox(height: flowCardGap(context)),
        FlowCard(
          eyebrow: l10n.connectLinkEyebrow,
          eyebrowTrailing: invite == null
              ? null
              : InviteExpiry(expiresAt: invite.expiresAt),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              slot,
              const SizedBox(height: 18),
              button,
              for (final note in aside) ...[const SizedBox(height: 12), note],
            ],
          ),
        ),
        if (links.isNotEmpty) const SizedBox(height: 8),
        ...links,
      ],
    );
  }
}

/// The link field while the link is being made.
class _LinkSkeleton extends StatelessWidget {
  const _LinkSkeleton();

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Skeleton(
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: at.ink.withValues(alpha: .06),
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.centerLeft,
        child: Container(
          width: 150,
          height: 10,
          decoration: BoxDecoration(
            color: at.ink.withValues(alpha: .14),
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ),
    );
  }
}
