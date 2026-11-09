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
import '../../question/presentation/widgets/answer_frame.dart'
    show QuestionText;
import '../../session/presentation/session_controller.dart';
import 'hub/atolye_looks.dart';
import 'hub/explore_header.dart';
import 'hub/paper_bits.dart';
import 'play_format.dart';
import 'widgets/rounds/round_choices.dart' show roundLargeText;

/// Families that work on one phone: both answer for themselves.
const soloFamilies = [
  // 1.2 Neşter III: only the unforced quick games remain (no option sets).
  'hizli_tur',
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

  String get _first =>
      _nameA.text.trim().isEmpty ? context.l10n.soloText : _nameA.text.trim();
  String get _second => _nameB.text.trim().isEmpty
      ? context.l10n.soloPartner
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
      return AtPage(
        children: [
          if (_error != null)
            ErrorState(message: _error!, onRetry: () => unawaited(_load()))
          else
            const Center(child: AtchaPairLoader()),
        ],
      );
    }
    if (items.isEmpty) {
      return AtPage(
        children: [
          EmptyState(
            title: context.l10n.soloNoQuestionsYet,
            message: context.l10n.soloNothingLeftForThis,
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

  /// Who is playing: the two names on one taped paper, Hilo and Selo looking
  /// over it.
  Widget _names(BuildContext context, String? title) {
    final l10n = context.l10n;
    final at = context.at;
    final me = ref.read(sessionProvider).value?.me.firstName ?? '';
    if (_nameA.text.isEmpty && me.isNotEmpty) _nameA.text = me;
    final bust = !roundLargeText(context);
    return AtPage(
      title: l10n.soloOnOnePhone,
      bottom: AtButton(
        label: l10n.soloStart,
        kind: AtButtonKind.canvas,
        onPressed: () => setState(() => _step = _Step.first),
      ),
      children: [
        Semantics(
          header: true,
          child: Text(
            title ?? '',
            style: AtType.h2.copyWith(color: at.ivory),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(
            l10n.soloOneAnswersThenHands,
            style: AtType.small.copyWith(color: at.ivory2),
          ),
        ),
        SizedBox(height: bust ? 84 : 28),
        AtPaper(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
          tapes: const [AtTapeSpec(AtHue.cini, right: 30, tilt: 4)],
          under: [
            if (bust) const AtPeek(size: 96, tilt: 4, left: 36, alt: true),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AtEyebrow(l10n.soloFirstPlayer, onPaper: true),
              const SizedBox(height: 10),
              AtField(
                controller: _nameA,
                hint: l10n.soloText,
                maxLength: 24,
                semanticLabel: l10n.soloFirstPlayer,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 20),
              AtEyebrow(l10n.soloSecondPlayer, onPaper: true),
              const SizedBox(height: 10),
              AtField(
                controller: _nameB,
                hint: l10n.soloPartner,
                maxLength: 24,
                semanticLabel: l10n.soloSecondPlayer,
                textCapitalization: TextCapitalization.words,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Pass the phone: a secret, whispered.
  Widget _handoff(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    return AtPage(
      bottom: AtButton(
        label: l10n.soloIAmReady(_second),
        kind: AtButtonKind.canvas,
        onPressed: () => setState(() => _step = _Step.second),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(52, 2, 52, 0),
          child: AtStage(
            arch: true,
            height: 204,
            wall: at.hue(AtHue.cini).felt,
            floor: const Color(0x38000000),
            sceneHeightFactor: .85,
            scene: SizedBox.expand(
              child: Image.asset(
                AtchaLove.whisper.asset,
                fit: BoxFit.contain,
                gaplessPlayback: true,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Semantics(
          header: true,
          child: Text(
            l10n.soloHandPhone(
              _second,
              turkishCase(_second, TurkishCase.dative),
            ),
            textAlign: TextAlign.center,
            style: AtType.h2.copyWith(color: at.ivory),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text(
              l10n.soloSAnswersStayClosed(
                _first,
                turkishCase(_first, TurkishCase.genitive),
              ),
              textAlign: TextAlign.center,
              style: AtType.small.copyWith(color: at.ivory2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _answer(BuildContext context, List<ActivityItem> items) {
    final at = context.at;
    final item = items[_index];
    final player = _step == _Step.first ? _first : _second;
    final other = _step == _Step.first ? _second : _first;
    final valid =
        _value != null &&
        AnswerRules.isValid(item, AnswerRules.normalize(_value!));
    return AtPage(
      title: context.l10n.soloSTurn(player),
      actions: [
        SizedBox(
          width: 52,
          child: Center(
            child: Text(
              '${_index + 1} / ${items.length}',
              style: AtType.cap.copyWith(
                color: at.ivory2,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ],
      bottom: AtButton(
        label: _index < items.length - 1
            ? context.l10n.soloNext
            : context.l10n.soloFinish,
        kind: AtButtonKind.canvas,
        onPressed: valid ? _next : null,
      ),
      children: [
        const SizedBox(height: 8),
        QuestionText(localized(context, item.prompt)),
        const SizedBox(height: 26),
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

  /// Both rounds in, opened together: the questions and the two answers on
  /// one taped paper, then the way to play with the real partner.
  Widget _reveal(
    BuildContext context,
    List<ActivityItem> items,
    String? title,
  ) {
    final l10n = context.l10n;
    final at = context.at;
    final players = [(_first, false), (_second, true)];
    return AtPage(
      title: l10n.soloAnswers,
      bottom: AtButton(
        label: l10n.soloDone,
        kind: AtButtonKind.canvas,
        onPressed: () => context.pop(),
      ),
      children: [
        Semantics(
          header: true,
          child: Text(
            title ?? '',
            style: AtType.h2.copyWith(color: at.ivory),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: 26),
        AtPaper(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
          tapes: const [AtTapeSpec(AtHue.coral, left: 26, tilt: -3)],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, item) in items.indexed)
                _revealRow(context, item, players, last: i == items.length - 1),
            ],
          ),
        ),
        const SizedBox(height: 22),
        // Here the partner's own phone matters: say so, once.
        AtFelt(
          flat: true,
          radius: 20,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.soloOncePartnerLinksFrom,
                style: AtType.small.copyWith(color: at.ivory2),
              ),
              const SizedBox(height: 16),
              AtButton(
                label: l10n.soloInvitePartner,
                kind: AtButtonKind.hue,
                hue: AtHue.cini,
                small: true,
                expand: false,
                onPressed: () => unawaited(context.push(Routes.connect)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _revealRow(
    BuildContext context,
    ActivityItem item,
    List<(String, bool)> players, {
    required bool last,
  }) {
    final at = context.at;
    final note = resultInsight(
      context,
      DiscussionItem(item: item, mine: _a[item.id], partner: _b[item.id]),
      _second,
    );
    final column = Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localized(context, item.prompt),
            style: AtType.lead.copyWith(
              fontSize: 18,
              height: 24 / 18,
              color: at.ink,
            ),
          ),
          for (final (name, partner) in players)
            if ((partner ? _b : _a)[item.id] case final v?)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _PlayerFace(partner: partner),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '$name: ',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextSpan(
                                text: roundAnswerText(
                                  context,
                                  item,
                                  v,
                                  answererName: name,
                                  otherName: partner ? _first : _second,
                                ),
                              ),
                            ],
                          ),
                          style: AtType.small.copyWith(color: at.ink),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          if (note != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                note,
                style: AtType.cap.copyWith(
                  fontStyle: FontStyle.italic,
                  color: at.ink2,
                ),
              ),
            ),
        ],
      ),
    );
    if (last) return column;
    return DashedRuleBelow(color: at.ink.withValues(alpha: .16), child: column);
  }
}

/// One of the two players as a round photo: Hilo for the first, Selo for the
/// second (a round on one phone has no profile photos to show).
class _PlayerFace extends StatelessWidget {
  const _PlayerFace({required this.partner});

  final bool partner;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: at.felt,
        border: Border.all(color: at.ink, width: 2),
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/atcha/cast/avatar_${partner ? 'selo' : 'hilo'}.webp',
          fit: BoxFit.cover,
          gaplessPlayback: true,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}

/// Keşfet before you link: the families you can play on one phone, as the
/// board's rows (a paper-cut object on a felt tile, the name, a dashed rule).
class SoloGamesShelf extends StatelessWidget {
  const SoloGamesShelf({super.key, required this.games});

  /// Families from the catalog that work on one phone, in catalog order.
  final List<(String id, LocalizedText title)> games;

  @override
  Widget build(BuildContext context) {
    if (games.isEmpty) return const SizedBox.shrink();
    final at = context.at;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExploreSectionHeader(
          context.l10n.soloPlayOnOnePhone,
          top: 0,
          bottom: 6,
        ),
        Text(
          context.l10n.soloSideBySideTake,
          style: AtType.small.copyWith(color: at.ivory2),
        ),
        const SizedBox(height: 8),
        for (final (i, (id, title)) in games.indexed)
          Builder(
            builder: (context) {
              final look = gameLook(id);
              return AtRow(
                key: ValueKey('solo-game-$id'),
                title: localized(context, title),
                hue: look.hue,
                object: look.object,
                icon: look.icon,
                divider: i < games.length - 1,
                onPressed: () => unawaited(context.push(Routes.soloRound(id))),
              );
            },
          ),
      ],
    );
  }
}
