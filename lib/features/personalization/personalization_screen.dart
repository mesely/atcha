import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/supabase/failure.dart';
import '../../core/supabase/supabase_providers.dart';
import '../../design/art/art.dart';
import '../../design/design.dart';
import '../guides/presentation/guide_providers.dart';
import '../play/presentation/hub/theme_providers.dart';
import '../session/presentation/session_controller.dart';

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
        ..invalidate(guideCatalogProvider);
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
            'building': l.stageBuilding,
            'established': l.stageEstablished,
            'transition': l.stageTransition,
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
            subtitle: l.personalizationTopicsNote,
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
        ],
      ],
    );
  }
}
