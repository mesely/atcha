import 'package:flutter/foundation.dart';

bool _registered = false;

/// Adds the art libraries' licenses to Flutter's license registry, so they
/// appear on the in-app licenses page. Safe to call more than once.
///
/// The original two-circle illustrations are project-owned and need no
/// entry. Sources and per-file attribution: `docs/assets.md`.
void registerArtLicenses() {
  if (_registered) return;
  _registered = true;
  LicenseRegistry.addLicense(() async* {
    yield const LicenseEntryWithLineBreaks([
      'Fluent Emoji (Microsoft)',
    ], fluentEmojiLicense);
    yield const LicenseEntryWithLineBreaks([
      'Noto Emoji Animation (Google)',
    ], notoEmojiAnimationAttribution);
  });
}

/// The 3D objects in `assets/art/objects/`.
const fluentEmojiLicense = '''
3D objects in Atcha HS come from Fluent Emoji by Microsoft
(https://github.com/microsoft/fluentui-emoji). Two of them (green_flag,
check_mark) are recolored versions of the triangular flag and check mark.

MIT License

Copyright (c) Microsoft Corporation.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE''';

/// The animated emoji in `assets/art/lottie/`.
const notoEmojiAnimationAttribution = '''
Animated emoji: Noto Emoji Animation by Google
(https://googlefonts.github.io/noto-emoji-animation/), licensed under
Creative Commons Attribution 4.0 International (CC BY 4.0,
https://creativecommons.org/licenses/by/4.0/). The animation files are used
unmodified.

Used: red heart, sparkles, party popper, smiling face with hearts, face with
open mouth, thinking face, speech balloon, clapping hands, fire, hugging face,
hourglass not done, raising hands, love letter, glowing star.''';
