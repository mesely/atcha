import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../memories/presentation/widgets/busy_button.dart';
import '../../question/presentation/answer_text.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../../us/presentation/us_format.dart';
import '../../us/presentation/widgets/biz_sections.dart' show savedKindLabel;
import '../domain/saved_item.dart';
import 'saved_providers.dart';

/// How long a removed card offers "Geri al" before it is gone for good.
const savedUndoWindow = Duration(seconds: 6);

/// Kaydedilenler: the reveals you kept, as a stack of paper cards. Each one
/// holds the question and both answers with your faces; either of you can
/// take one out, with a moment to undo it.
class SavedScreen extends ConsumerStatefulWidget {
  const SavedScreen({super.key});

  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

/// A card taken out a moment ago, still offering undo at its old place.
class _Removed {
  _Removed(this.item, this.index, this.timer);
  final SavedItem item;
  final int index;
  final Timer timer;
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  final Map<String, _Removed> _removed = {};

  @override
  void dispose() {
    for (final r in _removed.values) {
      r.timer.cancel();
    }
    super.dispose();
  }

  Future<void> _unsave(SavedItem saved) async {
    unawaited(AtchaHaptics.light());
    final controller = ref.read(savedItemsProvider.notifier);
    try {
      final index = await controller.unsave(saved);
      if (!mounted) return;
      setState(() {
        _removed[saved.id] = _Removed(
          saved,
          index,
          Timer(savedUndoWindow, () {
            if (mounted) setState(() => _removed.remove(saved.id));
          }),
        );
      });
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          context.l10n.savedRemoved,
          Directionality.of(context),
        ),
      );
    } on Object catch (e) {
      if (mounted) _toastError(e);
    }
  }

  Future<void> _undo(_Removed removed) async {
    removed.timer.cancel();
    setState(() => _removed.remove(removed.item.id));
    try {
      await ref
          .read(savedItemsProvider.notifier)
          .restore(removed.item, removed.index);
    } on Object catch (e) {
      if (mounted) _toastError(e);
    }
  }

  void _toastError(Object e) => Toast.show(
    context,
    mapError(e).message(context.l10n),
    kind: ToastKind.error,
  );

  Future<void> _loadMore() async {
    try {
      await ref.read(savedItemsProvider.notifier).loadMore();
    } on Object catch (e) {
      if (mounted) _toastError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final state = ref.watch(savedItemsProvider);
    final session = ref.watch(sessionProvider).value;
    final you = session?.me.firstName ?? l10n.you;
    final partner = session?.partner?.firstName ?? l10n.partnerFallbackName;
    final yourImage = ref.watch(myAvatarImageProvider);
    final partnerImage = ref.watch(partnerAvatarImageProvider);

    Future<void> refresh() async {
      ref.invalidate(savedItemsProvider);
      await ref
          .read(savedItemsProvider.future)
          .catchError((Object _) => const SavedItemsState());
    }

    final data = state.value;
    final List<Widget> body;
    if (data == null) {
      body = [
        if (state.hasError && !state.isLoading)
          ErrorState(
            message: mapError(state.error!).message(l10n),
            onRetry: () => ref.invalidate(savedItemsProvider),
          )
        else ...[
          for (var i = 0; i < 2; i++) ...[
            const Skeleton(
              child: SkeletonBox(
                height: 260,
                radius: BorderRadius.all(Radius.circular(22)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ],
      ];
    } else if (data.items.isEmpty && _removed.isEmpty) {
      body = [const SizedBox(height: 12), const _EmptyPaper()];
    } else {
      // Cards in order, with each removed one's undo strip at its old place.
      final slots = <Widget>[
        for (final (i, s) in data.items.indexed)
          _SavedCard(
            key: ValueKey(s.id),
            saved: s,
            tilt: i.isEven ? -0.4 : 0.35,
            yourName: you,
            partnerName: partner,
            yourImage: yourImage,
            partnerImage: partnerImage,
            onUnsave: () => _unsave(s),
            onOpen: () => context.push(Routes.answer(s.itemId)),
          ),
      ];
      final pending = _removed.values.toList()
        ..sort((a, b) => a.index.compareTo(b.index));
      for (final r in pending) {
        slots.insert(
          r.index.clamp(0, slots.length),
          _UndoStrip(
            key: ValueKey('undo-${r.item.id}'),
            onUndo: () => _undo(r),
          ),
        );
      }
      body = [
        Text(
          l10n.savedCount(data.items.length),
          style: AtType.cap.copyWith(color: at.ivory3),
        ),
        const SizedBox(height: 18),
        for (final w in slots) ...[w, const SizedBox(height: 28)],
        if (data.hasMore)
          Center(
            child: BusyAtButton(
              label: l10n.savedMore,
              kind: AtButtonKind.ghost,
              small: true,
              expand: false,
              busy: data.loadingMore,
              onPressed: data.loadingMore ? null : _loadMore,
            ),
          ),
      ];
    }

    return AtPage(
      title: l10n.savedTitle,
      onRefresh: refresh,
      children: [
        Text(l10n.savedLead, style: AtType.lead.copyWith(color: at.ivory2)),
        const SizedBox(height: 22),
        ...body,
      ],
    );
  }
}

/// The hue a kept card is taped with, by what it was.
AtHue _hueOf(String kind) => switch (kind) {
  'game' => AtHue.coral,
  'guide' => AtHue.lav,
  'custom' => AtHue.sage,
  _ => AtHue.saffron,
};

/// One kept reveal on paper: what it was and when, the question, both
/// answers with your faces, who kept it, and the way back to it.
class _SavedCard extends StatelessWidget {
  const _SavedCard({
    super.key,
    required this.saved,
    required this.tilt,
    required this.yourName,
    required this.partnerName,
    required this.onUnsave,
    required this.onOpen,
    this.yourImage,
    this.partnerImage,
  });

  final SavedItem saved;
  final double tilt;
  final String yourName;
  final String partnerName;
  final ImageProvider? yourImage;
  final ImageProvider? partnerImage;
  final VoidCallback onUnsave;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final lang = Localizations.localeOf(context).languageCode;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final item = saved.item;
    final mine = saved.mine == null
        ? ''
        : answerText(
            context,
            item,
            saved.mine!.value,
            answererName: yourName,
            otherName: partnerName,
          );
    final theirs = saved.partner == null
        ? ''
        : answerText(
            context,
            item,
            saved.partner!.value,
            answererName: partnerName,
            otherName: yourName,
          );
    final by = saved.savedByMe
        ? l10n.timelineIdeaSavedByMe
        : l10n.timelineIdeaSavedByPartner(partnerName);
    final kind = savedKindLabel(l10n, saved.kind.name);
    final hue = _hueOf(saved.kind.name);
    final date = longDate(
      locale,
      saved.day ?? saved.revealedAt ?? saved.savedAt,
    );

    return AtPaper(
      tilt: tilt,
      padding: const EdgeInsets.fromLTRB(22, 14, 10, 8),
      tapes: [AtTapeSpec(hue, left: 28, tilt: -4)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: AtEyebrow('$kind · $date', onPaper: true)),
              AtchaPressable(
                onPressed: onUnsave,
                semanticLabel: l10n.savedUnsave,
                selected: true,
                excludeChildSemantics: true,
                borderRadius: BorderRadius.circular(24),
                builder: (context, _) => SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(
                    child: AtIcon(
                      AtIcons.bookmark,
                      color: at.ink,
                      blob: 'a',
                      blobColor: at.hue(hue).ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 2),
                Text(
                  item.prompt.resolve(lang),
                  style: AtType.h3.copyWith(
                    fontSize: 22,
                    height: 28 / 22,
                    color: at.ink,
                  ),
                ),
                const SizedBox(height: 16),
                _Voice(
                  name: yourName,
                  fallback: 'assets/atcha/cast/avatar_hilo.webp',
                  image: yourImage,
                  text: mine,
                ),
                const SizedBox(height: 12),
                _Voice(
                  name: partnerName,
                  fallback: 'assets/atcha/cast/avatar_selo.webp',
                  image: partnerImage,
                  text: theirs,
                ),
                const SizedBox(height: 14),
                const _DashedRule(),
              ],
            ),
          ),
          Padding(
            // Inside the stitching.
            padding: const EdgeInsets.only(right: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(by, style: AtType.cap.copyWith(color: at.ink2)),
                ),
                AtLink(l10n.savedOpen, onPressed: onOpen, onPaper: true),
              ],
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

/// One person's answer on a kept card: their round photo, then the words.
class _Voice extends StatelessWidget {
  const _Voice({
    required this.name,
    required this.fallback,
    required this.text,
    this.image,
  });

  final String name;
  final String fallback;
  final String text;
  final ImageProvider? image;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: at.paper2,
            border: Border.all(color: at.paper, width: 2),
            image: DecorationImage(
              image: image ?? AssetImage(fallback),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: AtType.cap.copyWith(color: at.ink2)),
              const SizedBox(height: 2),
              Text(
                text,
                maxLines: 8,
                overflow: TextOverflow.ellipsis,
                style: AtType.body.copyWith(
                  fontSize: 15,
                  height: 22 / 15,
                  color: at.ink,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The dashed rule between the answers and the card's foot.
class _DashedRule extends StatelessWidget {
  const _DashedRule();

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(double.infinity, 2),
    painter: _DashPainter(context.at.ink2.withValues(alpha: .32)),
  );
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, 1), Offset(x + 5, 1), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

/// Nothing kept yet: a taped paper with the pair, and where to start.
class _EmptyPaper extends StatelessWidget {
  const _EmptyPaper();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    return LayoutBuilder(
      builder: (context, c) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: AtPaper(
          width: c.maxWidth,
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 26),
          tapes: [
            AtTapeSpec(AtHue.saffron, left: (c.maxWidth - 84) / 2, tilt: -3),
          ],
          child: Column(
            children: [
              Image.asset(
                AtchaLove.lap.asset,
                height: 130,
                excludeFromSemantics: true,
              ),
              const SizedBox(height: 14),
              Semantics(
                header: true,
                child: Text(
                  l10n.savedEmptyTitle,
                  textAlign: TextAlign.center,
                  style: AtType.h3.copyWith(color: at.ink),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.savedEmptyBody,
                textAlign: TextAlign.center,
                style: AtType.small.copyWith(color: at.ink2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Where a card was a moment ago: one line and "Geri al".
class _UndoStrip extends StatelessWidget {
  const _UndoStrip({super.key, required this.onUndo});

  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final stacked = MediaQuery.textScalerOf(context).scale(13) > 19.5;
    final icon = AtIcon(AtIcons.bookmark, size: 20, color: at.ivory3);
    final message = Text(
      l10n.savedRemoved,
      style: AtType.small.copyWith(color: at.ivory2),
    );
    final action = AtLink(l10n.savedUndo, onPressed: onUndo);
    return AtFelt(
      flat: true,
      radius: 16,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                message,
                Row(children: [icon, const Spacer(), action]),
              ],
            )
          : Row(
              children: [
                icon,
                const SizedBox(width: 10),
                Expanded(child: message),
                action,
              ],
            ),
    );
  }
}
