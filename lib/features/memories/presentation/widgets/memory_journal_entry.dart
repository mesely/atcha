import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../design/design.dart';
import '../../domain/memory.dart';
import 'memory_cover.dart';

/// A photograph and its story, directly on the timeline's surface.
/// The list owns laziness; no nested card, shadow, or eager image decoding.
class MemoryJournalEntry extends StatelessWidget {
  const MemoryJournalEntry({
    super.key,
    required this.memory,
    required this.onOpen,
    this.showMonth = false,
  });
  final Memory memory;
  final VoidCallback onOpen;
  final bool showMonth;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final colors = context.colors;
    final type = context.type;
    final date = DateFormat.MMMMd(locale).format(memory.happenedOn);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showMonth)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Semantics(
              header: true,
              child: Text(
                DateFormat.yMMMM(locale).format(memory.happenedOn),
                style: type.subhead.copyWith(color: colors.textTertiary),
              ),
            ),
          ),
        AtchaPressable(
          onPressed: onOpen,
          semanticLabel: context.l10n.memoriesTileLabel(memory.title, date),
          excludeChildSemantics: true,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          builder: (context, state) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (memory.photos.isNotEmpty)
                ClipRRect(
                  borderRadius: const BorderRadius.all(Radius.circular(16)),
                  child: AspectRatio(
                    aspectRatio: 1.18,
                    child: Hero(
                      tag: memoryPhotoHeroTag(memory.photos.first.id),
                      child: MemoryCoverImage(
                        path: memory.photos.first.storagePath,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                [date, ?memory.locationLabel].join(' · '),
                style: type.footnote.copyWith(color: colors.textTertiary),
              ),
              const SizedBox(height: 6),
              Text(
                memory.title,
                style: type.title3.copyWith(color: colors.textPrimary),
              ),
              if (memory.body?.isNotEmpty == true) ...[
                const SizedBox(height: 6),
                Text(
                  memory.body!,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: type.body.copyWith(color: colors.textSecondary),
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(AtchaIcons.talk, size: 18, color: colors.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.l10n.memoryConversation,
                      style: type.subhead.copyWith(color: colors.textSecondary),
                    ),
                  ),
                  Icon(
                    AtchaIcons.forward,
                    size: 18,
                    color: colors.textTertiary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
