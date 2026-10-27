import 'package:flutter/material.dart';

import '../../app/legal_links.dart';
import '../../design/design.dart';

/// "Gizlilik Politikası · Kullanım Koşulları" in the board's quiet link
/// style (dashed underline), each a full-size tap target. [onPaper] sets them
/// in the ink of a paper or a sheet instead of the canvas ivory.
class AtLegalLinks extends StatelessWidget {
  const AtLegalLinks({super.key, this.onPaper = false});

  final bool onPaper;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final color = onPaper ? at.ink3 : at.ivory3;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        AtLink(
          LegalPage.privacy.label(context),
          onPressed: LegalPage.privacy.open,
          onPaper: onPaper,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: ExcludeSemantics(
            child: Text('·', style: AtType.link.copyWith(color: color)),
          ),
        ),
        AtLink(
          LegalPage.terms.label(context),
          onPressed: LegalPage.terms.open,
          onPaper: onPaper,
        ),
      ],
    );
  }
}
