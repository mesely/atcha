import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/preferences.dart';
import '../../core/supabase/failure.dart';
import '../../core/time/clock.dart';
import '../../design/design.dart';
import '../capsule/capsule_nudge.dart';
import '../play/presentation/play_format.dart';
import '../question/presentation/widgets/answer_frame.dart' show QuestionText;
import '../question/presentation/widgets/session_faces.dart';
import '../session/presentation/session_controller.dart';
import '../together/data/presence.dart';
import 'quiz_data.dart';

/// Where the quiz is announced to the partner (presence).
const quizSurface = 'quiz';

/// Haftanın Quizi: a two-option elimination bracket about the two of you,
/// played live. Each of you taps one option of the pair on the table: your
/// face appears on yours, your partner's on theirs, and the option you both
/// tap goes on. When you tap different ones, both faces stay: you talk and
/// one of you changes (the app never decides for you).
class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  QuizState? _state;
  bool _busy = false;
  String? _notice;
  String? _couple;
  StreamSubscription<void>? _signal;
  StreamSubscription<int>? _reactions;
  PartnerHere? _lastPresence;
  bool? _lastPartnerReady;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    unawaited(_signal?.cancel());
    unawaited(_reactions?.cancel());
    super.dispose();
  }

  void _listen(String? couple) {
    if (couple == null || couple == _couple) return;
    _couple = couple;
    unawaited(_signal?.cancel());
    _signal = ref.read(quizSignalProvider).changes(couple).listen((_) {
      if (mounted) unawaited(_load());
    });
    unawaited(_reactions?.cancel());
    _reactions = ref.read(quizSignalProvider).reactions(couple).listen((i) {
      if (!mounted) return;
      _say(context.l10n.quizReactionFrom(_partnerName(), _reaction(i)));
    });
  }

  void _ping() {
    final couple = _couple;
    if (couple != null) ref.read(quizSignalProvider).ping(couple);
  }

  Future<void> _load({bool newRun = false}) async {
    try {
      final s = await ref.read(quizRepositoryProvider).current(newRun: newRun);
      if (!mounted) return;
      _announce(s.run);
      setState(() => _state = s);
      if (newRun) _ping();
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
    }
  }

  /// "Hilal hazır": said once when it changes in front of you.
  void _announce(QuizRun? run) {
    final ready = run?.readyPartner;
    if (ready == true && _lastPartnerReady == false && mounted) {
      _say(context.l10n.quizPartnerReady(_partnerName()));
    }
    _lastPartnerReady = ready;
  }

  String _reaction(int i) {
    final l10n = context.l10n;
    return switch (i) {
      0 => l10n.quizReactionSerious,
      1 => l10n.quizReactionConvince,
      _ => l10n.quizReactionYours,
    };
  }

  void _react(int i) {
    final couple = _couple;
    if (couple == null) return;
    ref.read(quizSignalProvider).react(couple, i);
    unawaited(AtchaHaptics.selection());
    _say(context.l10n.quizReactionSent);
  }

  void _say(String text) =>
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(text)));

  String _partnerName() {
    final p = ref.read(sessionProvider).value?.partner?.firstName;
    return p == null || p.isEmpty ? context.l10n.partnerFallbackName : p;
  }

  Future<void> _act(Future<QuizRun> Function() run) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      final next = await run();
      if (!mounted) return;
      final s = _state;
      setState(
        () => _state = QuizState(
          available: true,
          run: next,
          doneThisWeek: (s?.doneThisWeek ?? false) || next.finished,
          more: s?.more ?? false,
        ),
      );
      _ping();
      if (next.finished) {
        unawaited(AtchaHaptics.medium());
        ref.invalidate(quizSummaryProvider);
      }
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pick(String id) {
    unawaited(AtchaHaptics.selection());
    return _act(() => ref.read(quizRepositoryProvider).pick(id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = ref.watch(sessionProvider).value;
    _listen(session?.couple?.id);
    final presence = ref.watch(partnerPresenceProvider).value;
    final partner = _partnerName();
    // "Hilal geldi": once, when your partner opens the quiz while you wait.
    final here = presence?.on(quizSurface) ?? false;
    if (here &&
        _lastPresence != null &&
        !_lastPresence!.on(quizSurface) &&
        _state != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _say(l10n.quizArrived(partner));
      });
    }
    _lastPresence = presence;
    final s = _state;
    final run = s?.run;
    final lang = Localizations.localeOf(context).languageCode;

    final List<Widget> children;
    if (s == null) {
      children = [
        const SizedBox(height: 120),
        const Center(child: AtchaSpinner()),
      ];
    } else if (!s.available || run == null) {
      children = [
        const SizedBox(height: 40),
        Text(
          l10n.quizUnavailable,
          style: AtType.body.copyWith(color: context.at.ivory2),
        ),
      ];
    } else if (run.finished) {
      children = [
        _Header(run: run),
        const SizedBox(height: 22),
        _Champion(run: run, lang: lang),
        const SizedBox(height: 18),
        if (s.more)
          AtButton(
            key: const ValueKey('quiz-another'),
            label: l10n.quizAnother,
            kind: AtButtonKind.ghost,
            onPressed: _busy ? null : () => unawaited(_load(newRun: true)),
          ),
        const SizedBox(height: 22),
        CapsuleNudge(
          source: 'quiz',
          champion: run.champion?.label.resolve(lang),
        ),
      ];
    } else if (!run.started) {
      children = [
        _Header(run: run),
        const SizedBox(height: 18),
        _Lobby(
          run: run,
          partner: partner,
          partnerHere: here,
          busy: _busy,
          onReady: () => _act(() => ref.read(quizRepositoryProvider).ready()),
        ),
        const SizedBox(height: 14),
        if (!run.readyPartner)
          _QuizInviteButton(
            partner: partner,
            onSent: () {
              final couple = _couple;
              if (couple != null) {
                ref.read(quizSignalProvider).invite(couple);
              }
            },
          ),
      ];
    } else {
      children = [
        _Header(run: run),
        const SizedBox(height: 14),
        _Match(
          run: run,
          lang: lang,
          partner: partner,
          busy: _busy,
          onPick: _pick,
        ),
        if (run.apart) ...[
          const SizedBox(height: 12),
          // Apart on the pair and maybe apart in space: a quick word to the
          // other phone, without leaving the game.
          Wrap(
            key: const ValueKey('quiz-reactions'),
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < quizReactionCount; i++)
                AtChip(
                  _reaction(i),
                  key: ValueKey('quiz-react-$i'),
                  hue: AtHue.coral,
                  onPressed: () => _react(i),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Center(
            child: AtLink(
              key: const ValueKey('quiz-coin'),
              l10n.quizCoin,
              onPressed: _busy
                  ? null
                  : () => _act(() => ref.read(quizRepositoryProvider).coin()),
            ),
          ),
        ],
        if (!here && run.partnerPick == null) ...[
          const SizedBox(height: 18),
          _QuizInviteButton(
            partner: partner,
            kind: AtButtonKind.ghost,
            onSent: () {
              final couple = _couple;
              if (couple != null) {
                ref.read(quizSignalProvider).invite(couple);
              }
            },
          ),
        ],
      ];
    }
    return PresenceScope(
      surface: quizSurface,
      child: AtPage(
        title: l10n.quizTitle,
        notice: _notice,
        onRefresh: _load,
        children: children,
      ),
    );
  }
}

/// The quiz's paper: its topic, what it is, how far you are.
class _Header extends StatelessWidget {
  const _Header({required this.run});

  final QuizRun run;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    return LayoutBuilder(
      builder: (context, c) => Padding(
        padding: const EdgeInsets.only(top: 14),
        child: AtPaper(
          width: c.maxWidth,
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
          tapes: const [AtTapeSpec(AtHue.coral, left: 28, tilt: -4)],
          over: const [
            Positioned(
              right: -6,
              top: -28,
              child: AtSticker(
                tilt: 8,
                child: AtObject('flags', AtHue.coral, size: 60),
              ),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AtEyebrow(l10n.quizTitle, onPaper: true),
              const SizedBox(height: 8),
              QuestionText(
                run.title.resolve(lang),
                size: 25,
                line: 31,
                color: at.ink,
                maxWidth: c.maxWidth - 44,
              ),
              const SizedBox(height: 6),
              Text(
                run.subtitle.resolve(lang),
                style: AtType.small.copyWith(color: at.ink2),
              ),
              const SizedBox(height: 12),
              if (!run.started || run.finished)
                Text(
                  l10n.quizMeta(run.size, run.total),
                  style: AtType.cap.copyWith(color: at.ink2),
                )
              else ...[
                Row(
                  children: [
                    Text(
                      _roundName(context, run.roundSize),
                      key: const ValueKey('quiz-round'),
                      style: AtType.cap.copyWith(
                        color: at.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      l10n.quizProgress(run.played, run.total),
                      style: AtType.cap.copyWith(color: at.ink2),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: run.total == 0 ? 0 : run.played / run.total,
                    minHeight: 6,
                    backgroundColor: at.ink.withValues(alpha: .1),
                    color: at.hue(AtHue.coral).deep,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String _roundName(BuildContext context, int size) {
  final l10n = context.l10n;
  return switch (size) {
    2 => l10n.quizFinal,
    4 => l10n.quizSemi,
    8 => l10n.quizQuarter,
    _ => l10n.quizLast(size),
  };
}

/// Before it starts: the two of you, who is here, who is ready.
class _Lobby extends StatelessWidget {
  const _Lobby({
    required this.run,
    required this.partner,
    required this.partnerHere,
    required this.busy,
    required this.onReady,
  });

  final QuizRun run;
  final String partner;
  final bool partnerHere;
  final bool busy;
  final VoidCallback onReady;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    Widget person({
      required bool partnerFace,
      required String name,
      required String status,
      required bool lit,
    }) => Expanded(
      child: Column(
        children: [
          SessionFace(partner: partnerFace, size: 64, ringWidth: 3),
          const SizedBox(height: 8),
          Text(
            name,
            style: AtType.small.copyWith(
              color: at.ivory,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            status,
            textAlign: TextAlign.center,
            style: AtType.cap.copyWith(
              color: lit ? at.hue(AtHue.saffron).ink : at.ivory3,
            ),
          ),
        ],
      ),
    );
    final partnerStatus = run.readyPartner
        ? l10n.quizStatusReady
        : partnerHere
        ? l10n.quizStatusHere
        : run.invitedByMe
        ? l10n.quizStatusInvited
        : l10n.quizStatusAway;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          key: const ValueKey('quiz-lobby'),
          children: [
            person(
              partnerFace: false,
              name: l10n.you,
              status: run.readyMe ? l10n.quizStatusReady : l10n.quizStatusHere,
              lit: run.readyMe,
            ),
            person(
              partnerFace: true,
              name: partner,
              status: partnerStatus,
              lit: run.readyPartner || partnerHere,
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          l10n.quizHow,
          style: AtType.small.copyWith(color: at.ivory2, height: 1.4),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.quizApartHint,
          key: const ValueKey('quiz-apart-hint'),
          style: AtType.small.copyWith(color: at.ivory3, height: 1.4),
        ),
        const SizedBox(height: 18),
        if (!run.readyMe)
          AtButton(
            key: const ValueKey('quiz-ready'),
            label: l10n.quizReady,
            onPressed: busy ? null : onReady,
          )
        else
          Container(
            key: const ValueKey('quiz-waiting'),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: at.ivory.withValues(alpha: .06),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              l10n.quizReadyWaiting(partner),
              textAlign: TextAlign.center,
              style: AtType.small.copyWith(color: at.ivory),
            ),
          ),
      ],
    );
  }
}

/// The pair on the table, with your faces on what each of you tapped.
class _Match extends StatelessWidget {
  const _Match({
    required this.run,
    required this.lang,
    required this.partner,
    required this.busy,
    required this.onPick,
  });

  final QuizRun run;
  final String lang;
  final String partner;
  final bool busy;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final a = run.a;
    final b = run.b;
    if (a == null || b == null) return const SizedBox.shrink();
    Widget option(QuizOption o, String key) {
      final mine = run.myPick == o.id;
      final theirs = run.partnerPick == o.id;
      return Semantics(
        button: true,
        selected: mine,
        label: [
          o.label.resolve(lang),
          if (mine) l10n.you,
          if (theirs) partner,
        ].join(', '),
        excludeSemantics: true,
        child: AtchaPressable(
          key: ValueKey(key),
          onPressed: busy ? null : () => onPick(o.id),
          builder: (context, _) => AnimatedContainer(
            duration: context.motion.base,
            constraints: const BoxConstraints(minHeight: 112),
            padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
            decoration: BoxDecoration(
              color: mine || theirs ? at.paper : at.paper.withValues(alpha: .9),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: mine
                    ? at.hue(AtHue.saffron).deep
                    : at.ink.withValues(alpha: .12),
                width: mine ? 3 : 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    o.label.resolve(lang),
                    style: AtType.lead.copyWith(
                      color: at.ink,
                      fontSize: 22,
                      height: 27 / 22,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // The faces of whoever tapped it.
                SizedBox(
                  width: 44,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedScale(
                        scale: mine ? 1 : 0,
                        duration: context.motion.base,
                        curve: AtchaMotion.pop,
                        child: const SessionFace(size: 36, onPaper: true),
                      ),
                      const SizedBox(height: 4),
                      AnimatedScale(
                        scale: theirs ? 1 : 0,
                        duration: context.motion.base,
                        curve: AtchaMotion.pop,
                        child: const SessionFace(
                          partner: true,
                          size: 36,
                          onPaper: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final waitingLine = run.apart
        ? l10n.quizApart
        : run.myPick != null && run.partnerPick == null
        ? l10n.quizWaitingPick(partner)
        : run.partnerPick != null && run.myPick == null
        ? l10n.quizPartnerPicked(partner)
        : l10n.quizPickHint;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        option(a, 'quiz-a'),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Center(
            child: Text(
              l10n.quizVs,
              style: AtType.cap.copyWith(
                color: at.ivory3,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        option(b, 'quiz-b'),
        const SizedBox(height: 16),
        Semantics(
          liveRegion: true,
          child: Text(
            waitingLine,
            key: const ValueKey('quiz-line'),
            textAlign: TextAlign.center,
            style: AtType.small.copyWith(
              color: run.apart ? at.hue(AtHue.saffron).ink : at.ivory2,
            ),
          ),
        ),
      ],
    );
  }
}

/// The end: the one option you two kept choosing.
class _Champion extends StatelessWidget {
  const _Champion({required this.run, required this.lang});

  final QuizRun run;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    return AtFelt(
      key: const ValueKey('quiz-champion'),
      padding: const EdgeInsets.all(22),
      radius: 22,
      child: Column(
        children: [
          const AtObject('star', AtHue.saffron),
          const SizedBox(height: 10),
          AtEyebrow(l10n.quizChampionEyebrow, color: at.hue(AtHue.saffron).ink),
          const SizedBox(height: 8),
          Text(
            run.champion?.label.resolve(lang) ?? '',
            textAlign: TextAlign.center,
            style: AtType.h2.copyWith(color: at.ivory),
          ),
          const SizedBox(height: 8),
          Text(
            run.finalCoin ? l10n.quizChampionCoin : l10n.quizChampionBody,
            textAlign: TextAlign.center,
            style: AtType.small.copyWith(color: at.ivory2),
          ),
        ],
      ),
    );
  }
}

/// "Hilal'i davet et": a quiz_invite notification through the usual
/// pipeline (and a Realtime nudge when they have the app open), then the
/// button rests for ten minutes (kept on the device, enforced by the server).
class _QuizInviteButton extends ConsumerStatefulWidget {
  const _QuizInviteButton({
    required this.partner,
    required this.onSent,
    this.kind = AtButtonKind.canvas,
  });

  final String partner;
  final VoidCallback onSent;
  final AtButtonKind kind;

  @override
  ConsumerState<_QuizInviteButton> createState() => _QuizInviteButtonState();
}

class _QuizInviteButtonState extends ConsumerState<_QuizInviteButton> {
  bool _busy = false;
  Timer? _wake;

  String get _key =>
      'quiz_invite_until:${ref.read(sessionProvider).value?.couple?.id ?? ''}';

  DateTime? _until() {
    try {
      final raw = ref.read(sharedPreferencesProvider).getString(_key);
      return raw == null ? null : DateTime.tryParse(raw);
    } on Object {
      return null;
    }
  }

  void _setUntil(DateTime? at) {
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      if (at == null) {
        unawaited(prefs.remove(_key));
      } else {
        unawaited(prefs.setString(_key, at.toUtc().toIso8601String()));
      }
    } on Object {
      // Memory only: the server still keeps the ten minutes.
    }
    _wake?.cancel();
    if (at == null) return;
    final left = at.difference(ref.read(clockProvider)());
    if (left > Duration.zero) {
      _wake = Timer(left, () {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _wake?.cancel();
    super.dispose();
  }

  Future<void> _invite() async {
    if (_busy) return;
    setState(() => _busy = true);
    _setUntil(ref.read(clockProvider)().add(quizInviteCooldown));
    unawaited(AtchaHaptics.light());
    widget.onSent();
    try {
      _setUntil(await ref.read(quizRepositoryProvider).invite());
    } on Object {
      _setUntil(null);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final until = _until();
    final cooling = until != null && until.isAfter(ref.read(clockProvider)());
    final partner = widget.partner;
    final label = cooling
        ? context.l10n.duelNotificationSent(
            partner,
            turkishCase(partner, TurkishCase.dative),
          )
        : context.l10n.duelInvite(
            partner,
            turkishCase(partner, TurkishCase.accusative),
          );
    return AtButton(
      key: const ValueKey('quiz-invite'),
      label: label,
      kind: widget.kind,
      icon: cooling ? AtIcons.check : AtIcons.bell,
      onPressed: cooling || _busy ? null : _invite,
    );
  }
}
