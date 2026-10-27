import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/design.dart';
import '../../onboarding/presentation/widgets/flow_layout.dart';
import '../data/auth_repository.dart';
import '../domain/resend_cooldown.dart';
import 'auth_messages.dart';
import 'widgets/slot_code_field.dart';

/// The 6-digit code from the email. Submits itself when the last digit
/// lands; on success the auth state change routes the user onward, so this
/// screen never navigates forward itself.
class VerifyCodeScreen extends ConsumerStatefulWidget {
  const VerifyCodeScreen({super.key, required this.email});

  final String email;

  static const codeLength = 6;

  @override
  ConsumerState<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends ConsumerState<VerifyCodeScreen> {
  final _code = TextEditingController();
  final _focus = FocusNode();
  late final ResendCooldown _cooldown;
  bool _verifying = false;
  bool _resending = false;
  bool _resent = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // A code was sent just before this screen opened.
    _cooldown = ResendCooldown(clock: ref.read(clockProvider))
      ..addListener(_rebuild)
      ..start();
  }

  @override
  void dispose() {
    _cooldown
      ..removeListener(_rebuild)
      ..dispose();
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  Future<void> _verify() async {
    final code = _code.text;
    if (code.length != VerifyCodeScreen.codeLength || _verifying) return;
    setState(() {
      _verifying = true;
      _error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .verifyEmailCode(email: widget.email, code: code);
      // Signed in: the session stream takes it from here.
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _verifying = false;
        _error = authFailureMessage(mapError(e), context.l10n);
        _code.clear();
      });
      _focus.requestFocus();
    }
  }

  Future<void> _resend() async {
    if (_resending || _cooldown.isActive) return;
    setState(() {
      _resending = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).sendEmailCode(widget.email);
      if (!mounted) return;
      _cooldown.start();
      setState(() => _resent = true);
      _code.clear();
      _focus.requestFocus();
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _error = authFailureMessage(mapError(e), context.l10n));
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  void _changeEmail() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.auth);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final complete = _code.text.length == VerifyCodeScreen.codeLength;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FlowLayout(
        topBar: FlowTopBar(onBack: _changeEmail),
        children: [
          FlowHeader(title: l10n.authCodeTitle, body: l10n.authCodeSentTo),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _EmailChip(email: widget.email),
          ),
          SizedBox(height: flowCardGap(context) - 12),
          FlowCard(
            eyebrow: l10n.authCodeEyebrow,
            tape: AtHue.rose,
            tapeLeft: null,
            tapeTilt: 4,
            peekAlt: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SlotCodeField(
                  controller: _code,
                  focusNode: _focus,
                  length: VerifyCodeScreen.codeLength,
                  semanticLabel: l10n.authCodeFieldLabel,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  autofillHints: const [AutofillHints.oneTimeCode],
                  autofocus: true,
                  enabled: !_verifying,
                  error: _error,
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                  onCompleted: (_) => _verify(),
                ),
                const SizedBox(height: 18),
                FlowButton(
                  label: l10n.authVerify,
                  onPressed: complete && !_verifying ? _verify : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (_resent && _cooldown.isActive)
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: FieldMessage(l10n.authCodeResent, tone: FlowTone.success),
            ),
          Center(
            child: AnimatedSwitcher(
              duration: context.motion.base,
              child: _cooldown.isActive
                  ? _CooldownLine(
                      seconds: _cooldown.secondsLeft,
                      total: _cooldown.length.inSeconds,
                    )
                  : AtLink(
                      l10n.authResend,
                      onPressed: _verifying || _resending ? null : _resend,
                    ),
            ),
          ),
          AtLink(
            l10n.authChangeEmail,
            onPressed: _verifying ? null : _changeEmail,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.authCodeSpamHint,
            textAlign: TextAlign.center,
            style: AtType.cap.copyWith(color: at.ivory3),
          ),
        ],
      ),
    );
  }
}

/// The address the code went to, as one of the board's chips (the text gives
/// way before it can overflow).
class _EmailChip extends StatelessWidget {
  const _EmailChip({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Container(
      constraints: const BoxConstraints(minHeight: 30),
      padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
      decoration: ShapeDecoration(
        color: at.ivory.withValues(alpha: .08),
        shape: StadiumBorder(
          side: BorderSide(color: at.ivory.withValues(alpha: .2), width: 1.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AtIcon(AtIcons.envelope, size: 16, color: at.ivory),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              email,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AtType.cap.copyWith(color: at.ivory),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Yeni kod 42 sn sonra": the wait made visible as a small ring that
/// empties, in tabular figures so the line doesn't jitter as it counts.
class _CooldownLine extends StatelessWidget {
  const _CooldownLine({required this.seconds, required this.total});

  final int seconds;
  final int total;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(
              value: total == 0 ? 0 : seconds / total,
              strokeWidth: 2,
              strokeCap: StrokeCap.round,
              color: at.ivory2,
              backgroundColor: at.ivory.withValues(alpha: 0.14),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              context.l10n.authResendIn(seconds),
              style: AtType.small.copyWith(
                color: at.ivory2,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
