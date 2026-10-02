import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/art/art.dart';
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

  /// The envelope on its glow at the head of the screen.
  static const double artSize = AtchaSpace.x5l + AtchaSpace.xl;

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
    final colors = context.colors;
    final type = context.type;
    final complete = _code.text.length == VerifyCodeScreen.codeLength;

    return Scaffold(
      body: FlowLayout(
        topBar: Align(
          alignment: AlignmentDirectional.centerStart,
          child: FlowBackButton(onPressed: _changeEmail),
        ),
        actions: [
          AtchaButton.primary(
            label: l10n.authVerify,
            loading: _verifying,
            onPressed: complete ? _verify : null,
          ),
          const SizedBox(height: AtchaSpace.xs),
          AtchaButton.tertiary(
            label: l10n.authChangeEmail,
            icon: AtchaIcons.edit,
            expand: true,
            onPressed: _verifying ? null : _changeEmail,
          ),
        ],
        children: [
          FlowHeader(
            art: const ArtObject(
              AtchaObject.lockedWithKey,
              size: VerifyCodeScreen.artSize,
              tilt: 6,
            ),
            title: l10n.authCodeTitle,
            body: l10n.authCodeSentTo,
          ),
          const SizedBox(height: AtchaSpace.md),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _EmailChip(email: widget.email),
          ),
          const SizedBox(height: AtchaSpace.x2l),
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
          const SizedBox(height: AtchaSpace.xl),
          if (_resent && _cooldown.isActive) ...[
            FieldMessage(l10n.authCodeResent, tone: FlowTone.success),
            const SizedBox(height: AtchaSpace.sm),
          ],
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AnimatedSwitcher(
              duration: context.motion.base,
              child: _cooldown.isActive
                  ? _CooldownLine(
                      seconds: _cooldown.secondsLeft,
                      total: _cooldown.length.inSeconds,
                    )
                  : Transform.translate(
                      // Text buttons carry inner padding; this lines the
                      // label up with the text above and below.
                      offset: const Offset(-AtchaSpace.md, 0),
                      child: AtchaButton.tertiary(
                        label: l10n.authResend,
                        icon: AtchaIcons.retry,
                        compact: true,
                        loading: _resending,
                        onPressed: _verifying ? null : _resend,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: AtchaSpace.xs),
          Text(
            l10n.authCodeSpamHint,
            style: type.footnote.copyWith(color: colors.textTertiary),
          ),
        ],
      ),
    );
  }
}

/// The address the code went to, as a quiet glass pill.
class _EmailChip extends StatelessWidget {
  const _EmailChip({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GlassSurface(
      borderRadius: AtchaRadius.pillAll,
      padding: const EdgeInsets.symmetric(
        horizontal: AtchaSpace.md,
        vertical: AtchaSpace.sm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            AtchaIcons.mail,
            size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
            color: colors.rose,
          ),
          const SizedBox(width: AtchaSpace.sm),
          Flexible(
            child: Text(
              email,
              overflow: TextOverflow.ellipsis,
              style: context.type.bodyStrong.copyWith(
                color: colors.textPrimary,
              ),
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

  static const ringStroke = 2.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final ring = AtchaIcons.scaled(context, AtchaIcons.sizeSmall);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AtchaSpace.minTarget),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: ring,
            child: CircularProgressIndicator(
              value: total == 0 ? 0 : seconds / total,
              strokeWidth: ringStroke,
              strokeCap: StrokeCap.round,
              color: colors.rose,
              backgroundColor: colors.textPrimary.withValues(alpha: 0.12),
            ),
          ),
          const SizedBox(width: AtchaSpace.sm),
          Flexible(
            child: Text(
              context.l10n.authResendIn(seconds),
              style: type
                  .tabular(type.subhead)
                  .copyWith(color: colors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
