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
import '../session/presentation/session_controller.dart';
import 'capsule_data.dart';

/// Zaman kapsülü: a letter to the two of you later. Up to 1,000 characters
/// and one photo, sealed for 30 days to 2 years. Sealed means sealed: no
/// edit, nobody reads it (you neither) until the day, then you open it
/// together and it becomes a memory.
class CapsuleScreen extends ConsumerStatefulWidget {
  const CapsuleScreen({super.key});

  @override
  ConsumerState<CapsuleScreen> createState() => _CapsuleScreenState();
}

class _CapsuleScreenState extends ConsumerState<CapsuleScreen> {
  final _body = TextEditingController();
  DateTime? _opensOn;
  Uint8List? _photoPreview;
  ProcessedPhoto? _photo;
  bool _busy = false;
  String? _notice;
  var _writing = false;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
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
    final text = _body.text.trim();
    if (opensOn == null || couple == null || text.isEmpty) return;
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
    final locale = Localizations.localeOf(context).toLanguageTag();
    String date(DateTime d) => DateFormat.yMMMMd(locale).format(d);
    final state = async.value;
    final ready = state?.anyReady ?? false;
    return AtPage(
      title: l10n.capsuleEyebrow,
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
          if (state.partner case final p?) ...[
            _Card(
              key: const ValueKey('capsule-partner'),
              eyebrow: p.ready ? l10n.capsuleReadyTitle : l10n.capsuleSealed,
              body: p.ready
                  ? l10n.capsulePartnerReady(partnerName)
                  : l10n.capsulePartnerSealed(
                      partnerName,
                      p.opensOn == null ? '' : date(p.opensOn!),
                    ),
              action: p.ready
                  ? BusyAtButton(
                      key: const ValueKey('capsule-open-partner'),
                      label: l10n.capsuleOpenPartner(partnerName),
                      kind: AtButtonKind.canvas,
                      busy: _busy,
                      onPressed: _busy ? null : () => _open(p),
                    )
                  : null,
            ),
            const SizedBox(height: 14),
          ],
          if (state.mine case final m? when m.sealed)
            _Card(
              key: const ValueKey('capsule-mine'),
              eyebrow: m.ready ? l10n.capsuleReadyTitle : l10n.capsuleSealed,
              body: m.ready
                  ? l10n.capsuleReadyBody
                  : '${l10n.capsuleOpensOn(date(m.opensOn!))} · ${l10n.capsuleDaysLeft(m.daysLeft)}'
                        '${m.hasPhoto ? ' · ${l10n.capsuleHasPhoto}' : ''}',
              action: m.ready
                  ? BusyAtButton(
                      key: const ValueKey('capsule-open-mine'),
                      label: l10n.capsuleOpenMine,
                      kind: AtButtonKind.canvas,
                      busy: _busy,
                      onPressed: _busy ? null : () => _open(m),
                    )
                  : Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: AtLink(
                        l10n.capsuleDelete,
                        key: const ValueKey('capsule-delete'),
                        onPressed: _busy ? null : () => _delete(m),
                      ),
                    ),
            )
          else if (_writing)
            _Composer(
              body: _body,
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
            )
          else
            AtButton(
              key: const ValueKey('capsule-write'),
              label: l10n.capsuleWrite,
              kind: AtButtonKind.canvas,
              icon: AtIcons.edit,
              onPressed: () => setState(() => _writing = true),
            ),
          if (state.opened.isNotEmpty) ...[
            AtSectionHeader(l10n.capsuleOpenedTitle, top: 36, bottom: 4),
            for (final o in state.opened)
              AtRow(
                key: ValueKey('capsule-opened-${o.id}'),
                hue: AtHue.lav,
                object: 'letter',
                title: o.mine
                    ? l10n.capsuleOpenedMine
                    : l10n.capsuleOpenedPartner(partnerName),
                meta: l10n.capsuleOpenedDetail,
                onPressed: () => context.push(Routes.memory(o.id)),
              ),
          ],
          const LoveInterlude(LoveSpot.capsule),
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

class _Card extends StatelessWidget {
  const _Card({
    super.key,
    required this.eyebrow,
    required this.body,
    this.action,
  });

  final String eyebrow;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AtFelt(
      padding: const EdgeInsets.all(20),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AtEyebrow(eyebrow, color: at.hue(AtHue.rose).deep),
          const SizedBox(height: 8),
          Text(body, style: AtType.body.copyWith(color: at.ivory)),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.body,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
