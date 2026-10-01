import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/design.dart';
import '../../../auth/presentation/widgets/slot_code_field.dart';
import '../../../onboarding/presentation/widgets/flow_layout.dart';
import '../../../session/presentation/session_controller.dart';
import '../../data/couple_repository.dart';
import '../../domain/invite.dart';
import '../join_flow.dart';
import 'invite_views.dart';

/// "Kodu gir": type or paste a partner's code, see whose invite it is, join.
///
/// Problems with the code are explained right under the field, which stays
/// editable: correcting the code is the way forward.
class EnterCodePanel extends ConsumerStatefulWidget {
  const EnterCodePanel({
    super.key,
    required this.header,
    required this.yourName,
    required this.onJoined,
    this.topBar,
    this.initialCode,
    this.onSkip,
    this.onShowOwnInvite,
    this.notice,
  });

  final Widget header;
  final Widget? topBar;

  /// Your first name, for the pair mark on the confirmation.
  final String yourName;

  /// A code from a deep link: prefilled and previewed straight away.
  final String? initialCode;

  /// Runs after `accept_invite` succeeded; the panel keeps showing progress
  /// until it completes.
  final Future<void> Function(JoinResult result, InvitePreview preview)
  onJoined;
  final VoidCallback? onSkip;

  /// For `invite_own`: switch to the user's own invite instead.
  final VoidCallback? onShowOwnInvite;

  /// A problem from the surrounding flow, shown just above the actions.
  final String? notice;

  @override
  ConsumerState<EnterCodePanel> createState() => _EnterCodePanelState();
}

class _EnterCodePanelState extends ConsumerState<EnterCodePanel> {
  final _code = TextEditingController();
  final _focus = FocusNode();
  late final JoinFlow _flow;
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    _flow = JoinFlow(() => ref.read(coupleRepositoryProvider))
      ..addListener(_onFlow);
    final initial = widget.initialCode;
    if (initial != null) {
      final code = normalizeInviteCode(initial);
      _code.text = code.length > inviteCodeLength
          ? code.substring(0, inviteCodeLength)
          : code;
      if (_code.text.length == inviteCodeLength) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _preview());
      }
    }
  }

  @override
  void dispose() {
    _flow
      ..removeListener(_onFlow)
      ..dispose();
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onFlow() {
    final state = _flow.value;
    // A code that can never work (or just worked) no longer needs keeping
    // from the deep link it came in.
    if (state is JoinJoined ||
        (state is JoinFailed && state.problem.isTerminal)) {
      unawaited(ref.read(pendingInviteCodeProvider.notifier).clear());
    }
    if (mounted) setState(() {});
  }

  Future<void> _preview() async {
    if (!isWellFormedInviteCode(_code.text) || _flow.busy) return;
    FocusScope.of(context).unfocus();
    await _flow.preview(_code.text);
  }

  Future<void> _accept() async {
    final state = _flow.value;
    final result = await _flow.accept();
    if (result == null || !mounted) return;
    final preview = switch (state) {
      JoinReady(:final preview) => preview,
      JoinFailed(:final preview?) => preview,
      _ => null,
    };
    if (preview == null) return;
    setState(() => _finishing = true);
    try {
      await widget.onJoined(result, preview);
    } finally {
      if (mounted) setState(() => _finishing = false);
    }
  }

  void _otherCode() {
    _flow.reset();
    _code.clear();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = _flow.value;

    final InvitePreview? preview = switch (state) {
      JoinReady(:final preview) ||
      JoinAccepting(:final preview) ||
      JoinJoined(:final preview) => preview,
      JoinFailed(:final preview) => preview,
      _ => null,
    };

    if (preview != null) {
      final failed = state is JoinFailed ? state : null;
      return FlowLayout(
        topBar: widget.topBar,
        actions: [
          AtchaButton.primary(
            label: l10n.connectJoin,
            loading:
                state is JoinAccepting || state is JoinJoined || _finishing,
            onPressed: failed != null && !failed.problem.isRetryable
                ? null
                : _accept,
          ),
          const SizedBox(height: AtchaSpace.sm),
          AtchaButton.tertiary(
            label: l10n.connectOtherCode,
            expand: true,
            onPressed: state is JoinAccepting || state is JoinJoined
                ? null
                : _otherCode,
          ),
        ],
        children: [
          InvitePreviewView(yourName: widget.yourName, preview: preview),
          if (failed != null) ...[
            const SizedBox(height: AtchaSpace.xl),
            _ProblemMessage(problem: failed.problem),
          ],
        ],
      );
    }

    // A character no code contains (0, O, 1, I) is explained as it is
    // typed, before any request: typos never cost a server attempt.
    final failure =
        (state is JoinFailed ? state.problem : null) ??
        (inviteCodeForbiddenChars(_code.text).isNotEmpty
            ? JoinProblem.malformed
            : null);
    final complete = isWellFormedInviteCode(_code.text);
    return FlowLayout(
      topBar: widget.topBar,
      actions: [
        if (widget.notice != null) ...[
          FieldMessage(widget.notice!),
          const SizedBox(height: AtchaSpace.lg),
        ],
        AtchaButton.primary(
          label: l10n.connectViewInvite,
          loading: state is JoinPreviewing,
          onPressed: complete && failure != JoinProblem.rateLimited
              ? _preview
              : null,
        ),
        if (widget.onSkip != null) ...[
          const SizedBox(height: AtchaSpace.sm),
          AtchaButton.tertiary(
            label: l10n.commonSkipForNow,
            expand: true,
            onPressed: widget.onSkip,
          ),
        ],
      ],
      children: [
        widget.header,
        const SizedBox(height: AtchaSpace.x2l),
        SlotCodeField(
          controller: _code,
          focusNode: _focus,
          length: inviteCodeLength,
          groupSize: inviteCodeLength ~/ 2,
          semanticLabel: l10n.connectCodeFieldLabel,
          keyboardType: TextInputType.visiblePassword,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: const [InviteCodeInputFormatter()],
          enabled: state is! JoinPreviewing,
          onChanged: (_) {
            if (_flow.value is JoinFailed) {
              _flow.reset();
            } else {
              setState(() {});
            }
          },
          onCompleted: (_) => _preview(),
        ),
        if (failure != null) ...[
          const SizedBox(height: AtchaSpace.lg),
          _ProblemMessage(problem: failure),
          if (failure == JoinProblem.own && widget.onShowOwnInvite != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Transform.translate(
                offset: const Offset(-AtchaSpace.md, 0),
                child: AtchaButton.tertiary(
                  label: l10n.joinProblemOwnAction,
                  compact: true,
                  onPressed: widget.onShowOwnInvite,
                ),
              ),
            ),
        ],
      ],
    );
  }
}

/// A join problem as one message under the field: icon, title, sentence.
class _ProblemMessage extends StatelessWidget {
  const _ProblemMessage({required this.problem});

  final JoinProblem problem;

  @override
  Widget build(BuildContext context) {
    final copy = joinProblemCopy(problem, context.l10n);
    return FieldMessage('${copy.title} ${copy.body}');
  }
}
