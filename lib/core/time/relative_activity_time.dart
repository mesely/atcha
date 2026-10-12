import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../design/design.dart';
import '../../l10n/locale_registry.dart';
import 'clock.dart';

/// Persisted event time only. One shared minute timer while labels are visible.
final activityMinuteProvider = StreamProvider.autoDispose<DateTime>((ref) {
  final stream = StreamController<DateTime>();
  final clock = ref.read(clockProvider);
  final timer = Timer.periodic(
    const Duration(minutes: 1),
    (_) => stream.add(clock()),
  );
  final lifecycle = AppLifecycleListener(onResume: () => stream.add(clock()));
  ref.onDispose(() {
    timer.cancel();
    lifecycle.dispose();
    unawaited(stream.close());
  });
  stream.add(clock());
  return stream.stream;
});

/// "Az önce", "3 dk önce", "Dün"… in [locale] (a registry tag), then the
/// date itself after a week.
String relativeActivityTime(DateTime at, DateTime now, {String locale = 'tr'}) {
  final l10n = l10nForTag(locale);
  final elapsed = now.difference(at);
  if (elapsed.inMinutes < 1) return l10n.timeJustNow;
  if (elapsed.inMinutes < 60) return l10n.timeMinutesAgo(elapsed.inMinutes);
  final local = at.toLocal(), today = now.toLocal();
  final days = DateTime(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime(local.year, local.month, local.day)).inDays;
  if (days == 1) return l10n.timeYesterday;
  if (elapsed.inHours < 24) return l10n.timeHoursAgo(elapsed.inHours);
  if (days < 7) return l10n.timeDaysAgo(days);
  return DateFormat.MMMd(l10n.localeName).format(local);
}

class RelativeActivityLabel extends ConsumerWidget {
  const RelativeActivityLabel({super.key, required this.at, this.prefix});
  final DateTime at;
  final String? prefix;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now =
        ref.watch(activityMinuteProvider).value ?? ref.read(clockProvider)();
    return Text(
      [
        ?prefix,
        relativeActivityTime(
          at,
          now,
          locale: Localizations.localeOf(context).toLanguageTag(),
        ),
      ].join(' · '),
      style: context.type.footnote.copyWith(
        color: context.colors.textSecondary,
      ),
    );
  }
}
