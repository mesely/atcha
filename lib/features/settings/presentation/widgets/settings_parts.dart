import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme_choice.dart';
import '../../../../design/design.dart';

/// An eyebrow heading and the rows under it (the board's Ayarlar group:
/// `margin: 22px 0 2px`).
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({
    super.key,
    required this.title,
    required this.children,
    this.top = 22,
  });

  final String title;
  final List<Widget> children;
  final double top;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(top: top, bottom: 2),
          child: Semantics(header: true, child: AtEyebrow(title)),
        ),
        ...children,
      ],
    );
  }
}

/// A row of the settings list: the board's `item` (a round tile in the
/// section's hue, the title, a quiet value and a chevron).
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.title,
    required this.icon,
    required this.hue,
    this.value,
    this.sub,
    this.trailing,
    this.onPressed,
  });

  final String title;
  final String icon;
  final AtHue hue;
  final String? value;
  final String? sub;
  final Widget? trailing;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => AtRow(
    title: title,
    icon: icon,
    hue: hue,
    value: value,
    sub: sub,
    trailing: trailing,
    settings: true,
    onPressed: onPressed,
  );
}

/// "Görünüm": the two themes side by side, each previewed in its own
/// colours (its canvas, a slip of paper, its main button), the chosen one
/// ringed. A device choice; the partner keeps theirs.
class ThemeChoice extends ConsumerWidget {
  const ThemeChoice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final at = context.at;
    final chosen = ref.watch(themeChoiceProvider);
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, v) in AtchaThemeVariant.values.indexed) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(
                  child: _ThemeSwatch(
                    sunny: v == AtchaThemeVariant.yellow,
                    title: switch (v) {
                      AtchaThemeVariant.red => l10n.settingsThemeRed,
                      AtchaThemeVariant.yellow => l10n.settingsThemeYellow,
                    },
                    detail: switch (v) {
                      AtchaThemeVariant.red => l10n.settingsThemeRedDetail,
                      AtchaThemeVariant.yellow =>
                        l10n.settingsThemeYellowDetail,
                    },
                    selected: v == chosen,
                    onPressed: () =>
                        ref.read(themeChoiceProvider.notifier).choose(v),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n.settingsThemeNote,
            style: AtType.cap.copyWith(color: at.ivory3),
          ),
        ],
      ),
    );
  }
}

class _ThemeSwatch extends StatelessWidget {
  const _ThemeSwatch({
    required this.sunny,
    required this.title,
    required this.detail,
    required this.selected,
    required this.onPressed,
  });

  final bool sunny;
  final String title;
  final String detail;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final here = context.at;
    // The preview is painted in the swatch's own tokens.
    final t = sunny ? AtColors.sunny : AtColors.dark;
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: '$title. $detail',
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(18),
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.base,
        curve: context.motion.curve,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? here.ivory : here.ivory.withValues(alpha: .16),
            width: selected ? 1.8 : 1.2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1.45,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [t.wine2, t.wine0],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _dot(t.hue(AtHue.nar).ink),
                        const SizedBox(width: 4),
                        _dot(t.hue(AtHue.saffron).ink),
                        const Spacer(),
                        if (selected)
                          AtIcon(AtIcons.check, size: 16, color: t.ivory),
                      ],
                    ),
                    const Spacer(),
                    // A slip of paper and the main button.
                    Container(
                      height: 16,
                      decoration: BoxDecoration(
                        color: t.paper,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 6),
                    FractionallySizedBox(
                      widthFactor: .62,
                      child: Container(
                        height: 10,
                        decoration: BoxDecoration(
                          color: t.ink,
                          borderRadius: BorderRadius.circular(5),
                          border: sunny
                              ? null
                              : Border.all(
                                  color: t.ivory.withValues(alpha: .2),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 8, 6, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AtType.rowTitle.copyWith(color: here.ivory),
                  ),
                  Text(detail, style: AtType.cap.copyWith(color: here.ivory2)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(Color c) => Container(
    width: 12,
    height: 12,
    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
  );
}
