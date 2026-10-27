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
      ref
        ..invalidate(relationshipPreferencesProvider)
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
    final prefs = ref.watch(relationshipPreferencesProvider);
    final packs = ref.watch(packCatalogProvider);
    if (prefs.value case final saved? when !_initialized) {
      _initialized = true;
      _stage = saved['stage'] as String?;
      _interests.addAll(((saved['interests'] as List?) ?? []).cast<String>());
    }
    return AtchaPage(
      notice: _notice,
      bottom: AtchaButton.primary(
        label: l.commonSave,
        onPressed: _busy || !_initialized ? null : _save,
      ),
      children: [
        AtchaPageTitle(
          title: l.personalizationTitle,
          lead: l.personalizationLead,
        ),
        const SizedBox(height: AtchaSpace.xl),
        const Center(child: LoveScene(LoveSpot.empty, height: 150)),
        const SizedBox(height: AtchaSpace.xl),
        if (prefs.hasError)
          ErrorState(
            message: mapError(prefs.error!).message(l),
            onRetry: () => ref.invalidate(relationshipPreferencesProvider),
          )
        else if (!_initialized)
          const AtchaSpinner()
        else ...[
          SectionHeader(
            title: l.personalizationStage,
            subtitle: l.personalizationOptional,
          ),
          const SizedBox(height: AtchaSpace.md),
          for (final choice in {
            'discovering': l.stageDiscovering,
            'established': l.stageEstablished,
            'committed': l.stageCommitted,
            'long_distance': l.stageLongDistance,
          }.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: Colors.transparent,
                borderRadius: AtchaRadius.lgAll,
                clipBehavior: Clip.antiAlias,
                child: CheckboxListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AtchaRadius.lgAll,
                  ),
                  tileColor: context.colors.glassBorder.withValues(alpha: 0.25),
                  selected: _stage == choice.key,
                  title: Text(choice.value, style: context.type.body),
                  value: _stage == choice.key,
                  onChanged: _busy
                      ? null
                      : (v) => setState(
                          () => _stage = v == true ? choice.key : null,
                        ),
                ),
              ),
            ),
          const SizedBox(height: AtchaSpace.xl),
          SectionHeader(
            title: l.personalizationTopics,
            subtitle:
                '${l.personalizationTopicsNote} '
                '${l.personalizationTopicCount(_interests.length)}',
          ),
          const SizedBox(height: AtchaSpace.md),
          if (packs.hasError)
            ErrorState(
              message: mapError(packs.error!).message(l),
              onRetry: () => ref.invalidate(packCatalogProvider),
            )
          else if (!packs.hasValue)
            const AtchaSpinner()
          else
            // Equal tiles, two across: an odd last one spans the row, so the
            // list never ends on half a row.
            BalancedGrid(
              minTileWidth: 150,
              spacing: AtchaSpace.sm,
              runSpacing: AtchaSpace.sm,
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
          const SizedBox(height: AtchaSpace.lg),
          // Say plainly what these choices do (and do not do).
          Text(
            l.personalizationEffect,
            style: context.type.footnote.copyWith(color: context.inkSecondary),
          ),
          if (ref.watch(sessionProvider).value?.isConnected ?? false) ...[
            const SizedBox(height: AtchaSpace.xl),
            const CoupleIdentitySection(),
          ],
          if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) ...[
            const SizedBox(height: AtchaSpace.xl),
            SectionHeader(title: context.l10n.personalHomeScreenWidget),
            const SizedBox(height: AtchaSpace.md),
            SegmentedControl<String>(
              segments: [
                Segment(value: 'week', label: context.l10n.personalThisWeek),
                Segment(value: 'days', label: context.l10n.personalOurDays),
              ],
              selected: ref.watch(widgetFocusProvider),
              onChanged: ref.read(widgetFocusProvider.notifier).set,
            ),
          ],
        ],
      ],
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
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: context.l10n.personalForTwoUs,
          subtitle: context.l10n.personalNameForTwoOn,
        ),
        const SizedBox(height: AtchaSpace.md),
        AtchaTextField(
          controller: _name,
          label: context.l10n.personalOurNickname,
          hint: context.l10n.personalEGTwoUs,
          maxLength: 40,
        ),
        const SizedBox(height: AtchaSpace.md),
        Align(
          alignment: Alignment.centerLeft,
          child: AtchaButton.secondary(
            label: context.l10n.personalSaveForTwoUs,
            compact: true,
            loading: _busy,
            onPressed: _busy || ctx == null ? null : _save,
          ),
        ),
        if (_notice case final n?) ...[
          const SizedBox(height: AtchaSpace.xs),
          Text(
            n,
            style: context.type.footnote.copyWith(color: colors.textSecondary),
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
    final colors = context.colors;
    return AtchaPressable(
      onPressed: onChanged == null ? null : () => onChanged!(!selected),
      selected: selected,
      selectionHaptic: true,
      semanticLabel: title,
      excludeChildSemantics: true,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.sm,
          vertical: AtchaSpace.sm,
        ),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.mdAll,
          color: selected
              ? colors.rose.withValues(alpha: 0.22)
              : context.veil(state.highlighted ? 0.1 : 0.05),
          border: Border.all(
            color: selected ? colors.rose : colors.glassBorder,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: AtchaRadius.smAll,
              child: SizedBox(width: 36, height: 36, child: TopicArt(packId)),
            ),
            const SizedBox(width: AtchaSpace.sm),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.type.subhead.copyWith(
                  color: colors.textPrimary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            if (selected) ...[
              const SizedBox(width: AtchaSpace.xs),
              Icon(
                AtchaIcons.checkFill,
                size: AtchaIcons.scaled(context, 18),
                color: colors.rose,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
