import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/env.dart';
import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../onboarding/presentation/widgets/flow_layout.dart';
import '../../safety/legal_links_row.dart';
import '../data/auth_repository.dart';
import '../data/dev_sign_in.dart';
import '../domain/email.dart';
import 'auth_messages.dart';

/// Email first: one field, one action. Apple and Google appear only when the
/// build has them configured (and Apple only on Apple platforms).
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key, this.providers});

  /// Providers to offer. Null: whatever this build enables.
  final List<SocialProvider>? providers;

  static List<SocialProvider> get enabledProviders => [
    if (Env.appleSignInEnabled &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS))
      SocialProvider.apple,
    if (Env.googleSignInEnabled) SocialProvider.google,
  ];

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _email = TextEditingController();
  final _focus = FocusNode();
  final _pass = TextEditingController();
  bool _reviewOpen = false;
  bool _touched = false;
  bool _sending = false;
  SocialProvider? _socialBusy;
  String? _error;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus && _email.text.isNotEmpty) {
        setState(() => _touched = true);
      }
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool get _valid => isPlausibleEmail(_email.text);
  bool get _busy => _sending || _socialBusy != null;

  Future<void> _send() async {
    if (!_valid || _busy) {
      setState(() => _touched = true);
      return;
    }
    final email = normalizeEmail(_email.text);
    // DEV ONLY: a seeded local test account goes straight in (no code).
    // kDebugMode first: a compile-time constant, so release builds drop
    // this branch and everything only it reaches.
    if (kDebugMode &&
        ref.read(devSignInEnabledProvider) &&
        DevSignIn.accountFor(email) != null) {
      return _devSignIn(email);
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).sendEmailCode(email);
      if (!mounted) return;
      setState(() => _sending = false);
      await context.push(Routes.verifyCode(email));
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = authFailureMessage(mapError(e), context.l10n);
      });
    }
  }

  /// DEV ONLY ([DevSignIn]). The router moves on once the session lands.
  Future<void> _devSignIn(String email) async {
    if (_busy) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).devSignIn(email);
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _error = authFailureMessage(mapError(e), context.l10n));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _social(SocialProvider provider) async {
    if (_busy) return;
    setState(() {
      _socialBusy = provider;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).signInWith(provider);
    } on Object catch (e) {
      if (!mounted) return;
      final failure = mapError(e);
      setState(() {
        _error = failure is AuthFailure
            ? context.l10n.authProviderFailed
            : authFailureMessage(failure, context.l10n);
      });
    } finally {
      if (mounted) setState(() => _socialBusy = null);
    }
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.welcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final providers = widget.providers ?? SignInScreen.enabledProviders;
    final showInvalid = _touched && _email.text.isNotEmpty && !_valid;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FlowLayout(
        topBar: FlowTopBar(onBack: _back),
        children: [
          FlowHeader(title: l10n.authEmailTitle, body: l10n.authEmailBody),
          SizedBox(height: flowCardGap(context)),
          FlowCard(
            eyebrow: l10n.authEmailLabel,
            tape: AtHue.lav,
            tapeLeft: null,
            tapeTilt: 4,
            peekAlt: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AutofillGroup(
                  child: AtField(
                    controller: _email,
                    focusNode: _focus,
                    icon: AtIcons.envelope,
                    hint: l10n.authEmailHint,
                    semanticLabel: l10n.authEmailLabel,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.go,
                    autofillHints: const [AutofillHints.email],
                    autocorrect: false,
                    enabled: !_busy,
                    error: showInvalid ? l10n.authEmailInvalid : null,
                    autofocus: true,
                    onChanged: (_) => setState(() => _error = null),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(height: 18),
                FlowButton(
                  label: l10n.authSendCode,
                  onPressed: _valid && _socialBusy == null && !_sending
                      ? _send
                      : null,
                ),
              ],
            ),
          ),
          AnimatedSize(
            duration: context.motion.base,
            curve: context.motion.curve,
            alignment: Alignment.topCenter,
            child: _error == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: FlowNotice(message: _error!),
                  ),
          ),
          const SizedBox(height: 20),
          _PrivacyNote(text: l10n.authPrivacyNote),
          if (kDebugMode && ref.watch(devSignInEnabledProvider)) ...[
            const SizedBox(height: 20),
            _DevQuickSignIn(
              busy: _busy,
              onPressed: (account) => _devSignIn(account.email),
            ),
          ],
          if (providers.isNotEmpty) ...[
            const SizedBox(height: 24),
            _OrDivider(label: l10n.authOrDivider),
            const SizedBox(height: 20),
            for (final (i, provider) in providers.indexed) ...[
              if (i > 0) const SizedBox(height: 12),
              _ProviderButton(
                label: switch (provider) {
                  SocialProvider.apple => l10n.authContinueApple,
                  SocialProvider.google => l10n.authContinueGoogle,
                },
                glyph: switch (provider) {
                  SocialProvider.apple => AtchaIcons.apple,
                  SocialProvider.google => AtchaIcons.google,
                },
                onPressed: _sending || _socialBusy != null
                    ? null
                    : () => _social(provider),
              ),
            ],
          ],
          // Last, so the form and the sign-in options keep the fold.
          const SizedBox(height: 12),
          const AtLegalLinks(),
          // For the store reviewers' demo accounts only (the server decides).
          AtLink(
            l10n.authReviewSignIn,
            key: const ValueKey('review-signin'),
            onPressed: _busy
                ? null
                : () => setState(() => _reviewOpen = !_reviewOpen),
          ),
          if (_reviewOpen) ...[
            const SizedBox(height: 8),
            Text(
              l10n.authReviewBody(
                _valid ? normalizeEmail(_email.text) : l10n.authEmailLabel,
              ),
              style: AtType.small.copyWith(color: at.ivory2),
            ),
            const SizedBox(height: 12),
            AtField(
              key: const ValueKey('review-passphrase'),
              controller: _pass,
              onPaper: false,
              hint: l10n.authReviewPassphrase,
              semanticLabel: l10n.authReviewPassphrase,
              obscureText: true,
              autocorrect: false,
            ),
            const SizedBox(height: 12),
            FlowButton(
              key: const ValueKey('review-continue'),
              kind: AtButtonKind.ghost,
              label: l10n.authReviewContinue,
              onPressed: _busy || !_valid
                  ? null
                  : () =>
                        _reviewSignIn(normalizeEmail(_email.text), _pass.text),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _reviewSignIn(String email, String passphrase) async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .reviewSignIn(email: email, passphrase: passphrase);
    } on AppFailure catch (e) {
      if (mounted) setState(() => _error = e.message(context.l10n));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }
}

/// DEV ONLY ([DevSignIn]): one tap per seeded local account. Plain text on
/// purpose (never translated, never shipped): it only exists in debug
/// builds against a local stack.
class _DevQuickSignIn extends StatelessWidget {
  const _DevQuickSignIn({required this.busy, required this.onPressed});

  final bool busy;
  final ValueChanged<DevAccount> onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AtFelt(
      flat: true,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'DEV · local test couple (no email code)',
            style: AtType.cap.copyWith(color: at.hue(AtHue.saffron).deep),
          ),
          const SizedBox(height: 8),
          for (final account in DevSignIn.accounts) ...[
            FlowButton(
              kind: AtButtonKind.ghost,
              small: true,
              label: '${account.name} olarak gir',
              onPressed: busy ? null : () => onPressed(account),
            ),
            const SizedBox(height: 4),
          ],
        ],
      ),
    );
  }
}

/// One quiet line under the paper: what the address is for.
class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: AtIcon(AtIcons.key, size: 16, color: at.ivory3),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: AtType.cap.copyWith(color: at.ivory3)),
        ),
      ],
    );
  }
}

/// "ya da" between two dashed rules.
class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    Widget rule() => Expanded(
      child: SizedBox(
        height: 2,
        child: CustomPaint(painter: _DashRule(at.ivory.withValues(alpha: .2))),
      ),
    );
    return Row(
      children: [
        rule(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(label, style: AtType.cap.copyWith(color: at.ivory3)),
        ),
        rule(),
      ],
    );
  }
}

class _DashRule extends CustomPainter {
  const _DashRule(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset((x + 5).clamp(0, size.width), size.height / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashRule old) => old.color != color;
}

/// Apple and Google keep their own marks (the providers require them); the
/// rest is the board's outlined button.
class _ProviderButton extends StatelessWidget {
  const _ProviderButton({
    required this.label,
    required this.glyph,
    required this.onPressed,
  });

  final String label;
  final IconData glyph;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AtchaPressable(
      onPressed: onPressed,
      borderRadius: BorderRadius.circular(27),
      semanticLabel: label,
      excludeChildSemantics: true,
      pressScale: 1,
      minSize: const Size(54, 48),
      builder: (context, state) => Opacity(
        opacity: onPressed == null ? .5 : 1,
        child: Container(
          height: 54,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(27),
            border: Border.all(
              color: at.ivory.withValues(alpha: .34),
              width: 1.6,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(glyph, size: 20, color: at.ivory),
              const SizedBox(width: 10),
              Text(label, style: AtType.button.copyWith(color: at.ivory)),
            ],
          ),
        ),
      ),
    );
  }
}
