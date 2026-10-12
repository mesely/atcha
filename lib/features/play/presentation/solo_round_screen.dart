import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../discuss/domain/discussion.dart';
import '../../discuss/presentation/widgets/discussion_result.dart'
    show resultInsight;
import '../../question/domain/activity_item.dart';
import '../../question/domain/answer_rules.dart';
import '../../question/presentation/widgets/answer_composer.dart';
import '../../session/presentation/session_controller.dart';
import 'play_format.dart';

String _t(BuildContext c, String tr, String en) =>
    Localizations.localeOf(c).languageCode == 'en' ? en : tr;

/// Families that work on one phone: both answer for themselves.
const soloFamilies = [
  'this_or_that',
  'kac_kalp',
  'hizli_tur',
  'predict',
  'sirala',
  'who_more',
];

/// A round for two on one phone, before you link: the first person answers
/// and hands the phone over without seeing anything of theirs; the second
/// answers; then both are opened together. Kept, and shown in Geçmiş.
class SoloRoundScreen extends ConsumerStatefulWidget {
  const SoloRoundScreen({super.key, required this.gameTypeId});

  final String gameTypeId;

  @override
  ConsumerState<SoloRoundScreen> createState() => _SoloRoundScreenState();
}

enum _Step { names, first, handoff, second, reveal }

class _SoloRoundScreenState extends ConsumerState<SoloRoundScreen> {
  final _nameA = TextEditingController();
  final _nameB = TextEditingController();
  final _text = TextEditingController();
  List<ActivityItem>? _items;
  LocalizedText? _title;
  String? _error;
  _Step _step = _Step.names;
  int _index = 0;
  AnswerValue? _value;
  final _a = <String, AnswerValue>{};
  final _b = <String, AnswerValue>{};
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _nameA.dispose();
    _nameB.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final json = await ref
          .read(supabaseClientProvider)
          .rpc<Object?>(
            'solo_round',
            params: {'p_game_type': widget.gameTypeId},
          )
          .timeout(const Duration(seconds: 20));
      final map = (json! as Map).cast<String, Object?>();
      if (!mounted) return;
      setState(() {
        _title = LocalizedText.fromJson(map['title']);
        _items = [
          for (final i in (map['items'] as List?) ?? const [])
            if (i is Map) ActivityItem.fromJson(i.cast<String, Object?>()),
        ];
      });
    } on Object catch (e) {
      if (mounted) setState(() => _error = mapError(e).message(context.l10n));
    }
  }

  String get _first => _nameA.text.trim().isEmpty
      ? _t(context, 'Sen', 'You')
      : _nameA.text.trim();
  String get _second => _nameB.text.trim().isEmpty
      ? _t(context, 'Partnerin', 'Your partner')
      : _nameB.text.trim();

  void _next() {
    final items = _items!;
    final item = items[_index];
    final v = _value;
    if (v == null || !AnswerRules.isValid(item, AnswerRules.normalize(v))) {
      return;
    }
    (_step == _Step.first ? _a : _b)[item.id] = AnswerRules.normalize(v);
    _text.clear();
    setState(() {
      _value = null;
      if (_index < items.length - 1) {
        _index++;
      } else {
        _index = 0;
        _step = _step == _Step.first ? _Step.handoff : _Step.reveal;
      }
    });
    if (_step == _Step.reveal) unawaited(_save());
  }

  Future<void> _save() async {
    if (_saved) return;
    _saved = true;
    final items = _items!;
    final lang = Localizations.localeOf(context).languageCode;
    var same = 0, different = 0;
    for (final i in items) {
      final a = _a[i.id], b = _b[i.id];
      if (a == null || b == null || i.format == AnswerFormat.text) continue;
      final alike = a is WhoAnswer && b is WhoAnswer
          ? a.pick != b.pick
          : a == b;
      alike ? same++ : different++;
    }
    try {
      await ref
          .read(supabaseClientProvider)
          .rpc<Object?>(
            'save_solo_session',
            params: {
              'p_game_type': widget.gameTypeId,
              'p_payload': {
                'names': [_first, _second],
                'same': same,
                'different': different,
                'items': [
                  for (final i in items)
                    {
                      'prompt': i.prompt.resolve(lang),
                      'a': _a[i.id]?.toJson(),
                      'b': _b[i.id]?.toJson(),
                    },
                ],
              },
            },
          );
    } on Object {
      // The round still shows; only the copy for Geçmiş is missing.
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    final title = _title?.resolve(Localizations.localeOf(context).languageCode);
    if (items == null) {
      return AtchaPage(
        children: [
          if (_error != null)
            ErrorState(message: _error!, onRetry: () => unawaited(_load()))
          else
            const Center(child: AtchaPairLoader()),
        ],
      );
    }
    if (items.isEmpty) {
      return AtchaPage(
        children: [
          EmptyState(
            title: _t(context, 'Şimdilik soru yok', 'No questions yet'),
            message: _t(
              context,
              'Bu oyun için tek telefonda soru kalmadı. Başka bir oyun deneyin.',
              'Nothing left for this game on one phone. Try another one.',
            ),
            icon: AtchaIcons.explore,
          ),
        ],
      );
    }
    return switch (_step) {
      _Step.names => _names(context, title),
      _Step.handoff => _handoff(context),
      _Step.reveal => _reveal(context, items, title),
      _ => _answer(context, items),
    };
  }

  Widget _names(BuildContext context, String? title) {
    final me = ref.read(sessionProvider).value?.me.firstName ?? '';
    if (_nameA.text.isEmpty && me.isNotEmpty) _nameA.text = me;
    return AtchaPage(
      bottom: AtchaButton.primary(
        label: _t(context, 'Başla', 'Start'),
        onPressed: () => setState(() => _step = _Step.first),
      ),
      children: [
        Eyebrow(_t(context, 'TEK TELEFONDA', 'ON ONE PHONE')),
        const SizedBox(height: AtchaSpace.xs),
        Text(
          title ?? '',
          style: context.type.title1.copyWith(
            color: context.colors.textPrimary,
          ),
        ),
        const SizedBox(height: AtchaSpace.sm),
        Text(
          _t(
            context,
            'Önce biriniz cevaplar, telefonu öbürüne verir; ikiniz de bitirince cevaplarınız birlikte açılır.',
            'One of you answers, then hands over the phone; when you have both finished, your answers open together.',
          ),
          style: context.type.callout.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: AtchaSpace.xl),
        AtchaTextField(
          controller: _nameA,
          label: _t(context, 'İlk oynayan', 'First player'),
          maxLength: 24,
        ),
        const SizedBox(height: AtchaSpace.md),
        AtchaTextField(
          controller: _nameB,
          label: _t(context, 'İkinci oynayan', 'Second player'),
          maxLength: 24,
        ),
      ],
    );
  }

  Widget _handoff(BuildContext context) => AtchaPage(
    bottom: AtchaButton.primary(
      label: _t(context, 'Ben $_second, hazırım', 'I am $_second, ready'),
      onPressed: () => setState(() => _step = _Step.second),
    ),
    children: [
      const SizedBox(height: AtchaSpace.x2l),
      const Center(child: ArtObject(AtchaObject.hourglass)),
      const SizedBox(height: AtchaSpace.xl),
      Text(
        _t(
          context,
          'Telefonu ${turkishCase(_second, TurkishCase.dative)} ver',
          'Hand the phone to $_second',
        ),
        textAlign: TextAlign.center,
        style: context.type.title2.copyWith(color: context.colors.textPrimary),
      ),
      const SizedBox(height: AtchaSpace.sm),
      Text(
        _t(
          context,
          '${turkishCase(_first, TurkishCase.genitive)} cevapları kapalı; ikiniz de bitirince birlikte açılacak.',
          '$_first\'s answers stay closed until you have both finished.',
        ),
        textAlign: TextAlign.center,
        style: context.type.callout.copyWith(
          color: context.colors.textSecondary,
        ),
      ),
    ],
  );

  Widget _answer(BuildContext context, List<ActivityItem> items) {
    final item = items[_index];
    final player = _step == _Step.first ? _first : _second;
    final other = _step == _Step.first ? _second : _first;
    final valid =
        _value != null &&
        AnswerRules.isValid(item, AnswerRules.normalize(_value!));
    return AtchaPage(
      bottom: AtchaButton.primary(
        label: _index < items.length - 1
            ? _t(context, 'Sonraki', 'Next')
            : _t(context, 'Bitir', 'Finish'),
        onPressed: valid ? _next : null,
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: Eyebrow(_t(context, 'SIRA $player', '$player\'S TURN')),
            ),
            Text(
              '${_index + 1} / ${items.length}',
              style: context.type.footnote.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AtchaSpace.md),
        Text(
          localized(context, item.prompt),
          style: context.type.title2.copyWith(
            color: context.colors.textPrimary,
          ),
          textScaler: AtchaType.displayScaler(context),
        ),
        const SizedBox(height: AtchaSpace.xl),
        AnswerComposer(
          key: ValueKey('solo-${_step.name}-${item.id}'),
          item: item,
          value: _value,
          textController: _text,
          yourName: player,
          partnerName: other,
          onChanged: (v) => setState(() => _value = v),
        ),
      ],
    );
  }

  Widget _reveal(
    BuildContext context,
    List<ActivityItem> items,
    String? title,
  ) {
    final colors = context.colors;
    final type = context.type;
    return AtchaPage(
      bottom: AtchaButton.secondary(
        label: _t(context, 'Bitti', 'Done'),
        onPressed: () => context.pop(),
      ),
      children: [
        Eyebrow(_t(context, 'İKİNİZİN CEVAPLARI', 'YOUR ANSWERS')),
        const SizedBox(height: AtchaSpace.xs),
        Text(
          title ?? '',
          style: type.title1.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: AtchaSpace.lg),
        for (final item in items) ...[
          Text(
            localized(context, item.prompt),
            style: type.bodyStrong.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: AtchaSpace.xs),
          for (final (name, v) in [
            (_first, _a[item.id]),
            (_second, _b[item.id]),
          ])
            if (v != null)
              Text(
                '$name: ${roundAnswerText(context, item, v, answererName: name, otherName: name == _first ? _second : _first)}',
                style: type.footnote.copyWith(color: colors.textSecondary),
              ),
          if (resultInsight(
                context,
                DiscussionItem(
                  item: item,
                  mine: _a[item.id],
                  partner: _b[item.id],
                ),
                _second,
              )
              case final note?)
            Padding(
              padding: const EdgeInsets.only(top: AtchaSpace.xxs),
              child: Text(
                note,
                style: type.footnote.copyWith(color: colors.rose),
              ),
            ),
          const SizedBox(height: AtchaSpace.lg),
        ],
        // Here the partner's own phone matters: say so, once.
        GlassSurface(
          padding: const EdgeInsets.all(AtchaSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _t(
                  context,
                  'Partnerin kendi telefonundan bağlanınca her gün yeni sorular, mühürlü cevaplar ve ortak Geçmiş açılır. Bu tur da Geçmiş\'inize geçer.',
                  'Once your partner links from their own phone, daily questions, sealed answers and a shared Geçmiş open. This round moves there too.',
                ),
                style: type.subhead.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: AtchaSpace.md),
              AtchaButton.secondary(
                label: _t(
                  context,
                  'Partnerini davet et',
                  'Invite your partner',
                ),
                onPressed: () => unawaited(context.push(Routes.connect)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Keşfet before you link: the families you can play on one phone.
class SoloGamesShelf extends StatelessWidget {
  const SoloGamesShelf({super.key, required this.games});

  /// Families from the catalog that work on one phone, in catalog order.
  final List<(String id, LocalizedText title)> games;

  @override
  Widget build(BuildContext context) {
    if (games.isEmpty) return const SizedBox.shrink();
    final colors = context.colors;
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: _t(context, 'Tek telefonda oynayın', 'Play on one phone'),
          subtitle: _t(
            context,
            'Yan yanayken sırayla cevaplayın; sonda birlikte açılsın.',
            'Side by side, take turns; open your answers together.',
          ),
        ),
        const SizedBox(height: AtchaSpace.md),
        Wrap(
          spacing: AtchaSpace.sm,
          runSpacing: AtchaSpace.sm,
          children: [
            for (final (id, title) in games)
              AtchaPressable(
                key: ValueKey('solo-game-$id'),
                semanticLabel: localized(context, title),
                excludeChildSemantics: true,
                borderRadius: AtchaRadius.pillAll,
                onPressed: () => unawaited(context.push(Routes.soloRound(id))),
                builder: (context, state) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AtchaSpace.md,
                    vertical: AtchaSpace.sm,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: AtchaRadius.pillAll,
                    border: Border.all(color: colors.glassBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ObjectGlyph(
                        AtchaObject.forGameType(id),
                        size: 22,
                        color: colors.rose,
                      ),
                      const SizedBox(width: AtchaSpace.xs),
                      Text(
                        localized(context, title),
                        style: type.subhead.copyWith(color: colors.textPrimary),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
