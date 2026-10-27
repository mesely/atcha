import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../play/presentation/hub/explore_header.dart';
import '../../play/presentation/hub/paper_bits.dart';
import '../../play/presentation/play_format.dart';
import '../../premium/data/entitlement_repository.dart';
import '../../premium/presentation/widgets/atcha_plus_pill.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../data/custom_question_repository.dart';
import '../domain/custom_question.dart';

/// The tape on the question's paper: the bell's rose of the Keşfet row that
/// leads here.
const AtHue _askHue = AtHue.rose;

final askedQuestionsProvider = FutureProvider<List<AskedQuestion>>((ref) async {
  final couple = ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
  if (couple == null) return const [];
  return ref.watch(customQuestionRepositoryProvider).list();
}, retry: (_, _) => null);

/// A custom question uses the same answer and reveal journey as a daily item.
class AskScreen extends ConsumerStatefulWidget {
  const AskScreen({super.key});

  @override
  ConsumerState<AskScreen> createState() => _AskScreenState();
}

class _AskScreenState extends ConsumerState<AskScreen> {
  final _prompt = TextEditingController();
  final _options = List.generate(
    AskFormat.rank.maxOptions,
    (_) => TextEditingController(),
  );
  AskFormat _format = AskFormat.text;
  int _optionCount = 2;
  bool _sending = false;
  String? _error;
  String _clientId = const Uuid().v4();

  AskDraft get _draft => AskDraft(
    prompt: _prompt.text,
    format: _format,
    options: _options
        .take(_format == AskFormat.binary ? 2 : _optionCount)
        .map((c) => c.text)
        .toList(),
  );

  void _changed() => setState(() {
    _error = null;
    // Edits form a new request; unchanged retries retain their idempotency key.
    _clientId = const Uuid().v4();
  });

  @override
  void dispose() {
    _prompt.dispose();
    for (final option in _options) {
      option.dispose();
    }
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending || !_draft.isValid) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(customQuestionRepositoryProvider)
          .ask(_draft, clientId: _clientId);
      ref.invalidate(askedQuestionsProvider);
      if (!mounted) return;
      _prompt.clear();
      for (final option in _options) {
        option.clear();
      }
      _clientId = const Uuid().v4();
      await context.push(Routes.answer(result.itemId));
      if (mounted) ref.invalidate(askedQuestionsProvider);
    } catch (e) {
      if (mounted) setState(() => _error = mapError(e).message(context.l10n));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final session = ref.watch(sessionProvider).value;
    final entitlement = ref.watch(entitlementProvider);
    final questions = ref.watch(askedQuestionsProvider);
    final connected = session?.isConnected == true;
    final premium = entitlement.value?.isPremium == true;
    final canWrite =
        connected && premium && !entitlement.isLoading && !entitlement.hasError;
    final locale = Localizations.localeOf(context).languageCode;
    final myName = session?.me.firstName ?? '';
    final partnerName = session?.partner?.firstName.isNotEmpty == true
        ? session!.partner!.firstName
        : l10n.partnerFallbackName;
    // The two of you as everywhere else: database photos, the cast's own
    // avatars when there is no photo.
    final myImage = ref.watch(myAvatarImageProvider);
    final partnerImage = ref.watch(partnerAvatarImageProvider);

    final Widget sheet;
    if (!connected) {
      sheet = _QuestionSheet(
        myImage: myImage,
        partnerName: null,
        child: _SheetMessage(
          sample: l10n.askLockedSample,
          message: l10n.askPartnerRequired,
        ),
      );
    } else if (entitlement.isLoading) {
      sheet = Skeleton(child: SkeletonBox.lines(3));
    } else if (entitlement.hasError) {
      sheet = ErrorState(
        message: mapError(entitlement.error!).message(l10n),
        onRetry: () => ref.invalidate(entitlementProvider),
      );
    } else if (!premium) {
      sheet = _QuestionSheet(
        myImage: myImage,
        partnerName: partnerName,
        partnerImage: partnerImage,
        child: _SheetMessage(
          sample: l10n.askLockedSample,
          message: l10n.askPremium,
          premium: true,
        ),
      );
    } else {
      final optionCount = !_format.hasOptions
          ? 0
          : _format == AskFormat.binary
          ? 2
          : _optionCount;
      // Turkish inflects the name ("Hilal'le"); other languages take it as is.
      final turkish = Localizations.localeOf(context).languageCode == 'tr';
      final hint = switch (_format) {
        AskFormat.hearts => l10n.askHintHearts,
        AskFormat.rank => l10n.askHintRank,
        _ => l10n.askHintWith(
          turkish
              ? turkishCase(partnerName, TurkishCase.comitative)
              : partnerName,
        ),
      };
      sheet = _QuestionSheet(
        myImage: myImage,
        partnerName: partnerName,
        partnerImage: partnerImage,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PromptField(
              controller: _prompt,
              enabled: !_sending,
              minLines: optionCount == 0 ? 3 : 2,
              hint: hint,
              onChanged: (_) => _changed(),
            ),
            AnimatedSize(
              duration: context.motion.base,
              curve: context.motion.curve,
              alignment: Alignment.topCenter,
              child: optionCount == 0
                  ? const SizedBox(width: double.infinity)
                  : _SheetOptions(
                      controllers: _options.take(optionCount).toList(),
                      enabled: !_sending,
                      onChanged: _changed,
                      onAdd:
                          _format != AskFormat.binary &&
                              optionCount < _format.maxOptions
                          ? () {
                              _optionCount++;
                              _changed();
                            }
                          : null,
                      onRemoveLast:
                          _format != AskFormat.binary &&
                              optionCount > _format.minOptions
                          ? () {
                              _optionCount--;
                              _changed();
                            }
                          : null,
                    ),
            ),
          ],
        ),
      );
    }

    final Widget? action = !connected
        ? AtButton(
            label: l10n.todayInvite,
            kind: AtButtonKind.canvas,
            onPressed: () => context.push(Routes.connect),
          )
        : canWrite
        ? AtButton(
            label: l10n.askSend,
            kind: AtButtonKind.canvas,
            onPressed: _draft.isValid && !_sending ? _send : null,
          )
        : !premium && !entitlement.isLoading && !entitlement.hasError
        ? AtButton(
            label: l10n.askExplorePremium,
            kind: AtButtonKind.canvas,
            onPressed: () async {
              await context.push(Routes.premium(source: 'custom_question'));
              if (mounted) ref.invalidate(entitlementProvider);
            },
          )
        : null;

    return AtPage(
      title: l10n.askTitle,
      notice: _error,
      bottom: action,
      onRefresh: () async {
        ref.invalidate(askedQuestionsProvider);
        await ref.read(askedQuestionsProvider.future);
      },
      children: [
        Semantics(
          header: true,
          child: Text.rich(
            atRich(
              l10n.askHeadline,
              AtType.h3.copyWith(
                fontSize: 28,
                height: 34 / 28,
                color: at.ivory,
              ),
            ),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          connected ? l10n.askLead : l10n.askSoloLead,
          style: AtType.small.copyWith(color: at.ivory2),
        ),
        sheet,
        if (canWrite) ...[
          ExploreSectionHeader(l10n.askFormatLabel, top: 36, bottom: 14),
          _FormatPicker(
            selected: _format,
            onChanged: _sending
                ? null
                : (format) {
                    _format = format;
                    _optionCount = _optionCount.clamp(
                      format.minOptions,
                      format.maxOptions,
                    );
                    _changed();
                  },
          ),
          if (_draft.problem != null && _prompt.text.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: AtIcon(AtIcons.info, size: 16, color: at.ivory2),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.askInvalid,
                    style: AtType.small.copyWith(color: at.ivory2),
                  ),
                ),
              ],
            ),
          ],
        ],
        if (connected) ...[
          ExploreSectionHeader(l10n.askRecent, top: 40, bottom: 10),
          ...questions.when(
            loading: () => [Skeleton(child: SkeletonBox.lines(3))],
            error: (e, _) => [
              ErrorState(
                message: mapError(e).message(l10n),
                onRetry: () => ref.invalidate(askedQuestionsProvider),
                compact: true,
              ),
            ],
            data: (rows) => rows.isEmpty
                ? [
                    Text(
                      l10n.askEmpty,
                      style: AtType.small.copyWith(color: at.ivory2),
                    ),
                  ]
                : [
                    for (final (i, row) in rows.indexed)
                      _AskedRow(
                        prompt: row.item.prompt.resolve(locale),
                        askedByMe: row.askedByMe,
                        askerName: row.askedByMe ? myName : partnerName,
                        askerImage: row.askedByMe ? myImage : partnerImage,
                        status: row.revealed
                            ? _AskStatus.revealed
                            : row.yourTurn
                            ? _AskStatus.yourTurn
                            : _AskStatus.waiting,
                        last: i == rows.length - 1,
                        onPressed: () async {
                          await context.push(Routes.answer(row.item.id));
                          if (mounted) ref.invalidate(askedQuestionsProvider);
                        },
                      ),
                  ],
          ),
        ],
      ],
    );
  }
}

/// The question as a sheet of paper passed from you to your partner: your
/// face, an arrow, theirs ("Emre için"), the pair peeking over its top edge,
/// the tape that holds it. Without a partner, their place is a faint face.
class _QuestionSheet extends StatelessWidget {
  const _QuestionSheet({
    required this.partnerName,
    required this.child,
    this.myImage,
    this.partnerImage,
  });

  final ImageProvider? myImage;
  final ImageProvider? partnerImage;
  final String? partnerName;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    return Padding(
      // The heads over the paper's top edge need their own room.
      padding: const EdgeInsets.only(top: 84),
      child: AtPaper(
        padding: EdgeInsets.zero,
        tapes: const [AtTapeSpec(_askHue, right: 30, tilt: 4, width: 72)],
        under: const [AtPeek(top: -66)],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
              child: Row(
                children: [
                  AtFace(
                    key: const ValueKey('ask-avatar-me'),
                    image: myImage,
                    size: 36,
                    onPaper: true,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: AtIcon(AtIcons.forward, size: 18, color: at.ink3),
                  ),
                  AtFace(
                    key: const ValueKey('ask-avatar-partner'),
                    image: partnerImage,
                    partner: true,
                    size: 36,
                    onPaper: true,
                    dim: partnerName == null,
                  ),
                  const SizedBox(width: 12),
                  if (partnerName != null)
                    Flexible(
                      child: Text(
                        l10n.askFor(partnerName!),
                        style: AtType.rowTitle.copyWith(
                          color: at.ink2,
                          height: 1.3,
                        ),
                      ),
                    ),
                  // Room for the tape in the corner.
                  const SizedBox(width: 40),
                ],
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

/// Where you write: wine ink on ruled paper (the board's `.ruled`: a rule
/// every 34 pt, the first 41 pt down), the count in the corner once it
/// matters.
class _PromptField extends StatelessWidget {
  const _PromptField({
    required this.controller,
    required this.enabled,
    required this.onChanged,
    required this.hint,
    this.minLines = 3,
  });

  final String hint;
  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String> onChanged;
  final int minLines;

  static const double _line = 34;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final scaler = MediaQuery.textScalerOf(context);
    final style = AtType.lead.copyWith(
      fontSize: 22,
      height: _line / 22,
      color: at.ink,
    );
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _RulesPainter(
                line: scaler.scale(_line),
                offset: scaler.scale(8),
                color: const Color(0x387A5560),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 6, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: controller,
                enabled: enabled,
                minLines: minLines,
                maxLines: null,
                maxLength: askPromptMax,
                maxLengthEnforcement: MaxLengthEnforcement.enforced,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                style: style,
                cursorColor: at.ink,
                cursorHeight: 26,
                cursorRadius: const Radius.circular(1),
                scrollPadding: const EdgeInsets.only(bottom: 140),
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  filled: false,
                  counterText: '',
                  contentPadding: EdgeInsets.zero,
                  hintText: hint,
                  hintStyle: style.copyWith(color: at.ink3),
                ),
                onChanged: onChanged,
              ),
              // The count says nothing until it matters.
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) {
                  final used = controller.text.characters.length;
                  final left = askPromptMax - used;
                  if (left > 60) return const SizedBox.shrink();
                  return Semantics(
                    label: l10n.charactersRemaining(left),
                    excludeSemantics: true,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        '$used / $askPromptMax',
                        textAlign: TextAlign.end,
                        style: AtType.cap.copyWith(
                          color: at.ink3,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RulesPainter extends CustomPainter {
  const _RulesPainter({
    required this.line,
    required this.offset,
    required this.color,
  });

  final double line;
  final double offset;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    // `repeating-linear-gradient(transparent 0 33px, rule 33px 34px)`, moved
    // 8 px down: a one-pixel rule at the end of every line.
    for (var y = offset + line - 1; y < size.height; y += line) {
      canvas.drawLine(Offset(0, y + .5), Offset(size.width, y + .5), paint);
    }
  }

  @override
  bool shouldRepaint(_RulesPainter old) =>
      old.line != line || old.offset != offset || old.color != color;
}

/// A sheet you can't write on yet: a sample question, faded, and why.
class _SheetMessage extends StatelessWidget {
  const _SheetMessage({
    required this.sample,
    required this.message,
    this.premium = false,
  });

  final String sample;
  final String message;
  final bool premium;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Text(
              sample,
              style: AtType.lead.copyWith(
                fontSize: 22,
                height: 34 / 22,
                color: at.ink.withValues(alpha: .34),
              ),
            ),
          ),
          DashedRuleBelow(
            color: at.ink.withValues(alpha: .18),
            child: const SizedBox(height: 14, width: double.infinity),
          ),
          const SizedBox(height: 14),
          Text(message, style: AtType.small.copyWith(color: at.ink2)),
          if (premium) ...[
            const SizedBox(height: 12),
            const AtchaPlusPill(onPaper: true),
          ],
        ],
      ),
    );
  }
}

/// Three kinds of question as three small cards (the chosen one becomes
/// paper): a question of your own (written, options or one of two, picked
/// as small chips below), a Kaç Kalp? statement, or a Sırala list.
class _FormatPicker extends StatelessWidget {
  const _FormatPicker({required this.selected, required this.onChanged});

  final AskFormat selected;
  final ValueChanged<AskFormat>? onChanged;

  static bool _isQuestion(AskFormat f) =>
      f == AskFormat.text || f == AskFormat.choice || f == AskFormat.binary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stacked = MediaQuery.textScalerOf(context).scale(13) > 19.5;
    final question = _isQuestion(selected);
    final tiles = [
      for (final (kind, label, icon) in [
        (AskFormat.text, l10n.askKindQuestion, AtIcons.edit),
        (AskFormat.hearts, l10n.askKindHearts, AtIcons.heart),
        (AskFormat.rank, l10n.askKindRank, AtIcons.ribbon),
      ])
        _FormatTile(
          key: ValueKey('ask-kind-${kind.name}'),
          label: label,
          icon: icon,
          selected: kind == AskFormat.text ? question : kind == selected,
          horizontal: stacked,
          onPressed: onChanged == null
              ? null
              : () {
                  if (kind == AskFormat.text && question) return;
                  onChanged!(kind);
                },
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Three kinds, three balanced columns when they read; one under the
        // other at large text. Never two and a half.
        BalancedGrid(
          columns: 3,
          minTileWidth: stacked ? 10000 : 92,
          spacing: 10,
          runSpacing: 10,
          children: tiles,
        ),
        AnimatedSize(
          duration: context.motion.base,
          curve: context.motion.curve,
          alignment: Alignment.topCenter,
          child: !question
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: BalancedGrid(
                    columns: 3,
                    minTileWidth: stacked ? 10000 : 104,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final (format, label) in [
                        (AskFormat.text, l10n.askText),
                        (AskFormat.choice, l10n.askChoice),
                        (AskFormat.binary, l10n.askBinary),
                      ])
                        _AnswerChip(
                          key: ValueKey('ask-format-${format.name}'),
                          label: label,
                          selected: format == selected,
                          onPressed: onChanged == null
                              ? null
                              : () => onChanged!(format),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

/// How a question of your own is answered: a chip in Keşfet's çini that fills
/// its cell (48 pt to touch, 38 to see).
class _AnswerChip extends StatelessWidget {
  const _AnswerChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final fg = selected ? const Color(0xFF2B0B17) : at.ivory;
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      borderRadius: BorderRadius.circular(24),
      semanticLabel: label,
      excludeChildSemantics: true,
      builder: (context, state) => Center(
        child: AnimatedContainer(
          duration: context.motion.fast,
          constraints: const BoxConstraints(minHeight: 38),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: selected
                ? at.hue(AtHue.cini).ink
                : at.ivory.withValues(alpha: state.highlighted ? .14 : .08),
            shape: StadiumBorder(
              side: selected
                  ? BorderSide.none
                  : BorderSide(
                      color: at.ivory.withValues(alpha: .2),
                      width: 1.2,
                    ),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AtType.cap.copyWith(
              color: fg,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

/// A kind of question: a felt tile with its icon; the chosen one is paper
/// with the icon on its blob.
class _FormatTile extends StatelessWidget {
  const _FormatTile({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onPressed,
    this.horizontal = false,
  });

  final String label;
  final String icon;
  final bool selected;
  final VoidCallback? onPressed;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    final glyph = AtIcon(
      icon,
      size: 26,
      color: selected ? at.ink : at.ivory2,
      blob: selected ? 'a' : null,
      blobColor: selected ? at.hue(AtHue.cini).ink : null,
    );
    final name = Text(
      label,
      textAlign: horizontal ? TextAlign.start : TextAlign.center,
      style: AtType.small.copyWith(
        color: selected ? at.ink : at.ivory,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
    );
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      borderRadius: BorderRadius.circular(18),
      semanticLabel: label,
      excludeChildSemantics: true,
      builder: (context, state) => AnimatedContainer(
        duration: motion.base,
        curve: motion.curve,
        constraints: const BoxConstraints(minHeight: 86),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? at.paper : at.felt,
          borderRadius: BorderRadius.circular(18),
          boxShadow: selected
              ? const [
                  BoxShadow(color: Color(0xFFB99F90), offset: Offset(0, 3)),
                  BoxShadow(
                    color: Color(0x80000000),
                    offset: Offset(0, 10),
                    blurRadius: 14,
                    spreadRadius: -8,
                  ),
                ]
              : const [
                  BoxShadow(
                    color: Color(0x99000000),
                    offset: Offset(0, 8),
                    blurRadius: 14,
                    spreadRadius: -10,
                  ),
                ],
        ),
        child: horizontal
            ? Row(
                children: [
                  glyph,
                  const SizedBox(width: 14),
                  Expanded(child: name),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [glyph, const SizedBox(height: 10), name],
              ),
      ),
    );
  }
}

enum _AskStatus { yourTurn, waiting, revealed }

/// One question between you: who asked it (their face), the question, and
/// where it stands. Rows on the canvas with a dashed rule between.
class _AskedRow extends StatelessWidget {
  const _AskedRow({
    required this.prompt,
    required this.askerName,
    required this.askedByMe,
    required this.status,
    required this.last,
    required this.onPressed,
    this.askerImage,
  });

  final String prompt;
  final String askerName;
  final ImageProvider? askerImage;
  final bool askedByMe;
  final _AskStatus status;
  final bool last;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final (statusLabel, statusColor, statusIcon) = switch (status) {
      _AskStatus.yourTurn => (
        l10n.askYourTurn,
        at.hue(AtHue.saffron).deep,
        AtIcons.edit,
      ),
      _AskStatus.waiting => (l10n.askWaiting, at.ivory3, AtIcons.hourglass),
      _AskStatus.revealed => (
        l10n.askRevealed,
        at.hue(AtHue.sage).deep,
        AtIcons.check,
      ),
    };
    final asker = askedByMe
        ? l10n.askAskedByYou
        : l10n.askAskedByPartner(askerName);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: '$asker. $prompt. $statusLabel',
      excludeChildSemantics: true,
      scaleOnPress: false,
      builder: (context, state) => DashedRuleBelow(
        color: last ? const Color(0x00000000) : at.ivory.withValues(alpha: .12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AtFace(image: askerImage, partner: !askedByMe, size: 40),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(asker, style: AtType.cap.copyWith(color: at.ivory3)),
                    const SizedBox(height: 2),
                    Text(
                      prompt,
                      style: AtType.rowTitle.copyWith(
                        color: at.ivory,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        AtIcon(statusIcon, size: 16, color: statusColor),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            statusLabel,
                            style: AtType.cap.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(top: 18),
                child: AtIcon(AtIcons.chevR, size: 20, color: at.ivory3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The options, written on the question's own paper the way your partner
/// will read them: a letter coin and your words on a field each, the last
/// one removable, a quiet "Seçenek ekle" under them.
class _SheetOptions extends StatelessWidget {
  const _SheetOptions({
    required this.controllers,
    required this.enabled,
    required this.onChanged,
    this.onAdd,
    this.onRemoveLast,
  });

  final List<TextEditingController> controllers;
  final bool enabled;
  final VoidCallback onChanged;
  final VoidCallback? onAdd;
  final VoidCallback? onRemoveLast;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, controller) in controllers.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  _OptionLetter(index: i),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AtField(
                      controller: controller,
                      enabled: enabled,
                      hint: l10n.askOption(i + 1),
                      maxLength: askOptionMax,
                      minLines: 1,
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: i == controllers.length - 1
                          ? TextInputAction.done
                          : TextInputAction.next,
                      onChanged: (_) => onChanged(),
                    ),
                  ),
                  if (i == controllers.length - 1 && onRemoveLast != null)
                    AtchaPressable(
                      onPressed: enabled ? onRemoveLast : null,
                      semanticLabel: l10n.askRemoveOption,
                      excludeChildSemantics: true,
                      borderRadius: BorderRadius.circular(22),
                      focusRingColor: at.ink,
                      builder: (context, state) => SizedBox(
                        width: 44,
                        height: 48,
                        child: Center(
                          child: AtIcon(
                            AtIcons.close,
                            size: 18,
                            color: at.ink2,
                          ),
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 6),
                ],
              ),
            ),
          if (onAdd != null)
            Padding(
              padding: const EdgeInsets.only(left: 40),
              child: Align(
                alignment: Alignment.centerLeft,
                child: AtLink(
                  l10n.askAddOption,
                  onPaper: true,
                  onPressed: enabled ? onAdd : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A, B, C, D in a small çini coin on the paper, the way the options will
/// look when answered.
class _OptionLetter extends StatelessWidget {
  const _OptionLetter({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: at.hue(AtHue.cini).paper,
      ),
      child: Text(
        String.fromCharCode(0x41 + index),
        textScaler: TextScaler.noScaling,
        style: AtType.cap.copyWith(fontWeight: FontWeight.w600, color: at.ink),
      ),
    );
  }
}
