import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/router.dart';
import '../../core/supabase/failure.dart';
import '../../core/time/clock.dart';
import '../../design/art/art.dart';
import '../../design/design.dart';
import '../memories/data/photo_picker.dart';
import '../memories/data/photo_processor.dart';
import '../memories/presentation/widgets/busy_button.dart';
import '../question/presentation/widgets/session_faces.dart';
import '../session/presentation/session_controller.dart';
import 'capsule_data.dart';
import 'capsule_nudge.dart' show capsuleStagesProvider;
import 'capsule_topics.dart';

/// Zaman kapsülü: a letter to the two of you later. Up to 1,000 characters
/// and one photo, sealed for 30 days to 2 years. Sealed means sealed: no
/// edit, nobody reads it (you neither) until the day, then you open it
/// together and it becomes a memory.
class CapsuleScreen extends ConsumerStatefulWidget {
  const CapsuleScreen({
    super.key,
    this.write = false,
    this.topic,
    this.momentTitle,
    this.momentPrompt,
  });

  /// Opened from a nudge: straight to writing, with [topic] (an index of
  /// [capsuleTopicsTr]) chosen.
  final bool write;
  final int? topic;

  /// The moment's own topic (e.g. this week's quiz winner), offered first.
  final String? momentTitle;
  final String? momentPrompt;

  @override
  ConsumerState<CapsuleScreen> createState() => _CapsuleScreenState();
}

class _CapsuleScreenState extends ConsumerState<CapsuleScreen> {
  final _body = TextEditingController();
  final _ownTopic = TextEditingController();

  /// The chosen topic: an index of [capsuleTopicsTr], -1 for your own, -2 for
  /// the moment's topic, null for none.
  int? _topic;
  DateTime? _opensOn;
  Uint8List? _photoPreview;
  ProcessedPhoto? _photo;
  bool _busy = false;
  String? _notice;
  var _writing = false;

  @override
  void initState() {
    super.initState();
    _writing = widget.write;
    final t = widget.topic;
    _topic = _moment != null
        ? -2
        : t != null && t >= 0 && t < capsuleTopicsTr.length
        ? t
        : null;
  }

  @override
  void dispose() {
    _body.dispose();
    _ownTopic.dispose();
    super.dispose();
  }

  (String, String)? get _moment {
    final title = widget.momentTitle?.trim();
    final prompt = widget.momentPrompt?.trim();
    return title == null || title.isEmpty || prompt == null || prompt.isEmpty
        ? null
        : (title, prompt);
  }

  /// The topic's title, written at the top of the letter.
  String? get _topicTitle {
    final t = _topic;
    if (t == null) return null;
    if (t == -2) return _moment?.$1;
    if (t == -1) {
      final own = _ownTopic.text.trim();
      return own.isEmpty ? null : own;
    }
    return capsuleTopicsTr[t].$1;
  }

  Future<void> _guard(Future<void> Function() run) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await run();
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickPhoto() => _guard(() async {
    try {
      final raw = await ref.read(photoPickerProvider).pick(limit: 1);
      if (raw.isEmpty) return;
      final processed = await ref
          .read(photoProcessorProvider)
          .process(raw.first);
      if (mounted) {
        setState(() {
          _photo = processed;
          _photoPreview = processed.bytes;
        });
      }
    } on PhotoPermissionDenied {
      if (mounted) setState(() => _notice = context.l10n.profilePhotoDenied);
    } on PhotoProcessingException {
      if (mounted) setState(() => _notice = context.l10n.memoryPhotoUnreadable);
    }
  });

  Future<void> _seal() async {
    final l10n = context.l10n;
    final opensOn = _opensOn;
    final session = ref.read(sessionProvider).value;
    final couple = session?.couple?.id;
    final written = _body.text.trim();
    if (opensOn == null || couple == null || written.isEmpty) return;
    // The topic heads the letter (when it fits), so the day it opens you
    // both see what it was about.
    final head = _topicTitle;
    final text =
        head != null &&
            head.length + 2 + written.length <= CapsuleRules.maxChars
        ? '$head\n\n$written'
        : written;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final ok = await showAtchaConfirm(
      context,
      title: l10n.capsuleSealConfirmTitle,
      message: l10n.capsuleSealConfirmBody(
        DateFormat.yMMMMd(locale).format(opensOn),
      ),
      confirmLabel: l10n.capsuleSealButton,
    );
    if (!ok || !mounted) return;
    await _guard(() async {
      await ref
          .read(capsuleRepositoryProvider)
          .seal(coupleId: couple, body: text, opensOn: opensOn, photo: _photo);
      ref.invalidate(capsuleStateProvider);
      if (mounted) {
        setState(() {
          _writing = false;
          _body.clear();
          _ownTopic.clear();
          _topic = null;
          _photo = null;
          _photoPreview = null;
          _opensOn = null;
        });
      }
    });
  }

  Future<void> _delete(CapsuleInfo c) async {
    final l10n = context.l10n;
    final ok = await showAtchaConfirm(
      context,
      title: l10n.capsuleDeleteConfirmTitle,
      message: l10n.capsuleDeleteConfirmBody,
      confirmLabel: l10n.capsuleDelete,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await _guard(() async {
      await ref.read(capsuleRepositoryProvider).delete(c.id);
      ref.invalidate(capsuleStateProvider);
    });
  }

  Future<void> _open(CapsuleInfo c) => _guard(() async {
    final title = context.l10n.capsuleMemoryTitle;
    final result = await ref.read(capsuleRepositoryProvider).open(c.id, title);
    ref.invalidate(capsuleStateProvider);
    if (!mounted) return;
    final id = result.openedId;
    if (id != null) unawaited(context.push(Routes.memory(id)));
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(capsuleStateProvider);
    final session = ref.watch(sessionProvider).value;
    final partnerName = session?.partner?.firstName.isNotEmpty == true
        ? session!.partner!.firstName
        : l10n.partnerFallbackName;
    final state = async.value;
    final ready = state?.anyReady ?? false;
    return AtPage(
      title: l10n.capsuleMemoryTitle,
      notice:
          _notice ??
          (async.hasError ? mapError(async.error!).message(l10n) : null),
      children: [
        _Intro(ready: ready),
        const SizedBox(height: 24),
        if (state == null)
          const SkeletonBox(
            height: 160,
            radius: BorderRadius.all(Radius.circular(22)),
          )
        else ...[
          // Writing is possible: the way to it stands first, in view.
          if (state.canWrite && !_writing) ...[
            AtButton(
              key: const ValueKey('capsule-write'),
              label: l10n.capsuleWrite,
              icon: AtIcons.edit,
              onPressed: () => setState(() => _writing = true),
            ),
            const SizedBox(height: 28),
          ],
          if (state.sealed.isNotEmpty) ...[
            _SealedList(
              capsules: state.sealed,
              today: state.today,
              partnerName: partnerName,
              busy: _busy,
              onOpen: _open,
              onDelete: _delete,
            ),
            const SizedBox(height: 28),
          ],
          if (state.canWrite && _writing)
            _Composer(
              body: _body,
              topic: _topic,
              moment: _moment,
              stages: ref.watch(capsuleStagesProvider),
              ownTopic: _ownTopic,
              onTopic: (t) => setState(() => _topic = t),
              opensOn: _opensOn,
              photo: _photoPreview,
              busy: _busy,
              today: ref.watch(clockProvider)(),
              relationshipStart: session?.couple?.relationshipStart,
              onDate: (d) => setState(() => _opensOn = d),
              onPhoto: _pickPhoto,
              onRemovePhoto: () => setState(() {
                _photo = null;
                _photoPreview = null;
              }),
              onChanged: () => setState(() {}),
              onSeal: _seal,
            ),
          if (state.opened.isNotEmpty) ...[
            AtSectionHeader(l10n.capsuleOpenedTitle, top: 36, bottom: 4),
            for (final o in state.opened)
              AtRow(
                key: ValueKey('capsule-opened-${o.id}'),
                hue: AtHue.lav,
                object: 'letter',
                title: o.mine
                    ? l10n.capsuleWroteMine
                    : l10n.capsuleWrotePartner(partnerName),
                meta: l10n.capsuleOpenedDetail,
                onPressed: () => context.push(Routes.memory(o.id)),
              ),
          ],
          const _LitInterlude(),
        ],
      ],
    );
  }
}

/// The page's own paper: what a capsule is, with its letter stuck on the
/// corner (open once the day has come).
class _Intro extends StatelessWidget {
  const _Intro({required this.ready});

  final bool ready;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    return LayoutBuilder(
      builder: (context, c) => Padding(
        padding: const EdgeInsets.only(top: 14),
        child: AtPaper(
          width: c.maxWidth,
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
          tapes: const [AtTapeSpec(AtHue.lav, left: 28, tilt: -4)],
          over: [
            Positioned(
              right: -6,
              top: -30,
              child: AtSticker(
                tilt: 8,
                child: AtObject(
                  ready ? 'star' : 'letter',
                  ready ? AtHue.saffron : AtHue.lav,
                ),
              ),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AtEyebrow(l10n.capsuleEyebrow, onPaper: true),
              const SizedBox(height: 6),
              Semantics(
                header: true,
                child: Text.rich(
                  atRich(
                    l10n.capsuleBoardTitle,
                    AtType.h2.copyWith(color: at.ink),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.capsuleLead,
                style: AtType.small.copyWith(color: at.ink2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Every sealed capsule of both of you, the soonest first: whose it is (a
/// face and a name) and the day it opens. Never what it says. One that may
/// be opened today carries the button; your own can still be deleted.
class _SealedList extends ConsumerWidget {
  const _SealedList({
    required this.capsules,
    required this.today,
    required this.partnerName,
    required this.busy,
    required this.onOpen,
    required this.onDelete,
  });

  final List<CapsuleInfo> capsules;
  final DateTime today;
  final String partnerName;
  final bool busy;
  final ValueChanged<CapsuleInfo> onOpen;
  final ValueChanged<CapsuleInfo> onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      key: const ValueKey('capsule-sealed-list'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AtEyebrow(l10n.capsuleSealedListTitle),
        const SizedBox(height: 14),
        for (final (i, c) in capsules.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          _SealedRow(
            key: ValueKey(c.mine ? 'capsule-mine' : 'capsule-partner'),
            face: SessionFace(partner: !c.mine, size: 44, onPaper: true),
            title: c.mine
                ? l10n.capsuleWroteMine
                : l10n.capsuleWrotePartner(partnerName),
            when: c.ready
                ? l10n.capsuleOpensToday
                : c.opensOn == null
                ? ''
                : l10n.capsuleOpensAt(capsuleOpensDay(c.opensOn!, today)),
            ready: c.ready,
            action: c.ready
                ? BusyAtButton(
                    key: ValueKey(
                      c.mine ? 'capsule-open-mine' : 'capsule-open-partner',
                    ),
                    label: c.mine
                        ? l10n.capsuleOpenMine
                        : l10n.capsuleOpenPartner(partnerName),
                    busy: busy,
                    onPressed: busy ? null : () => onOpen(c),
                  )
                : null,
            // Your own, before its day, can still be taken back: the whole
            // row opens its menu (and deleting asks first).
            onMore: c.mine && !c.ready && !busy
                ? () => _more(context, () => onDelete(c))
                : null,
          ),
        ],
      ],
    );
  }
}

class _SealedRow extends StatelessWidget {
  const _SealedRow({
    super.key,
    required this.face,
    required this.title,
    required this.when,
    required this.ready,
    this.action,
    this.onMore,
  });

  final Widget face;
  final String title;
  final String when;
  final bool ready;
  final Widget? action;

  /// Your own unopened capsule: the whole row opens its menu (deleting it).
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final more = onMore;
    Widget paper(bool pressed) => AtPaper(
      stitched: false,
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  container: more == null,
                  label: more == null ? '$title. $when' : null,
                  child: ExcludeSemantics(
                    child: Row(
                      children: [
                        face,
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: AtType.rowTitle.copyWith(color: at.ink),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                when,
                                style: AtType.small.copyWith(
                                  color: ready
                                      ? at.hue(AtHue.nar).deep
                                      : at.ink2,
                                  fontWeight: ready ? FontWeight.w600 : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (more != null)
                // The row itself is the button; the dots only say so.
                ExcludeSemantics(
                  child: Container(
                    width: 36,
                    height: 36,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: at.ink.withValues(alpha: pressed ? .1 : .05),
                    ),
                    child: Center(
                      child: AtIcon(AtIcons.more, size: 20, color: at.ink2),
                    ),
                  ),
                )
              else
                const SizedBox(width: 10),
              ExcludeSemantics(
                child: AtObject(
                  ready ? 'star' : 'letter',
                  ready ? AtHue.saffron : AtHue.lav,
                  size: 40,
                ),
              ),
            ],
          ),
          if (action case final a?) ...[const SizedBox(height: 12), a],
        ],
      ),
    );
    if (more == null) return paper(false);
    return AtchaPressable(
      key: const ValueKey('capsule-more'),
      onPressed: more,
      semanticLabel: '$title. $when',
      semanticHint: context.l10n.capsuleMore,
      excludeChildSemantics: true,
      pressScale: context.motion.pressScaleSubtle,
      borderRadius: BorderRadius.circular(22),
      builder: (context, state) => paper(state.highlighted),
    );
  }
}

/// Your own capsule's menu: deleting it (which asks once more).
Future<void> _more(BuildContext context, VoidCallback onDelete) async {
  final l10n = context.l10n;
  final delete = await showAtchaBottomSheet<bool>(
    context,
    title: l10n.capsuleOpenedMine,
    builder: (c) => Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: AtButton(
        key: const ValueKey('capsule-delete'),
        label: l10n.capsuleDelete,
        kind: AtButtonKind.ghost,
        icon: AtIcons.trash,
        onPressed: () => Navigator.of(c).pop(true),
      ),
    ),
  );
  if (delete ?? false) onDelete();
}

/// The page's closing couple, with a soft light under them on the wine so
/// the figures do not sink into it.
class _LitInterlude extends StatelessWidget {
  const _LitInterlude();

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          // Fades out inside its own box: no edge where the box ends.
          center: const Alignment(0, .15),
          radius: .42,
          colors: [
            at.ivory.withValues(alpha: at.sun ? 0 : .16),
            at.ivory.withValues(alpha: 0),
          ],
        ),
      ),
      child: const LoveInterlude(LoveSpot.capsule),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.body,
    required this.topic,
    required this.moment,
    this.stages = const [],
    required this.ownTopic,
    required this.onTopic,
    required this.opensOn,
    required this.photo,
    required this.busy,
    required this.today,
    required this.relationshipStart,
    required this.onDate,
    required this.onPhoto,
    required this.onRemovePhoto,
    required this.onChanged,
    required this.onSeal,
  });

  final TextEditingController body;
  final int? topic;
  final (String, String)? moment;

  /// The couple's relationship stages (for the stage topics).
  final List<String> stages;
  final TextEditingController ownTopic;
  final ValueChanged<int?> onTopic;
  final DateTime? opensOn;
  final Uint8List? photo;
  final bool busy;
  final DateTime today;
  final DateTime? relationshipStart;
  final ValueChanged<DateTime> onDate;
  final VoidCallback onPhoto;
  final VoidCallback onRemovePhoto;
  final VoidCallback onChanged;
  final VoidCallback onSeal;

  DateTime _day(int plus) {
    final d = DateTime(today.year, today.month, today.day);
    return d.add(Duration(days: plus));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final anniversary = nextAnniversary(relationshipStart, today);
    final presets = <(String, DateTime)>[
      (l10n.capsulePresetMonths(1), _day(CapsuleRules.minDays)),
      (l10n.capsulePresetMonths(3), _day(91)),
      (l10n.capsulePresetMonths(6), _day(183)),
      (l10n.capsulePresetYear, _day(365)),
      if (anniversary != null) (l10n.capsulePresetAnniversary, anniversary),
    ];
    final ready = body.text.trim().isNotEmpty && opensOn != null;
    // Four suggestions (the chosen one among them), then your own.
    // The day's suggestion first (a stage topic every other day), then the
    // next ones of what this couple is offered.
    final mine = capsuleTopicsFor(stages);
    final first = capsuleTopicFor(today, stages: stages);
    final start = mine.indexOf(first);
    final shown = <int>{
      if (topic != null && topic! >= 0) topic!,
      for (var k = 0; k < mine.length && k < 6; k++)
        mine[(start + k) % mine.length],
    }.take(moment == null ? 4 : 3).toList();
    final chosen = topic == -2
        ? moment
        : topic != null && topic! >= 0
        ? capsuleTopicsTr[topic!]
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AtEyebrow(l10n.capsuleTopicLabel),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (moment case final m?)
              AtChip(
                m.$1,
                key: const ValueKey('capsule-topic-moment'),
                hue: AtHue.rose,
                on: topic == -2,
                onPressed: busy ? null : () => onTopic(topic == -2 ? null : -2),
              ),
            for (final i in shown)
              AtChip(
                capsuleTopicsTr[i].$1,
                key: ValueKey('capsule-topic-$i'),
                hue: AtHue.rose,
                on: topic == i,
                onPressed: busy ? null : () => onTopic(topic == i ? null : i),
              ),
            AtChip(
              l10n.capsuleTopicOwn,
              key: const ValueKey('capsule-topic-own'),
              hue: AtHue.rose,
              on: topic == -1,
              onPressed: busy ? null : () => onTopic(topic == -1 ? null : -1),
            ),
          ],
        ),
        if (chosen != null) ...[
          const SizedBox(height: 12),
          Container(
            key: const ValueKey('capsule-topic-prompt'),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: at.ivory.withValues(alpha: .06),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              chosen.$2,
              style: AtType.body.copyWith(color: at.ivory, height: 1.4),
            ),
          ),
        ],
        if (topic == -1) ...[
          const SizedBox(height: 12),
          AtField(
            key: const ValueKey('capsule-topic-own-field'),
            controller: ownTopic,
            onPaper: false,
            maxLength: 40,
            semanticLabel: l10n.capsuleTopicOwnHint,
            hint: l10n.capsuleTopicOwnHint,
            textCapitalization: TextCapitalization.sentences,
            enabled: !busy,
            onChanged: (_) => onChanged(),
          ),
        ],
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            l10n.capsuleBodyLabel,
            style: AtType.cap.copyWith(color: at.ivory2),
          ),
        ),
        AtField(
          key: const ValueKey('capsule-body'),
          controller: body,
          onPaper: false,
          maxLength: CapsuleRules.maxChars,
          semanticLabel: l10n.capsuleBodyLabel,
          hint: l10n.capsuleBodyHint,
          minLines: 6,
          maxLines: 14,
          textCapitalization: TextCapitalization.sentences,
          enabled: !busy,
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: 6),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Text(
            '${body.text.characters.length} / ${CapsuleRules.maxChars}',
            style: AtType.cap.copyWith(color: at.ivory3),
          ),
        ),
        const SizedBox(height: 14),
        if (photo != null)
          Stack(
            alignment: Alignment.topRight,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.memory(
                  photo!,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: AtIconButton(
                  AtIcons.close,
                  semanticLabel: l10n.capsulePhotoRemove,
                  onPressed: busy ? null : onRemovePhoto,
                ),
              ),
            ],
          )
        else
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AtButton(
              key: const ValueKey('capsule-photo'),
              label: l10n.capsulePhotoAdd,
              kind: AtButtonKind.ghost,
              small: true,
              expand: false,
              icon: AtIcons.camera,
              onPressed: busy ? null : onPhoto,
            ),
          ),
        const SizedBox(height: 28),
        AtEyebrow(l10n.capsuleOpensLabel),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (label, d) in presets)
              AtChip(
                label,
                key: ValueKey('capsule-preset-${d.toIso8601String()}'),
                hue: AtHue.lav,
                on: opensOn == d,
                onPressed: busy ? null : () => onDate(d),
              ),
            AtChip(
              l10n.capsulePresetPick,
              key: const ValueKey('capsule-preset-pick'),
              hue: AtHue.lav,
              on: opensOn != null && !presets.any((p) => p.$2 == opensOn),
              onPressed: busy
                  ? null
                  : () async {
                      final picked = await showAtchaDatePicker(
                        context,
                        title: l10n.capsuleDatePickerTitle,
                        initial: opensOn ?? _day(365),
                        first: _day(CapsuleRules.minDays),
                        last: _day(CapsuleRules.maxDays),
                      );
                      if (picked != null) onDate(picked);
                    },
            ),
          ],
        ),
        if (opensOn != null) ...[
          const SizedBox(height: 10),
          Text(
            l10n.capsuleOpensOn(DateFormat.yMMMMd(locale).format(opensOn!)),
            key: const ValueKey('capsule-chosen-date'),
            style: AtType.small.copyWith(color: at.ivory2),
          ),
        ],
        const SizedBox(height: 28),
        BusyAtButton(
          key: const ValueKey('capsule-seal'),
          label: l10n.capsuleSealButton,
          kind: AtButtonKind.canvas,
          icon: AtIcons.stamp,
          busy: busy,
          onPressed: busy || !ready ? null : onSeal,
        ),
      ],
    );
  }
}
