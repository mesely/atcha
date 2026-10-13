import 'package:flutter/foundation.dart';

/// What a safety line is for; the screen words it in the reader's language.
enum HelplineKind {
  /// Emergency services: life at risk or violence happening now.
  emergency,

  /// Police, where it is a separate number from general emergencies.
  police,

  /// A free, confidential line for domestic or gender-based violence.
  domesticViolence,

  /// Turkey's social support line (ALO 183).
  socialSupport,

  /// Turkey's KADES app: not a number to dial.
  app,
}

/// One line the safety screen can offer. [name] is the line's own name in its
/// country (kept as people there know it); [number] is dialled as written.
@immutable
class Helpline {
  const Helpline(this.kind, this.name, [this.number]);

  final HelplineKind kind;
  final String name;

  /// Null for an app or a service that is not reached by phone.
  final String? number;
}

/// Lines per country (ISO 3166-1 alpha-2). Only lines whose numbers we are
/// confident of; a country without an entry gets general guidance, never a
/// guessed number. Reviewed for 1.0.7 — see docs/ENGINEERING.md (Safety
/// lines) before adding a country; numbers should be re-checked before each
/// store release.
const helplinesByCountry = <String, List<Helpline>>{
  'TR': [
    Helpline(HelplineKind.emergency, '112', '112'),
    Helpline(HelplineKind.socialSupport, 'ALO 183', '183'),
    Helpline(HelplineKind.app, 'KADES'),
  ],
  'US': [
    Helpline(HelplineKind.emergency, '911', '911'),
    Helpline(
      HelplineKind.domesticViolence,
      'National Domestic Violence Hotline',
      '18007997233',
    ),
  ],
  'GB': [
    Helpline(HelplineKind.emergency, '999', '999'),
    Helpline(
      HelplineKind.domesticViolence,
      'National Domestic Abuse Helpline',
      '08082000247',
    ),
  ],
  'DE': [
    Helpline(HelplineKind.emergency, '112', '112'),
    Helpline(HelplineKind.police, '110', '110'),
    Helpline(
      HelplineKind.domesticViolence,
      'Hilfetelefon Gewalt gegen Frauen',
      '116016',
    ),
  ],
  'AT': [
    Helpline(HelplineKind.emergency, '112', '112'),
    Helpline(HelplineKind.police, '133', '133'),
    Helpline(HelplineKind.domesticViolence, 'Frauenhelpline', '0800222555'),
  ],
  'FR': [
    Helpline(HelplineKind.emergency, '112', '112'),
    Helpline(HelplineKind.police, '17', '17'),
    Helpline(
      HelplineKind.domesticViolence,
      '3919 Violences Femmes Info',
      '3919',
    ),
  ],
  'ES': [
    Helpline(HelplineKind.emergency, '112', '112'),
    Helpline(HelplineKind.domesticViolence, '016', '016'),
  ],
  'AR': [
    Helpline(HelplineKind.emergency, '911', '911'),
    Helpline(HelplineKind.domesticViolence, 'Línea 144', '144'),
  ],
  'CO': [
    Helpline(HelplineKind.emergency, '123', '123'),
    Helpline(HelplineKind.domesticViolence, 'Línea 155', '155'),
  ],
  'BR': [
    Helpline(HelplineKind.police, '190', '190'),
    Helpline(HelplineKind.domesticViolence, 'Ligue 180', '180'),
  ],
  'UA': [
    Helpline(HelplineKind.emergency, '112', '112'),
    Helpline(HelplineKind.police, '102', '102'),
    Helpline(
      HelplineKind.domesticViolence,
      'Національна гаряча лінія',
      '116123',
    ),
  ],
  'MX': [Helpline(HelplineKind.emergency, '911', '911')],
  'CA': [Helpline(HelplineKind.emergency, '911', '911')],
  'PT': [Helpline(HelplineKind.emergency, '112', '112')],
};

/// The lines for a phone set to [country] (may be null). Without a region,
/// a Turkish-language phone is taken to be in Turkey (as before 1.0.7); any
/// other unknown region gets no numbers, only general guidance.
List<Helpline> helplinesFor(String? country, String language) {
  final region = country?.toUpperCase();
  if (region != null && region.isNotEmpty) {
    return helplinesByCountry[region] ?? const [];
  }
  return language.split(RegExp('[-_]')).first == 'tr'
      ? helplinesByCountry['TR']!
      : const [];
}
