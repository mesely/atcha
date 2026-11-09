import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/realtime/couple_pulse.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../design/design.dart';
import '../../question/domain/activity_item.dart';
import '../../question/presentation/widgets/answer_frame.dart';
import '../../question/presentation/widgets/said_line.dart';
import '../../session/presentation/session_controller.dart';

/// One of your own opened daily answers from at least a week ago, both
/// sides (`answer_echo`, 1.2). The same one all day; a new one tomorrow.
@immutable
class AnswerEcho {
  const AnswerEcho({
    required this.activityId,
    required this.prompt,
    required this.mine,
    required this.partner,
    this.day,
  });

  static AnswerEcho? fromJson(Object? json) {
    if (json is! Map) return null;
    final m = json.cast<String, Object?>();
    final activity = m['activity_id'];
    final mine = m['mine'];
    final partner = m['partner'];
    if (activity is! String || mine is! String || partner is! String) {
      return null;
    }
    return AnswerEcho(
      activityId: activity,
      prompt: LocalizedText.fromJson(m['prompt']),
      mine: mine,
      partner: partner,
      day: DateTime.tryParse('${m['day']}'),
    );
  }

  final String activityId;
  final LocalizedText prompt;
  final String mine;
  final String partner;
  final DateTime? day;
}

/// Today's echo, or null (no couple, none old enough yet, an older server
/// without the function, offline). Never an error on screen: the page simply
/// has no echo then.
final answerEchoProvider = FutureProvider.autoDispose<AnswerEcho?>((ref) async {
  final couple = ref.watch(sessionProvider).value?.couple?.id;
  if (couple == null) return null;
  ref.watch(pulseProvider(PulseTopic.today));
  try {
    final row = await ref
        .watch(supabaseClientProvider)
        .rpc<Object?>('answer_echo');
    return AnswerEcho.fromJson(row);
  } on Object {
    return null;
  }
}, retry: (_, _) => null);

/// "Sözlerinizden" (`gecmis-echo`): a question you once opened together and
/// both of your answers, as you wrote them. The conversation the day had is
/// no longer forgotten: a tap opens it again.
class AnswerEchoPaper extends ConsumerWidget {
  const AnswerEchoPaper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final echo = ref.watch(answerEchoProvider).value;
    final session = ref.watch(sessionProvider).value;
    if (echo == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final at = context.at;
    final lang = Localizations.localeOf(context).languageCode;
    final me = session?.me.firstName ?? '';
    final partner = session?.partner?.firstName ?? '';
    final when = echo.day == null
        ? ''
        : DateFormat.MMMMd(Localizations.localeOf(context).toLanguageTag())
              .format(echo.day!);
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: LayoutBuilder(
        builder: (context, c) => AtPaper(
          key: const ValueKey('gecmis-echo'),
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
          tapes: const [AtTapeSpec(AtHue.kraft, left: 26, tilt: -3)],
          onPressed: () => unawaited(
            context.push(Routes.discussion(echo.activityId, focus: true)),
          ),
          semanticLabel: l10n.echoOpen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AtEyebrow(
                when.isEmpty ? l10n.echoEyebrow : '${l10n.echoEyebrow} · $when',
                onPaper: true,
              ),
              const SizedBox(height: 10),
              QuestionText(
                echo.prompt.resolve(lang),
                size: 21,
                line: 27,
                color: at.ink,
                maxWidth: c.maxWidth - 44,
              ),
              const SizedBox(height: 14),
              SaidLine(
                name: partner.isEmpty ? l10n.partnerFallbackName : partner,
                text: echo.partner,
                partner: true,
              ),
              const SizedBox(height: 10),
              SaidLine(name: me.isEmpty ? l10n.you : me, text: echo.mine),
              const SizedBox(height: 12),
              Text(l10n.echoLead, style: AtType.cap.copyWith(color: at.ink2)),
            ],
          ),
        ),
      ),
    );
  }
}
