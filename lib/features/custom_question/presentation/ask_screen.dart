import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../play/presentation/play_format.dart';
import '../../premium/data/entitlement_repository.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../data/custom_question_repository.dart';
import '../domain/custom_question.dart';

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
    // The two of you as everywhere else: database photos, initials only
    // when there is no photo.
    final myImage = ref.watch(myAvatarImageProvider);
    final partnerImage = ref.watch(partnerAvatarImageProvider);

    final Widget sheet;
    if (!connected) {
      sheet = _QuestionSheet(
        myName: myName,
        partnerName: null,
        myImage: myImage,
        tilt: -0.012,
        child: _SheetMessage(
          sample: l10n.askLockedSample,
          message: l10n.askPartnerRequired,
        ),
      );
    } else if (entitlement.isLoading) {
      sheet = SkeletonBox.lines(3);
    } else if (entitlement.hasError) {
      sheet = ErrorState(
        message: mapError(entitlement.error!).message(l10n),
        onRetry: () => ref.invalidate(entitlementProvider),
      );
    } else if (!premium) {
      sheet = _QuestionSheet(
        myName: myName,
        partnerName: partnerName,
        myImage: myImage,
        partnerImage: partnerImage,
        tilt: -0.012,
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
        myName: myName,
        partnerName: partnerName,
        myImage: myImage,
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
        ? AtchaButton.primary(
            label: l10n.todayInvite,
            icon: AtchaIcons.link,
            onPressed: () => context.push(Routes.connect),
          )
        : canWrite
        ? AtchaButton.primary(
            label: l10n.askSend,
            icon: AtchaIcons.send,
            loading: _sending,
            onPressed: _draft.isValid && !_sending ? _send : null,
          )
        : !premium && !entitlement.isLoading && !entitlement.hasError
        ? AtchaButton.primary(
            label: l10n.askExplorePremium,
            icon: AtchaIcons.premium,
            onPressed: () async {
              await context.push(Routes.premium(source: 'custom_question'));
              if (mounted) ref.invalidate(entitlementProvider);
            },
          )
        : null;

    return AtchaPage(
      notice: _error,
      bottom: action,
      onRefresh: () async {
        ref.invalidate(askedQuestionsProvider);
        await ref.read(askedQuestionsProvider.future);
      },
      children: [
        AtchaPageTitle(
          title: l10n.askTitle,
          lead: connected ? l10n.askLead : l10n.askSoloLead,
        ),
        const SizedBox(height: AtchaSpace.x2l),
        sheet,
        if (canWrite) ...[
          const SizedBox(height: AtchaSpace.x2l),
          Text(
            l10n.askFormatLabel,
            style: context.type.headline.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
          const SizedBox(height: AtchaSpace.md),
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
            const SizedBox(height: AtchaSpace.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  AtchaIcons.info,
                  size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                  color: context.colors.textSecondary,
                ),
                const SizedBox(width: AtchaSpace.sm),
                Expanded(
                  child: Text(
                    l10n.askInvalid,
                    style: context.type.footnote.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
        if (connected) ...[
          const SizedBox(height: AtchaSpace.x3l),
          Semantics(
            header: true,
            child: Text(
              l10n.askRecent,
              style: context.type.title3.copyWith(
                color: context.colors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: AtchaSpace.md),
          ...questions.when(
            loading: () => [SkeletonBox.lines(3)],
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
                      style: context.type.callout.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ]
                : [
                    for (final (i, row) in rows.indexed)
                      _AskedRow(
                        prompt: row.item.prompt.resolve(locale),
                        askerName: row.askedByMe ? myName : partnerName,
                        askerImage: row.askedByMe ? myImage : partnerImage,
                        askedByMe: row.askedByMe,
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
/// circle, an arrow, theirs ("Emre için"), and a speech balloon bleeding
/// off the corner. Without a partner, their place is a waiting ring.
class _QuestionSheet extends StatelessWidget {
  const _QuestionSheet({
    required this.myName,
    required this.partnerName,
    required this.child,
    this.tilt = 0,
    this.myImage,
    this.partnerImage,
  });

  final String myName;
  final String? partnerName;
  final ImageProvider? myImage;
  final ImageProvider? partnerImage;
  final Widget child;
  final double tilt;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PaperCard(
          tilt: tilt,
          stack: 1,
          padding: const EdgeInsets.fromLTRB(
            AtchaSpace.xl,
            AtchaSpace.xl,
            AtchaSpace.xl,
            AtchaSpace.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Avatar(
                    key: const ValueKey('ask-avatar-me'),
                    initial: myName,
                    image: myImage,
                    size: AtchaSpace.x2l,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AtchaSpace.xs,
                    ),
                    child: Icon(
                      AtchaIcons.forward,
                      size: AtchaIcons.sizeSmall,
                      color: colors.onPaperTertiary,
                    ),
                  ),
                  Avatar(
                    key: const ValueKey('ask-avatar-partner'),
                    initial: partnerName,
                    image: partnerImage,
                    role: AvatarRole.partner,
                    waiting: partnerName == null,
                    size: AtchaSpace.x2l,
                  ),
                  const SizedBox(width: AtchaSpace.sm),
                  if (partnerName != null)
                    Flexible(
                      child: Text(
                        l10n.askFor(partnerName!),
                        style: type.subhead.copyWith(
                          color: colors.roseDeep,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  // Room for the balloon in the corner.
                  const SizedBox(width: AtchaSpace.x4l),
                ],
              ),
              const SizedBox(height: AtchaSpace.lg),
              child,
            ],
          ),
        ),
        const Positioned(
          right: AtchaSpace.lg,
          top: AtchaSpace.lg,
          child: SizedBox(
            width: 48,
            height: 48,
            child: AtchaArt(AtchaArtwork.customQuestion, maxHeight: 48),
          ),
        ),
      ],
    );
  }
}

/// Where you write: bare ink on the paper, the question-sized type, the
/// count in the corner.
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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final style = type.title3.copyWith(color: colors.onPaper);
    return Column(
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
          cursorColor: colors.wine700,
          decoration: atchaBareInputDecoration(
            context,
            hint: hint,
          ).copyWith(hintStyle: style.copyWith(color: colors.onPaperTertiary)),
          onChanged: onChanged,
        ),
        const SizedBox(height: AtchaSpace.sm),
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final used = controller.text.characters.length;
            return Semantics(
              label: l10n.charactersRemaining(askPromptMax - used),
              excludeSemantics: true,
              child: Text(
                '$used / $askPromptMax',
                textAlign: TextAlign.end,
                style: type
                    .tabular(type.caption)
                    .copyWith(color: colors.onPaperTertiary),
              ),
            );
          },
        ),
      ],
    );
  }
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
    final colors = context.colors;
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            sample,
            style: type.title3.copyWith(
              color: colors.onPaper.withValues(alpha: 0.38),
            ),
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        Divider(height: 1, color: colors.paperBorder),
        const SizedBox(height: AtchaSpace.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                premium ? AtchaIcons.sparkleFill : AtchaIcons.link,
                size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                color: premium
                    ? Color.lerp(colors.champagne, colors.onPaper, 0.45)
                    : colors.onPaperSecondary,
              ),
            ),
            const SizedBox(width: AtchaSpace.sm),
            Expanded(
              child: Text(
                message,
                style: type.subhead.copyWith(color: colors.onPaperSecondary),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Three kinds of question as three small cards: a question of your own
/// (written, options or one of two, picked as small chips below), a
/// Kaç Kalp? statement, or a Sırala list. The chosen one becomes paper.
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
        (AskFormat.text, l10n.askKindQuestion, AtchaIcons.stepAnswer),
        (AskFormat.hearts, l10n.askKindHearts, AtchaIcons.heart),
        (AskFormat.rank, l10n.askKindRank, AtchaIcons.steps),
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
        if (stacked)
          for (final (i, tile) in tiles.indexed) ...[
            if (i > 0) const SizedBox(height: AtchaSpace.sm),
            tile,
          ]
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, tile) in tiles.indexed) ...[
                if (i > 0) const SizedBox(width: AtchaSpace.sm),
                Expanded(child: tile),
              ],
            ],
          ),
        AnimatedSize(
          duration: context.motion.base,
          curve: context.motion.curve,
          alignment: Alignment.topCenter,
          child: !question
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: AtchaSpace.md),
                  child: Wrap(
                    spacing: AtchaSpace.sm,
                    runSpacing: AtchaSpace.sm,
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

/// How a question of your own is answered: a small pill.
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
    final colors = context.colors;
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: label,
      excludeChildSemantics: true,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.md,
          vertical: AtchaSpace.sm + 4,
        ),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.pillAll,
          color: selected
              ? colors.rose.withValues(alpha: 0.22)
              : colors.textPrimary.withValues(
                  alpha: state.highlighted ? 0.1 : 0.05,
                ),
          border: Border.all(
            color: selected ? colors.rose : colors.glassBorder,
          ),
        ),
        child: Text(
          label,
          style: context.type.footnote.copyWith(
            color: colors.textPrimary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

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
  final IconData icon;
  final bool selected;
  final VoidCallback? onPressed;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    final ink = selected ? colors.onPaper : colors.textPrimary;
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: label,
      excludeChildSemantics: true,
      builder: (context, state) => AnimatedContainer(
        duration: motion.base,
        curve: motion.curve,
        constraints: const BoxConstraints(
          minHeight: AtchaSpace.x5l + AtchaSpace.sm,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.sm,
          vertical: AtchaSpace.md,
        ),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.mdAll,
          color: selected
              ? colors.paper
              : colors.textPrimary.withValues(
                  alpha: state.highlighted ? 0.1 : 0.05,
                ),
          border: Border.all(
            color: selected ? colors.paperBorder : colors.glassBorder,
          ),
          boxShadow: selected ? colors.paperShadow : null,
        ),
        child: horizontal
            ? Row(
                children: [
                  Icon(
                    selected ? AtchaIcons.fillOf(icon) : icon,
                    size: AtchaIcons.scaled(context, AtchaIcons.size),
                    color: selected ? colors.roseDeep : colors.textSecondary,
                  ),
                  const SizedBox(width: AtchaSpace.md),
                  Expanded(
                    child: Text(
                      label,
                      style: context.type.footnote.copyWith(
                        color: ink,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    selected ? AtchaIcons.fillOf(icon) : icon,
                    size: AtchaIcons.scaled(context, AtchaIcons.size),
                    color: selected ? colors.roseDeep : colors.textSecondary,
                  ),
                  const SizedBox(height: AtchaSpace.sm),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: context.type.footnote.copyWith(
                      color: ink,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

enum _AskStatus { yourTurn, waiting, revealed }

/// One question between you: who asked it (their circle), the question,
/// and where it stands. No card; hairlines between.
class _AskedRow extends StatelessWidget {
  const _AskedRow({
    required this.prompt,
    required this.askerName,
    required this.askedByMe,
    required this.status,
    this.askerImage,
    required this.last,
    required this.onPressed,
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
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final (statusLabel, statusColor, statusIcon) = switch (status) {
      _AskStatus.yourTurn => (
        l10n.askYourTurn,
        colors.rose,
        AtchaIcons.stepAnswer,
      ),
      _AskStatus.waiting => (
        l10n.askWaiting,
        colors.textTertiary,
        AtchaIcons.waiting,
      ),
      _AskStatus.revealed => (
        l10n.askRevealed,
        colors.sage,
        AtchaIcons.success,
      ),
    };
    final asker = askedByMe
        ? l10n.askAskedByYou
        : l10n.askAskedByPartner(askerName);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: '$asker. $prompt. $statusLabel',
      excludeChildSemantics: true,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Container(
        padding: const EdgeInsets.symmetric(vertical: AtchaSpace.lg),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: colors.borderSubtle),
            bottom: last
                ? BorderSide(color: colors.borderSubtle)
                : BorderSide.none,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Avatar(
              initial: askerName,
              image: askerImage,
              role: askedByMe ? AvatarRole.you : AvatarRole.partner,
              size: AtchaSpace.x2l,
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    asker,
                    style: type.caption.copyWith(color: colors.textTertiary),
                  ),
                  const SizedBox(height: AtchaSpace.xxs),
                  Text(
                    prompt,
                    style: type.headline.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: AtchaSpace.sm),
                  Row(
                    children: [
                      Icon(
                        statusIcon,
                        size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                        color: statusColor,
                      ),
                      const SizedBox(width: AtchaSpace.xs),
                      Flexible(
                        child: Text(
                          statusLabel,
                          style: type.footnote.copyWith(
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
            const SizedBox(width: AtchaSpace.sm),
            Padding(
              padding: const EdgeInsets.only(top: AtchaSpace.lg),
              child: Icon(
                AtchaIcons.chevron,
                size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                color: colors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The options, written on the question's own paper below a hairline, the
/// way your partner will read them: a letter coin and your words on each
/// ruled line, the last one removable, a quiet "Seçenek ekle" under them.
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
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final rule = colors.onPaper.withValues(alpha: 0.1);
    final style = type.bodyStrong.copyWith(color: colors.onPaper);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AtchaSpace.sm),
        for (final (i, controller) in controllers.indexed)
          Container(
            constraints: const BoxConstraints(minHeight: AtchaSpace.x3l),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: rule)),
            ),
            child: Row(
              children: [
                _OptionLetter(index: i),
                const SizedBox(width: AtchaSpace.md),
                Expanded(
                  child: TextField(
                    controller: controller,
                    enabled: enabled,
                    maxLength: askOptionMax,
                    maxLengthEnforcement: MaxLengthEnforcement.enforced,
                    minLines: 1,
                    maxLines: null,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: i == controllers.length - 1
                        ? TextInputAction.done
                        : TextInputAction.next,
                    style: style,
                    cursorColor: colors.wine700,
                    decoration:
                        atchaBareInputDecoration(
                          context,
                          hint: l10n.askOption(i + 1),
                        ).copyWith(
                          hintStyle: type.body.copyWith(
                            color: colors.onPaperTertiary,
                          ),
                        ),
                    onChanged: (_) => onChanged(),
                  ),
                ),
                if (i == controllers.length - 1 && onRemoveLast != null)
                  AtchaIconButton(
                    icon: AtchaIcons.close,
                    semanticLabel: l10n.askRemoveOption,
                    size: AtchaSpace.x2l,
                    onPressed: enabled ? onRemoveLast : null,
                  ),
              ],
            ),
          ),
        if (onAdd != null)
          AtchaPressable(
            onPressed: enabled ? onAdd : null,
            semanticLabel: l10n.askAddOption,
            excludeChildSemantics: true,
            builder: (context, state) => Container(
              constraints: const BoxConstraints(minHeight: AtchaSpace.x3l),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: rule)),
              ),
              child: Row(
                children: [
                  Container(
                    width: AtchaSpace.xl + AtchaSpace.xs,
                    height: AtchaSpace.xl + AtchaSpace.xs,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colors.roseDeep.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Icon(
                      AtchaIcons.add,
                      size: AtchaIcons.sizeSmall,
                      color: colors.roseDeep,
                    ),
                  ),
                  const SizedBox(width: AtchaSpace.md),
                  Text(
                    l10n.askAddOption,
                    style: type.subhead.copyWith(
                      color: colors.roseDeep,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// A, B, C, D in a small wine coin on the paper, the way the options will
/// look when answered.
class _OptionLetter extends StatelessWidget {
  const _OptionLetter({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: AtchaSpace.xl + AtchaSpace.xs,
      height: AtchaSpace.xl + AtchaSpace.xs,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.onPaper.withValues(alpha: 0.08),
      ),
      child: Text(
        String.fromCharCode(0x41 + index),
        textScaler: TextScaler.noScaling,
        style: context.type.caption.copyWith(
          color: colors.roseDeep,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
