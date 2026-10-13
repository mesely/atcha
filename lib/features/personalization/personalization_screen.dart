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
        const ClipRRect(
          borderRadius: AtchaRadius.lgAll,
          child: AtchaArt(AtchaArtwork.connectedMoment),
        ),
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
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in packs.value!.packs)
                  FilterChip(
                    avatar: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: TopicArt(p.id),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    label: Text(
                      p.title.resolve(
                        Localizations.localeOf(context).languageCode,
                      ),
                    ),
                    selected: _interests.contains(p.id),
                    onSelected: _busy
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
