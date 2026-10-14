import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/env.dart';
import '../../../app/legal_links.dart';
import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../onboarding/presentation/widgets/flow_layout.dart';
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

  /// The key on its glow at the head of the screen.
  static const double artSize = AtchaSpace.x5l + AtchaSpace.xl;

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
    final providers = widget.providers ?? SignInScreen.enabledProviders;
    final showInvalid = _touched && _email.text.isNotEmpty && !_valid;

    return Scaffold(
      body: FlowLayout(
        topBar: Align(
          alignment: AlignmentDirectional.centerStart,
          child: FlowBackButton(onPressed: _back),
        ),
        actions: [
          AtchaButton.primary(
            label: l10n.authSendCode,
            icon: AtchaIcons.send,
            loading: _sending,
            haptic: AtchaHaptic.light,
            onPressed: _valid && _socialBusy == null ? _send : null,
          ),
        ],
        children: [
          FlowHeader(
            art: ArtObject(
              AtchaObject.oldKey,
              size: SignInScreen.artSize,
              glowColor: context.colors.champagne,
            ),
            title: l10n.authEmailTitle,
            body: l10n.authEmailBody,
          ),
          const SizedBox(height: AtchaSpace.x2l),
          AutofillGroup(
            child: AtchaTextField(
              controller: _email,
              focusNode: _focus,
              label: l10n.authEmailLabel,
              hint: l10n.authEmailHint,
              leading: AtchaIcons.mail,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.go,
              autofillHints: const [AutofillHints.email],
              enabled: !_busy,
              error: showInvalid ? l10n.authEmailInvalid : null,
              autofocus: true,
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: (_) => _send(),
            ),
          ),
          AnimatedSize(
            duration: context.motion.base,
            curve: context.motion.curve,
            alignment: Alignment.topCenter,
            child: _error == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: AtchaSpace.lg),
                    child: FlowNotice(message: _error!),
                  ),
          ),
          const SizedBox(height: AtchaSpace.lg),
          _PrivacyNote(text: l10n.authPrivacyNote),
          if (kDebugMode && ref.watch(devSignInEnabledProvider)) ...[
            const SizedBox(height: AtchaSpace.xl),
            _DevQuickSignIn(
              busy: _busy,
              onPressed: (account) => _devSignIn(account.email),
            ),
          ],
          if (providers.isNotEmpty) ...[
            const SizedBox(height: AtchaSpace.x2l),
            _OrDivider(label: l10n.authOrDivider),
            const SizedBox(height: AtchaSpace.xl),
            for (final (i, provider) in providers.indexed) ...[
              if (i > 0) const SizedBox(height: AtchaSpace.md),
              AtchaButton.secondary(
                label: switch (provider) {
                  SocialProvider.apple => l10n.authContinueApple,
                  SocialProvider.google => l10n.authContinueGoogle,
                },
                icon: switch (provider) {
                  SocialProvider.apple => AtchaIcons.apple,
                  SocialProvider.google => AtchaIcons.google,
                },
                loading: _socialBusy == provider,
                onPressed: _sending ? null : () => _social(provider),
              ),
            ],
          ],
          // Last, so the form and the sign-in options keep the fold.
          const SizedBox(height: AtchaSpace.md),
          const LegalLinks(),
          // For the store reviewers' demo accounts only (the server decides).
          AtchaButton.tertiary(
            key: const ValueKey('review-signin'),
            label: l10n.authReviewSignIn,
            compact: true,
            expand: true,
            onPressed: _busy
                ? null
                : () => setState(() => _reviewOpen = !_reviewOpen),
          ),
          if (_reviewOpen) ...[
            const SizedBox(height: AtchaSpace.sm),
            Text(
              l10n.authReviewBody(
                _valid ? normalizeEmail(_email.text) : l10n.authEmailLabel,
              ),
              style: context.type.footnote.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            const SizedBox(height: AtchaSpace.md),
            AtchaTextField(
              key: const ValueKey('review-passphrase'),
              controller: _pass,
              label: l10n.authReviewPassphrase,
              obscureText: true,
            ),
            const SizedBox(height: AtchaSpace.md),
            AtchaButton.secondary(
              key: const ValueKey('review-continue'),
              label: l10n.authReviewContinue,
              onPressed: _busy || !_valid
                  ? null
                  : () => _reviewSignIn(
                      normalizeEmail(_email.text),
                      _pass.text,
                    ),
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
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AtchaSpace.md),
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.mdAll,
        border: Border.all(color: colors.champagne.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'DEV · local test couple (no email code)',
            style: context.type.caption.copyWith(color: colors.champagne),
          ),
          const SizedBox(height: AtchaSpace.sm),
          for (final account in DevSignIn.accounts) ...[
            AtchaButton.secondary(
              label: '${account.name} olarak gir',
              compact: true,
              onPressed: busy ? null : () => onPressed(account),
            ),
            const SizedBox(height: AtchaSpace.xs),
          ],
        ],
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AtchaSpace.xxs),
          child: Icon(
            AtchaIcons.privacy,
            size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
            color: colors.rose,
          ),
        ),
        const SizedBox(width: AtchaSpace.sm),
        Expanded(
          child: Text(
            text,
            style: context.type.footnote.copyWith(color: colors.textTertiary),
          ),
        ),
      ],
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final rule = Expanded(
      child: Container(height: AtchaSpace.hairline, color: colors.borderSubtle),
    );
    return Row(
      children: [
        rule,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.lg),
          child: Text(
            label,
            style: context.type.caption.copyWith(color: colors.textTertiary),
          ),
        ),
        rule,
      ],
    );
  }
}
