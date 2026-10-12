import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/supabase/supabase_providers.dart';
import '../../../../core/time/clock.dart';
import '../../../../core/time/relative_activity_time.dart';
import '../../../../design/design.dart';

/// Visibility comes from persisted progress; cooldown and dedupe always recheck on server.
class ActivityNudge extends ConsumerStatefulWidget {
  const ActivityNudge({super.key, required this.activityId});
  final String activityId;
  @override
  ConsumerState<ActivityNudge> createState() => _ActivityNudgeState();
}

class _ActivityNudgeState extends ConsumerState<ActivityNudge> {
  bool _busy = false;
  String? _notice;
  DateTime? _availableAt;
  bool _unavailable = false;
  Future<void> _send() async {
    if (_busy) return;
    setState(() => _busy = true);
    final tr = Localizations.localeOf(context).languageCode == 'tr';
    try {
      final raw = await ref
          .read(supabaseClientProvider)
          .rpc('nudge_activity', params: {'p_activity': widget.activityId});
      if (!mounted) return;
      setState(() {
        if (raw is! Map) {
          _notice = tr ? 'Şu an gönderilemedi.' : 'Could not send right now.';
          return;
        }
        _availableAt = DateTime.tryParse('${raw['available_at'] ?? ''}');
        _unavailable = raw['disabled'] == true || raw['daily_limit'] == true;
        _notice = raw['sent'] == true
            ? (tr ? 'Dürtüldü' : 'Nudged')
            : raw['disabled'] == true
            ? (tr
                  ? 'Partnerinin etkinlik bildirimleri kapalı.'
                  : 'Your partner’s activity notifications are off.')
            : raw['daily_limit'] == true
            ? (tr
                  ? 'Bugünlük bu kadar. Yarın tekrar dürtebilirsin.'
                  : 'You can nudge again tomorrow.')
            : (tr
                  ? 'Biraz sonra tekrar dürtebilirsin.'
                  : 'You can nudge again later.');
      });
    } on Object {
      if (mounted) {
        setState(
          () => _notice = tr
              ? 'Şu an gönderilemedi.'
              : 'Could not send right now.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = Localizations.localeOf(context).languageCode == 'tr';
    final now = _availableAt == null
        ? ref.read(clockProvider)()
        : (ref.watch(activityMinuteProvider).value ??
              ref.read(clockProvider)());
    final cooling = _availableAt?.isAfter(now) ?? false;
    // One centered, filled pill, the same everywhere (after answering, on
    // the activity page, in the inbox).
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AtchaSpace.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: AtchaPillButton(
              key: const ValueKey('activity-nudge'),
              label: tr ? 'Dürt' : 'Nudge',
              icon: AtchaIcons.notifications,
              onPressed: _busy || cooling || _unavailable ? null : _send,
            ),
          ),
          if (_notice != null) ...[
            const SizedBox(height: AtchaSpace.xs),
            Text(
              _notice!,
              textAlign: TextAlign.center,
              style: context.type.footnote.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
