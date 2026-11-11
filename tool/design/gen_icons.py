"""Generates lib/design/icons.dart from one vocabulary table.

Usage: python3 tool/design/gen_icons.py lib/design/icons.dart && dart format lib/design/icons.dart
Reads forui_phosphor from the pub cache to check every glyph exists.
"""
import glob
import os
import sys

_cache = os.environ.get('PUB_CACHE', os.path.expanduser('~/.pub-cache'))
_pkg = sorted(glob.glob(f'{_cache}/hosted/pub.dev/forui_phosphor-*'))[-1]
DUO = open(f'{_pkg}/lib/src/duotone.g.dart').read()
REG = open(f'{_pkg}/lib/src/regular.g.dart').read()

# (section, [(name, phosphor, doc)])
V = [
    ('Navigation', [
        ('today', 'sunDim', 'Bugün.'),
        ('play', 'puzzlePiece', 'Oyna: a puzzle piece. Games here are about two people fitting together, not chance (dice) or competition (gamepad).'),
        ('explore', 'compass', 'Keşfet: optional depth (quizzes, games, topics, guides, date ideas).'),
        ('discuss', 'chatsCircle', 'Konuş: what you answered together and the conversations on it.'),
        ('timeline', 'image', 'Anılar: photos and memories on a timeline.'),
        ('us', 'intersect', 'Biz: two overlapping circles, the brand motif.'),
    ]),
    ('Reactions', [
        ('heart', 'heart', None),
        ('meToo', 'hand', None),
        ('didntKnow', 'lightbulb', None),
        ('letsTalk', 'chatsCircle', None),
        ('reactions', 'smiley', 'The reactions entry point.'),
    ]),
    ('Status', [
        ('sending', 'circleNotch', None),
        ('sent', 'check', None),
        ('waiting', 'clock', None),
        ('failed', 'warningCircle', None),
        ('offline', 'cloudSlash', None),
        ('success', 'checkCircle', None),
        ('warning', 'warning', None),
        ('info', 'info', None),
    ]),
    ('Actions and affordances', [
        ('close', 'x', None),
        ('back', 'caretLeft', None),
        ('forward', 'arrowRight', None),
        ('chevron', 'caretRight', 'Disclosure: a row that opens something.'),
        ('expand', 'caretDown', None),
        ('add', 'plus', None),
        ('remove', 'minus', None),
        ('more', 'dotsThree', None),
        ('moreVertical', 'dotsThreeVertical', None),
        ('retry', 'arrowClockwise', None),
        ('settings', 'gearSix', None),
        ('search', 'magnifyingGlass', None),
        ('filter', 'slidersHorizontal', None),
        ('calendar', 'calendarBlank', None),
        ('lock', 'lock', None),
        ('unlock', 'lockOpen', None),
        ('hidden', 'eyeSlash', None),
        ('visible', 'eye', None),
        ('image', 'image', None),
        ('imageMissing', 'imageBroken', None),
        ('check', 'check', None),
        ('copy', 'copy', None),
        ('share', 'export', 'The platform-neutral "send out" glyph (box with an arrow).'),
        ('link', 'link', None),
        ('location', 'mapPin', None),
        ('edit', 'pencilSimple', None),
        ('delete', 'trash', None),
        ('mail', 'envelopeSimple', None),
        ('send', 'paperPlaneTilt', None),
        ('external', 'arrowUpRight', 'Opens outside the app.'),
        ('shuffle', 'shuffle', None),
    ]),
    ('Keeping, memories, dates', [
        ('save', 'bookmarkSimple', 'Unsaved; [saved] (or `fillOf(save)`) once kept.'),
        ('bookmark', 'bookmarkSimple', None),
        ('addPhoto', 'imageSquare', None),
        ('gallery', 'images', None),
        ('camera', 'camera', None),
        ('anniversary', 'calendarHeart', None),
        ('addDate', 'calendarPlus', None),
        ('dateDone', 'calendarCheck', None),
        ('countdown', 'hourglassMedium', None),
        ('timer', 'timer', None),
        ('pause', 'pause', 'Pause a running timer.'),
        ('birthday', 'cake', None),
        ('gift', 'gift', None),
        ('quote', 'quotes', 'Pull-quotes and saved answers.'),
    ]),
    ('Play: surfaces and families', [
        ('games', 'puzzlePiece', 'A game (same glyph as the tab).'),
        ('themes', 'cardsThree', 'Themes: packs of questions, a fanned deck.'),
        ('guides', 'compass', 'Guided conversations.'),
        ('insights', 'lightbulbFilament', 'Insights about the two of you.'),
        ('dateIdeas', 'mapTrifold', None),
        ('predict', 'target', 'Family: predict your partner.'),
        ('whoMore', 'handPointing', 'Family: who is more likely.'),
        ('wouldYouRather', 'signpost', 'Family: would you rather.'),
        ('thisOrThat', 'arrowsLeftRight', 'Family: this or that.'),
        ('whatWouldYouDo', 'chatTeardropText', 'Family: what would you do.'),
        ('redGreen', 'flag', 'Family: red flag / green flag.'),
        ('guess', 'question', 'Family: guess.'),
        ('agree', 'thumbsUp', None),
        ('differ', 'thumbsDown', None),
        ('trophy', 'trophy', None),
    ]),
    ('Celebration and premium', [
        ('sparkle', 'sparkle', 'Magic and celebration. Not "AI".'),
        ('confetti', 'confetti', None),
        ('crown', 'crownSimple', None),
        ('star', 'star', None),
        ('infinity', 'infinity', None),
        ('handHeart', 'handHeart', None),
    ]),
    ('Talk', [
        ('chat', 'chatCircle', None),
        ('talk', 'chatsCircle', None),
        ('letter', 'envelopeOpen', None),
        ('microphone', 'microphone', None),
    ]),
    ('Account and settings', [
        ('notifications', 'bell', None),
        ('notificationsOff', 'bellSlash', None),
        ('premium', 'crownSimple', None),
        ('export', 'downloadSimple', 'Data export (download).'),
        ('signOut', 'signOut', None),
        ('unlink', 'linkBreak', None),
        ('deleteAccount', 'userMinus', None),
        ('profile', 'userCircle', None),
        ('privacy', 'shieldCheck', None),
        ('flirty', 'flame', None),
        ('restore', 'arrowCounterClockwise', None),
        ('home', 'house', None),
        ('moon', 'moon', None),
    ]),
    ('Moods and things (date ideas, art captions)', [
        ('coffee', 'coffee', None),
        ('wine', 'wine', None),
        ('film', 'filmSlate', None),
        ('music', 'musicNotes', None),
        ('walk', 'personSimpleHike', None),
        ('sunset', 'sunHorizon', None),
    ]),
    ('Date idea facets and guide steps', [
        ('outdoors', 'tree', 'Dışarıda.'),
        ('free', 'gift', 'Ücretsiz.'),
        ('lowBudget', 'coins', None),
        ('midBudget', 'wallet', None),
        ('food', 'forkKnife', None),
        ('culture', 'maskHappy', None),
        ('longDistance', 'globeHemisphereWest', None),
        ('spontaneous', 'lightning', None),
        ('fun', 'smiley', None),
        ('stepRead', 'bookOpenText', 'A guide step to read.'),
        ('stepTogether', 'usersThree', 'A guide step to do together.'),
        ('stepAnswer', 'notePencil', 'A guide step answered privately.'),
        ('ask', 'chatCircleDots', 'Kendi sorunu sor.'),
        ('steps', 'stack', None),
    ]),
    ('Ateş Yolu board squares', [
        ('boardFlame', 'fire', None),
        ('boardKiss', 'heartStraight', None),
        ('boardHand', 'handHeart', None),
        ('boardEye', 'eye', None),
        ('boardWine', 'wine', None),
        ('boardDice', 'diceFive', None),
        ('boardSwap', 'arrowsLeftRight', None),
        ('boardBack', 'arrowArcLeft', None),
        ('boardForward', 'arrowArcRight', None),
        ('boardAgain', 'arrowClockwise', None),
        ('boardCards', 'cards', None),
        ('boardRest', 'coffee', None),
        ('boardLock', 'lock', None),
        ('boardMusic', 'musicNotes', None),
        ('boardFeather', 'feather', None),
        ('boardCrown', 'crown', None),
        ('boardSparkle', 'sparkle', None),
    ]),
]

out = []
w = out.append
w("// GENERATED by tool/design/gen_icons.py from one vocabulary table. Edit the")
w("// table there, not this file.")
w("import 'package:flutter/widgets.dart';")
w("import 'package:forui_phosphor/forui_phosphor.dart';")
w("")
w("/// Duotone glyph data: a translucent background layer under a foreground.")
w("typedef AtchaDuotoneData = FPhosphorDuotoneIconData;")
w("")
w("/// The icon vocabulary: Phosphor, one family, three styles.")
w("///")
w("/// - **Regular** (these constants) for UI.")
w("/// - **Fill** for selected and active states: [fillOf], or `<name>Fill`")
w("///   for the most used ones (a selected tab, a saved item, a reaction).")
w("/// - **Duotone** for feature tiles and empty-state badges: [duotoneOf], or")
w("///   draw it with `AtchaIcon(icon, variant: AtchaIconVariant.duotone)`.")
w("///")
w("/// One place decides the glyph for each meaning; features never import")
w("/// Phosphor directly.")
w("abstract final class AtchaIcons {")
w("  /// Standard UI size, beside 16 px body text.")
w("  static const double size = 22;")
w("  static const double sizeSmall = 16;")
w("  static const double sizeLarge = 28;")
w("")
w("  /// Feature tiles and empty-state badges.")
w("  static const double sizeFeature = 36;")
w("")
w("  /// Icons beside text grow with it, but slower: up to this factor.")
w("  static const double maxScale = 1.5;")
w("")
w("  /// [base] scaled with the user's text size (clamped to [maxScale]), for")
w("  /// icons that sit next to a label.")
w("  static double scaled(BuildContext context, double base) =>")
w("      MediaQuery.textScalerOf(context)")
w("          .clamp(maxScaleFactor: maxScale)")
w("          .scale(base);")
names = []
for section, items in V:
    w("")
    w(f"  // {section}.")
    for name, ph, doc in items:
        assert f'static const {ph} = ' in REG, ph
        if doc:
            w(f"")
            w(f"  /// {doc}")
        w(f"  static const IconData {name} = FPhosphorIcons.{ph};")
        names.append((name, ph))
        if name == 'moon':
            w("")
            w("  // Sign-in providers (their marks, filled).")
            w("  static const IconData apple = FPhosphorFillIcons.appleLogo;")
            w("  static const IconData google = FPhosphorFillIcons.googleLogo;")

w("")
w("  // Fill: selected and active states.")
for name in ['today', 'play', 'explore', 'discuss', 'timeline', 'us', 'heart', 'meToo', 'didntKnow', 'letsTalk', 'save', 'bookmark', 'star', 'lock', 'notifications', 'sparkle', 'crown', 'check', 'success']:
    ph = dict(names)[name]
    w(f"  static const IconData {name}Fill = FPhosphorFillIcons.{ph};")
w("")
w("  /// Saved: the filled bookmark.")
w("  static const IconData saved = FPhosphorFillIcons.bookmarkSimple;")

w("")
w("  static const List<(IconData, IconData, AtchaDuotoneData?)> _glyphs = [")
seen = set()
for name, ph in names:
    if ph in seen:
        continue
    seen.add(ph)
    duo = f'FPhosphorDuotoneIcons.{ph}' if f'static const {ph} = ' in DUO else 'null'
    w(f"    (FPhosphorIcons.{ph}, FPhosphorFillIcons.{ph}, {duo}),")
w("  ];")
w("")
w("  /// The fill variant of a vocabulary icon (itself when it has none or is")
w("  /// already filled).")
w("  static IconData fillOf(IconData icon) {")
w("    for (final (regular, fill, _) in _glyphs) {")
w("      if (regular == icon) return fill;")
w("    }")
w("    return icon;")
w("  }")
w("")
w("  /// The duotone variant of a vocabulary icon, or null.")
w("  static AtchaDuotoneData? duotoneOf(IconData icon) {")
w("    for (final (regular, fill, duo) in _glyphs) {")
w("      if (regular == icon || fill == icon) return duo;")
w("    }")
w("    return null;")
w("  }")
w("}")
open(sys.argv[1], 'w').write('\n'.join(out) + '\n')
print(len(names), 'icons')
