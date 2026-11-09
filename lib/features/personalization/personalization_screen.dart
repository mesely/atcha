import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/supabase/failure.dart';
import '../../core/supabase/supabase_providers.dart';
import '../../design/art/art.dart';
import '../../design/design.dart';
import '../guides/presentation/guide_providers.dart';
import '../home_widget/widget_sync.dart';
import '../play/presentation/hub/theme_providers.dart';
import '../session/presentation/session_controller.dart';
import 'couple_context.dart';

final relationshipPreferencesProvider = FutureProvider<Map<String, dynamic>>((
  ref,
) async {
  final user = ref.watch(sessionProvider).value?.userId;
  if (user == null) return {};
  return await ref
          .watch(supabaseClientProvider)
          .from('relationship_preferences')
          .select('stage,interests')
          .eq('user_id', user)
          .maybeSingle() ??
      {};
});

/// "Ayrı evlerde yaşıyoruz" (Neşter III): tonight's ideas then work for two
/// homes. False on an older server, which does not know it.
final livesApartProvider = FutureProvider<bool>((ref) async {
  final user = ref.watch(sessionProvider).value?.userId;
  if (user == null) return false;
  try {
    final row = await ref
        .watch(supabaseClientProvider)
        .from('relationship_preferences')
        .select('lives_apart')
        .eq('user_id', user)
        .maybeSingle();
    return row?['lives_apart'] == true;
  } on Object {
    return false;
  }
});

/// Optional private choices; the shared server selector combines both people.
class PersonalizationScreen extends ConsumerStatefulWidget {
  const PersonalizationScreen({super.key});
  @override
  ConsumerState<PersonalizationScreen> createState() =>
      _PersonalizationScreenState();
}

class _PersonalizationScreenState extends ConsumerState<PersonalizationScreen> {
  bool _initialized = false;
  bool _busy = false;
  String? _stage;
  bool _apart = false;
  bool _apartRead = false;
  final _interests = <String>{};
  String? _notice;
  Future<void> _save() async {
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await ref
          .read(supabaseClientProvider)
          .rpc(
            'save_relationship_preferences',
            params: {'p_stage': _stage, 'p_interests': _interests.toList()},
          );
      try {
        await ref
            .read(supabaseClientProvider)
            .rpc('set_lives_apart', params: {'p_apart': _apart});
      } on Object {
        // An older server does not know two homes yet; the rest is saved.
      }
      ref
        ..invalidate(relationshipPreferencesProvider)
        ..invalidate(livesApartProvider)
        ..invalidate(packCatalogProvider)
        ..invalidate(guideCatalogProvider)
        ..invalidate(coupleContextProvider);
      if (mounted) setState(() => _notice = context.l10n.personalizationSaved);
    } catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final at = context.at;
    final prefs = ref.watch(relationshipPreferencesProvider);
    if (ref.watch(livesApartProvider).value case final apart?
        when !_apartRead) {
      _apartRead = true;
      _apart = apart;
    }
    final packs = ref.watch(packCatalogProvider);
    if (prefs.value case final saved? when !_initialized) {
      _initialized = true;
      _stage = saved['stage'] as String?;
      _interests.addAll(((saved['interests'] as List?) ?? []).cast<String>());
    }
    // The pair beside the lead steps aside at large text.
    final largeText = MediaQuery.textScalerOf(context).scale(10) > 14;
    final stages = <(String, String, String, AtHue)>[
      ('discovering', l.stageDiscovering, AtIcons.sprout, AtHue.sage),
      ('established', l.stageEstablished, AtIcons.home, AtHue.kraft),
      ('committed', l.stageCommitted, AtIcons.heart, AtHue.nar),
      ('long_distance', l.stageLongDistance, AtIcons.map, AtHue.cini),
    ];
    return AtPage(
      notice: _notice,
      title: l.personalizationTitle,
      bottom: AtButton(
        label: l.commonSave,
        onPressed: _busy || !_initialized ? null : _save,
      ),
      children: [
        AtPaper(
          padding: const EdgeInsets.fromLTRB(22, 18, 18, 18),
          tapes: const [AtTapeSpec(AtHue.kraft, right: 30, tilt: 4)],
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l.personalizationLead,
                  style: AtType.lead.copyWith(
                    fontSize: 17,
                    height: 23 / 17,
                    color: at.ink,
                  ),
                ),
              ),
              if (!largeText) ...[
                const SizedBox(width: 10),
                Image.asset(
                  AtchaLove.gaze.asset,
                  height: 96,
                  excludeFromSemantics: true,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 28),
        if (prefs.hasError)
          ErrorState(
            message: mapError(prefs.error!).message(l),
            onRetry: () => ref.invalidate(relationshipPreferencesProvider),
          )
        else if (!_initialized)
          const Center(child: AtchaSpinner())
        else ...[
          Semantics(header: true, child: AtEyebrow(l.personalizationStage)),
          const SizedBox(height: 4),
          Text(
            l.personalizationOptional,
            style: AtType.cap.copyWith(color: at.ivory2),
          ),
          const SizedBox(height: 4),
          for (final (key, label, icon, hue) in stages)
            _ChoiceRow(
              title: label,
              icon: icon,
              hue: hue,
              selected: _stage == key,
              onChanged: _busy
                  ? null
                  : () => setState(() => _stage = _stage == key ? null : key),
            ),
          // Not a stage: an engaged couple can live apart too.
          if (_stage != 'long_distance')
            _ChoiceRow(
              key: const ValueKey('personalization-apart'),
              title: l.stageLivesApart,
              icon: AtIcons.home,
              hue: AtHue.saffron,
              selected: _apart,
              onChanged: _busy ? null : () => setState(() => _apart = !_apart),
            ),
          const SizedBox(height: 28),
          Semantics(header: true, child: AtEyebrow(l.personalizationTopics)),
          const SizedBox(height: 4),
          Text(
            '${l.personalizationTopicsNote} '
            '${l.personalizationTopicCount(_interests.length)}',
            style: AtType.cap.copyWith(color: at.ivory2),
          ),
          const SizedBox(height: 14),
          if (packs.hasError)
            ErrorState(
              message: mapError(packs.error!).message(l),
              onRetry: () => ref.invalidate(packCatalogProvider),
            )
          else if (!packs.hasValue)
            const Center(child: AtchaSpinner())
          else
            // Equal tiles, two across: an odd last one spans the row, so the
            // list never ends on half a row.
            BalancedGrid(
              minTileWidth: 150,
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final p in packs.value!.packs)
                  _InterestTile(
                    key: ValueKey('interest-${p.id}'),
                    packId: p.id,
                    title: p.title.resolve(
                      Localizations.localeOf(context).languageCode,
                    ),
                    selected: _interests.contains(p.id),
                    onChanged: _busy
                        ? null
                        : (v) => setState(() {
                            if (!v) {
                              _interests.remove(p.id);
                            } else if (_interests.length < 6) {
                              _interests.add(p.id);
                            }
                          }),
                  ),
              ],
            ),
          const SizedBox(height: 18),
          // Say plainly what these choices do (and do not do).
          Text(
            l.personalizationEffect,
            style: AtType.cap.copyWith(color: at.ivory3),
          ),
          if (ref.watch(sessionProvider).value?.isConnected ?? false) ...[
            const SizedBox(height: 28),
            const CoupleIdentitySection(),
          ],
          if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) ...[
            const SizedBox(height: 28),
            Semantics(
              header: true,
              child: AtEyebrow(context.l10n.personalHomeScreenWidget),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (value, label) in [
                  ('week', context.l10n.personalThisWeek),
                  ('days', context.l10n.personalOurDays),
                ])
                  AtChip(
                    label,
                    on: ref.watch(widgetFocusProvider) == value,
                    hue: AtHue.kraft,
                    onPressed: () =>
                        ref.read(widgetFocusProvider.notifier).set(value),
                  ),
              ],
            ),
          ],
        ],
      ],
    );
  }
}

/// A stage you can choose: the board's row with its round tile, and a check
/// in the section's hue when it is yours. Choosing it again lets it go.
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    super.key,
    required this.title,
    required this.icon,
    required this.hue,
    required this.selected,
    required this.onChanged,
  });

  final String title;
  final String icon;
  final AtHue hue;
  final bool selected;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AtchaPressable(
      onPressed: onChanged,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: title,
      excludeChildSemantics: true,
      scaleOnPress: false,
      builder: (context, state) => AtRow(
        title: title,
        icon: icon,
        hue: hue,
        trailing: SizedBox(
          width: 22,
          child: selected
              ? AtIcon(AtIcons.check, size: 22, color: at.hue(hue).deep)
              : null,
        ),
      ),
    );
  }
}

/// "Bizim için": a nickname for the two of you, shown on Biz. Shared: both
/// of you see and can change it.
class CoupleIdentitySection extends ConsumerStatefulWidget {
  const CoupleIdentitySection({super.key});

  @override
  ConsumerState<CoupleIdentitySection> createState() =>
      _CoupleIdentitySectionState();
}

class _CoupleIdentitySectionState extends ConsumerState<CoupleIdentitySection> {
  final _name = TextEditingController();
  // The cover photo feature is gone (1.0.5); an earlier choice is kept
  // as it was, never cleared by saving the name.
  String? _cover;
  bool _seeded = false;
  bool _busy = false;
  String? _notice;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await ref
          .read(supabaseClientProvider)
          .rpc<Object?>(
            'set_couple_identity',
            params: {'p_nickname': _name.text.trim(), 'p_cover': _cover},
          );
      ref.invalidate(coupleContextProvider);
      if (mounted) setState(() => _notice = context.l10n.personalSaved);
    } catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctx = ref.watch(coupleContextProvider).value;
    if (ctx != null && !_seeded) {
      _seeded = true;
      _name.text = ctx.nickname ?? '';
      _cover = ctx.coverMedia;
    }
    final at = context.at;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: AtEyebrow(context.l10n.personalForTwoUs),
        ),
        const SizedBox(height: 4),
        Text(
          context.l10n.personalNameForTwoOn,
          style: AtType.cap.copyWith(color: at.ivory2),
        ),
        const SizedBox(height: 14),
        AtField(
          controller: _name,
          hint: context.l10n.personalEGTwoUs,
          semanticLabel: context.l10n.personalOurNickname,
          onPaper: false,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerLeft,
          child: AtButton(
            label: context.l10n.personalSaveForTwoUs,
            kind: AtButtonKind.canvas,
            small: true,
            expand: false,
            onPressed: _busy || ctx == null ? null : _save,
          ),
        ),
        if (_notice case final n?) ...[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(n, style: AtType.cap.copyWith(color: at.ivory2)),
          ),
        ],
      ],
    );
  }
}

/// One topic to mark as an interest: its picture, its name and a check when
/// it is chosen. Rounded rectangle (a thing you pick), a 48 pt target.
class _InterestTile extends StatelessWidget {
  const _InterestTile({
    super.key,
    required this.packId,
    required this.title,
    required this.selected,
    required this.onChanged,
  });

  final String packId;
  final String title;
  final bool selected;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(AtHue.rose);
    return AtchaPressable(
      onPressed: onChanged == null ? null : () => onChanged!(!selected),
      selected: selected,
      selectionHaptic: true,
      semanticLabel: title,
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(16),
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: selected
              ? tone.felt
              : at.ivory.withValues(alpha: state.highlighted ? .1 : .06),
          border: Border.all(
            color: selected ? tone.deep : at.ivory.withValues(alpha: .14),
            width: selected ? 1.6 : 1.2,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(width: 36, height: 36, child: TopicArt(packId)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AtType.small.copyWith(
                  color: at.ivory,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              AtIcon(AtIcons.check, size: 20, color: tone.deep),
            ],
          ],
        ),
      ),
    );
  }
}
