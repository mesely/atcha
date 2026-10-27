import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/supabase/failure.dart';
import '../../core/supabase/supabase_providers.dart';
import '../../design/design.dart';
import '../onboarding/presentation/widgets/flow_layout.dart';

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key, this.kind = 'partner', this.target});
  final String kind;
  final String? target;
  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  final _detail = TextEditingController();
  String? _reason;
  String? _notice;
  bool _busy = false;
  bool _sent = false;
  @override
  void dispose() {
    _detail.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || _sent || _reason == null) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await ref
          .read(supabaseClientProvider)
          .rpc(
            'submit_safety_report',
            params: {
              'p_kind': widget.kind,
              'p_target': widget.target,
              'p_reason': _reason,
              'p_detail': _detail.text,
            },
          );
      if (mounted) setState(() => _sent = true);
    } catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final at = context.at;
    final reasons = {
      'harassment': l.reportHarassment,
      'coercion': l.reportCoercion,
      'sexual': l.reportSexual,
      'spam': l.reportSpam,
      'other': l.reportOther,
    };
    return AtPage(
      notice: _notice,
      bottom: _sent
          ? null
          : FlowButton(
              kind: AtButtonKind.canvas,
              label: l.reportSubmit,
              onPressed: _busy || _reason == null ? null : _submit,
            ),
      children: [
        Semantics(
          header: true,
          child: Text(
            l.reportTitle,
            style: AtType.h2.copyWith(color: at.ivory),
          ),
        ),
        const SizedBox(height: 10),
        if (!_sent)
          Text(l.reportLead, style: AtType.small.copyWith(color: at.ivory2)),
        if (_sent) ...[
          const SizedBox(height: 14),
          AtPaper(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
            tapes: const [AtTapeSpec(AtHue.sage, left: 24)],
            child: Semantics(
              liveRegion: true,
              container: true,
              child: Row(
                children: [
                  const AtObject('mend', AtHue.sage, size: 52),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      l.reportSent,
                      style: AtType.h3.copyWith(
                        color: at.ink,
                        fontSize: 21,
                        height: 28 / 21,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ] else ...[
          AtSectionHeader(l.reportReason, bottom: 4),
          for (final (i, reason) in reasons.entries.indexed)
            _ReasonRow(
              label: reason.value,
              selected: _reason == reason.key,
              divider: i < reasons.length - 1,
              onPressed: _busy
                  ? null
                  : () => setState(
                      () => _reason = _reason == reason.key ? null : reason.key,
                    ),
            ),
          const SizedBox(height: 26),
          AtPaper(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
            tapes: const [AtTapeSpec(AtHue.kraft, left: 24)],
            child: AtField(
              controller: _detail,
              hint: l.reportDetail,
              semanticLabel: l.reportDetail,
              maxLength: 2000,
              minLines: 3,
              maxLines: 6,
              enabled: !_busy,
              keyboardType: TextInputType.multiline,
            ),
          ),
        ],
      ],
    );
  }
}

/// One reason, in the board's dashed rows, with a round mark that fills when
/// chosen (one at a time).
class _ReasonRow extends StatelessWidget {
  const _ReasonRow({
    required this.label,
    required this.selected,
    required this.divider,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final bool divider;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final fill = at.hue(AtHue.nar).ink;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: label,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      excludeChildSemantics: true,
      selectionHaptic: true,
      scaleOnPress: false,
      minSize: const Size(48, 52),
      builder: (context, state) => Container(
        constraints: const BoxConstraints(minHeight: 52),
        decoration: divider
            ? BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: at.ivory.withValues(alpha: .12)),
                ),
              )
            : null,
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  label,
                  style: AtType.rowTitle.copyWith(color: at.ivory),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? fill : Colors.transparent,
                border: selected
                    ? null
                    : Border.all(
                        color: at.ivory.withValues(alpha: .5),
                        width: 1.6,
                      ),
              ),
              alignment: Alignment.center,
              child: selected
                  ? const AtIcon(
                      AtIcons.check,
                      size: 18,
                      color: Color(0xFF2B0B17),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
