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
    required this.header,
    required this.source,
    this.topBar,
    this.initialInvite,
    this.manage = false,
    this.onContinue,
    this.onSkip,
    this.continueBusy = false,
    this.notice,
  });

  final Widget header;
  final Widget? topBar;

  /// Analytics `source`: where the invite was made (`onboarding`, `connect`).
  final String source;

  /// The pending invite the session already knows about; created otherwise.
  final PendingInvite? initialInvite;

  /// Offer "Yeni kod oluştur" and "Daveti iptal et".
  final bool manage;

  /// Onboarding: moves on once the link is shared.
  final VoidCallback? onContinue;
  final VoidCallback? onSkip;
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
    await ref.read(inviteSharerProvider).copy(invite.code);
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

    final List<Widget> content;
    if (_loading) {
      content = [const _InviteSkeleton()];
    } else if (_loadError != null) {
      content = [
        ErrorState(
          compact: true,
          message: _loadError!.message(l10n),
          onRetry: _create,
        ),
      ];
    } else if (invite == null) {
      content = [
        StatusLine(
          kind: _cancelled ? StatusKind.sent : StatusKind.waiting,
          label: _cancelled ? l10n.connectCancelled : l10n.connectNoInvite,
        ),
      ];
    } else {
      content = [
        InviteCodeCard(invite: invite, copied: _copied, onCopy: _copy),
        const SizedBox(height: AtchaSpace.xl),
        if (_notice != null)
          StatusLine(kind: StatusKind.sent, label: _notice)
        else
          StatusLine(kind: StatusKind.waiting, label: l10n.connectPending),
        if (widget.manage) ...[
          const SizedBox(height: AtchaSpace.x2l),
          AtchaListTile(
            title: l10n.connectRegenerate,
            leading: AtchaIcons.retry,
            showChevron: false,
            onPressed: _working ? null : () => _create(replacing: true),
          ),
          AtchaListTile(
            title: l10n.connectCancelInvite,
            leading: AtchaIcons.close,
            showChevron: false,
            divider: false,
            onPressed: _working ? null : _cancel,
          ),
        ],
      ];
    }

    final actions = <Widget>[
      if (_actionError != null) ...[
        FieldMessage(_actionError!.message(l10n)),
        const SizedBox(height: AtchaSpace.lg),
      ],
      if (widget.notice != null) ...[
        FieldMessage(widget.notice!),
        const SizedBox(height: AtchaSpace.lg),
      ],
      if (invite == null && !_loading && _loadError == null)
        AtchaButton.primary(
          label: l10n.connectCreate,
          loading: _working,
          onPressed: _create,
        )
      else if (continuing)
        AtchaButton.primary(
          label: l10n.commonContinue,
          loading: widget.continueBusy,
          onPressed: widget.onContinue,
        )
      else
        KeyedSubtree(
          key: _shareKey,
          child: AtchaButton.primary(
            label: l10n.connectShare,
            icon: AtchaIcons.share,
            loading: _working,
            onPressed: invite == null ? null : _share,
          ),
        ),
      if (continuing) ...[
        const SizedBox(height: AtchaSpace.sm),
        KeyedSubtree(
          key: _shareKey,
          child: AtchaButton.tertiary(
            label: l10n.connectShareAgain,
            icon: AtchaIcons.share,
            expand: true,
            onPressed: _share,
          ),
        ),
      ] else if (widget.onSkip != null) ...[
        const SizedBox(height: AtchaSpace.sm),
        AtchaButton.tertiary(
          label: l10n.commonSkipForNow,
          expand: true,
          onPressed: widget.continueBusy ? null : widget.onSkip,
        ),
      ],
    ];

    return FlowLayout(
      topBar: widget.topBar,
      actions: actions,
      children: [
        widget.header,
        const SizedBox(height: AtchaSpace.x2l),
        ...content,
      ],
    );
  }
}

class _InviteSkeleton extends StatelessWidget {
  const _InviteSkeleton();

  @override
  Widget build(BuildContext context) => const Skeleton(
    child: AtchaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(
            width: AtchaSpace.x4l + AtchaSpace.lg,
            height: AtchaSpace.md,
          ),
          SizedBox(height: AtchaSpace.lg),
          SkeletonBox(
            width: AtchaSpace.x4l * 3,
            height: AtchaSpace.x3l - AtchaSpace.xs,
          ),
          SizedBox(height: AtchaSpace.x2l),
          SkeletonBox(width: AtchaSpace.x4l * 2, height: AtchaSpace.md),
        ],
      ),
    ),
  );
}
