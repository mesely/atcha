import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/supabase/failure.dart';
import '../../core/supabase/supabase_providers.dart';
import '../../design/art/art.dart';
import '../../design/design.dart';
import '../guides/presentation/guide_providers.dart';
import '../home_widget/widget_sync.dart';
import '../memories/domain/memory.dart';
import '../memories/presentation/memory_providers.dart';
import '../memories/presentation/widgets/memory_cover.dart';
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
          if (ref.watch(sessionProvider).value?.isConnected ?? false) ...[
            const SizedBox(height: AtchaSpace.xl),
            const CoupleIdentitySection(),
          ],
          if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) ...[
            const SizedBox(height: AtchaSpace.xl),
            SectionHeader(
              title: Localizations.localeOf(context).languageCode == 'en'
                  ? 'Home screen widget'
                  : 'Ana ekran widget’ı',
            ),
            const SizedBox(height: AtchaSpace.md),
            SegmentedControl<String>(
              segments: [
                Segment(
                  value: 'week',
                  label: Localizations.localeOf(context).languageCode == 'en'
                      ? 'This week'
                      : 'Bu hafta',
                ),
                Segment(
                  value: 'days',
                  label: Localizations.localeOf(context).languageCode == 'en'
                      ? 'Our days'
                      : 'Gün sayımız',
                ),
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

/// "Bizim için": a nickname for the two of you and a cover photo picked
/// from your memories, shown on Biz. Shared: both of you see and can change
/// them.
class CoupleIdentitySection extends ConsumerStatefulWidget {
  const CoupleIdentitySection({super.key});

  @override
  ConsumerState<CoupleIdentitySection> createState() =>
      _CoupleIdentitySectionState();
}

class _CoupleIdentitySectionState extends ConsumerState<CoupleIdentitySection> {
  final _name = TextEditingController();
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
    final en = Localizations.localeOf(context).languageCode == 'en';
    try {
      await ref
          .read(supabaseClientProvider)
          .rpc<Object?>(
            'set_couple_identity',
            params: {'p_nickname': _name.text.trim(), 'p_cover': _cover},
          );
      ref.invalidate(coupleContextProvider);
      if (mounted) setState(() => _notice = en ? 'Saved.' : 'Kaydedildi.');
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
    final en = Localizations.localeOf(context).languageCode == 'en';
    final photos = [
      for (final m in ref.watch(memoriesProvider).value ?? const <Memory>[])
        ...m.photos,
    ].take(12).toList();
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: en ? 'For the two of us' : 'Bizim için',
          subtitle: en
              ? 'A name and a cover for Biz. You both see and can change them.'
              : 'Biz ekranı için bir isim ve kapak. İkiniz de görür, değiştirebilirsiniz.',
        ),
        const SizedBox(height: AtchaSpace.md),
        AtchaTextField(
          controller: _name,
          label: en ? 'Our nickname' : 'Takma adımız',
          hint: en ? 'e.g. The two of us' : 'Örn. Biz ikimiz',
          maxLength: 40,
        ),
        const SizedBox(height: AtchaSpace.md),
        Text(
          en
              ? 'Cover photo from your memories'
              : 'Anılarınızdan kapak fotoğrafı',
          style: context.type.subhead.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.sm),
        if (photos.isEmpty)
          Text(
            en
                ? 'Add a memory with a photo to choose a cover.'
                : 'Kapak seçmek için fotoğraflı bir anı ekleyin.',
            style: context.type.footnote.copyWith(color: colors.textTertiary),
          )
        else
          Wrap(
            spacing: AtchaSpace.sm,
            runSpacing: AtchaSpace.sm,
            children: [
              for (final p in photos)
                AtchaPressable(
                  semanticLabel: en ? 'Use as cover' : 'Kapak yap',
                  selected: _cover == p.id,
                  onPressed: () =>
                      setState(() => _cover = _cover == p.id ? null : p.id),
                  builder: (context, state) => Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      borderRadius: AtchaRadius.mdAll,
                      border: Border.all(
                        color: _cover == p.id
                            ? colors.rose
                            : colors.glassBorder,
                        width: _cover == p.id ? 3 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: MemoryCoverImage(path: p.storagePath),
                  ),
                ),
            ],
          ),
        const SizedBox(height: AtchaSpace.md),
        Align(
          alignment: Alignment.centerLeft,
          child: AtchaButton.secondary(
            label: en ? 'Save for the two of us' : 'Bizim için kaydet',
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
