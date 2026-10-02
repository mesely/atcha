import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

bool _registered = false;

/// Adds the bundled fonts' SIL Open Font License texts to the app's
/// licenses page (`showLicensePage`). Idempotent; the texts are read only
/// when the page asks for them.
void registerAtchaFontLicenses() {
  if (_registered) return;
  _registered = true;
  LicenseRegistry.addLicense(() async* {
    for (final (packages, asset) in const [
      (['Inter'], 'assets/fonts/OFL-Inter.txt'),
      (['Fraunces'], 'assets/fonts/OFL-Fraunces.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks(
        packages,
        await rootBundle.loadString(asset),
      );
    }
  });
}
