import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../../app/router.dart';
import '../../../../core/supabase/failure.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../data/play_repository.dart';
import '../play_providers.dart';

/// Bizim Quizimiz: a round made of you two — your own past answers ("Ne
/// demiştin?") and memories. It feels like a little secret only you share.
class OurQuizEntry extends ConsumerStatefulWidget {
  const OurQuizEntry({super.key, this.locked = false});

  final bool locked;

  @override
  ConsumerState<OurQuizEntry> createState() => _OurQuizEntryState();
}

class _OurQuizEntryState extends ConsumerState<OurQuizEntry> {
  String _clientId = const Uuid().v4();
  bool _starting = false;
  String? _note;

  Future<void> _start() async {
    if (widget.locked) {
      unawaited(context.push(Routes.premium(source: 'our_quiz')));
      return;
    }
    if (_starting) return;
    setState(() {
      _starting = true;
      _note = null;
    });
    final en = Localizations.localeOf(context).languageCode == 'en';
    try {
      final id = await ref
          .read(playRepositoryProvider)
          .startGame(gameTypeId: 'bizim_quiz', clientId: _clientId);
      _clientId = const Uuid().v4();
      ref.invalidate(playSessionsProvider);
      if (mounted) unawaited(context.push(Routes.session(id)));
    } on Object catch (e) {
      final f = mapError(e);
      if (!mounted) return;
      if (f is BackendFailure && f.code == BackendCode.premiumRequired) {
        unawaited(context.push(Routes.premium(source: 'our_quiz')));
      } else {
        setState(
          () => _note = f is BackendFailure && f.code == BackendCode.noContent
              ? (en
                    ? 'Answer a few more together first: your quiz is made of your own answers.'
                    : 'Önce birlikte birkaç soru daha cevaplayın: quiziniz sizin cevaplarınızdan oluşuyor.')
              : f.message(context.l10n),
        );
      }
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final en = Localizations.localeOf(context).languageCode == 'en';
    final world = colors.family(AtchaFamily.guess);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AtchaPressable(
          key: const ValueKey('our-quiz-entry'),
          semanticLabel: en ? 'Our Quiz' : 'Bizim Quizimiz',
          excludeChildSemantics: true,
          borderRadius: AtchaRadius.lgAll,
          pressScale: context.motion.pressScaleSubtle,
          onPressed: _starting ? null : _start,
          builder: (context, state) => AnimatedContainer(
            duration: context.motion.fast,
            padding: const EdgeInsets.all(AtchaSpace.lg),
            decoration: BoxDecoration(
              borderRadius: AtchaRadius.lgAll,
              gradient: world.tileGradient,
              border: Border.all(
                color: world.ink.withValues(
                  alpha: state.highlighted ? 0.45 : 0.22,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            AtchaIcons.sparkleFill,
                            size: 14,
                            color: world.ink,
                          ),
                          const SizedBox(width: AtchaSpace.xs),
                          Text(
                            en ? 'ONLY YOU TWO' : 'SADECE SİZ İKİNİZ',
                            style: type.caption.copyWith(
                              color: world.ink,
                              letterSpacing: 1.1,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AtchaSpace.xs),
                      Text(
                        en ? 'Our Quiz' : 'Bizim Quizimiz',
                        style: type.headline.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AtchaSpace.xxs),
                      Text(
                        en
                            ? 'Five questions made of you: what you said, what you lived.'
                            : 'Sizden beş soru: ne demiştiniz, neler yaşadınız?',
                        style: type.footnote.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AtchaSpace.md),
                if (_starting)
                  const AtchaSpinner()
                else
                  ObjectGlyph(
                    AtchaObject.forGameType('bizim_quiz'),
                    size: 56,
                    color: world.ink,
                  ),
              ],
            ),
          ),
        ),
        if (_note case final note?) ...[
          const SizedBox(height: AtchaSpace.sm),
          Text(
            note,
            style: type.footnote.copyWith(color: colors.textSecondary),
          ),
        ],
      ],
    );
  }
}
