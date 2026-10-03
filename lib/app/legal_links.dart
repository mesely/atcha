import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../design/design.dart';
import 'env.dart';

/// The two legal pages every store asks for: the privacy policy and the
/// terms of use (EULA). Hosted on the web; the app only links them.
enum LegalPage {
  privacy,
  terms;

  Uri get uri => Uri.parse(switch (this) {
    privacy => Env.privacyPolicyUrl,
    terms => Env.termsUrl,
  });

  String label(BuildContext context) => switch (this) {
    privacy => context.l10n.legalPrivacy,
    terms => context.l10n.legalTerms,
  };

  Future<void> open() => launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// "Gizlilik Politikası · Kullanım Koşulları": two quiet links under a
/// purchase or a sign-in, each a full-size tap target.
class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key, this.alignment = WrapAlignment.center});

  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final style = context.type.footnote.copyWith(
      color: context.inkSecondary,
      decoration: TextDecoration.underline,
      decorationColor: context.inkSecondary.withValues(alpha: 0.5),
    );
    Widget link(LegalPage page) => AtchaPressable(
      onPressed: page.open,
      semanticLabel: page.label(context),
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.smAll,
      builder: (context, state) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.sm),
        child: Center(
          widthFactor: 1,
          child: Text(page.label(context), style: style),
        ),
      ),
    );
    return Wrap(
      alignment: alignment,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        link(LegalPage.privacy),
        ExcludeSemantics(
          child: Text(
            '·',
            style: style.copyWith(decoration: TextDecoration.none),
          ),
        ),
        link(LegalPage.terms),
      ],
    );
  }
}
