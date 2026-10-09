import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/supabase/failure.dart';
import '../../core/supabase/supabase_providers.dart';
import '../../design/design.dart';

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
    return AtchaPage(
      notice: _notice,
      bottom: _sent
          ? null
          : AtchaButton.primary(
              label: l.reportSubmit,
              onPressed: _busy || _reason == null ? null : _submit,
            ),
      children: [
        AtchaPageTitle(
          title: l.reportTitle,
          lead: _sent ? l.reportSent : l.reportLead,
        ),
        if (!_sent) ...[
          const SizedBox(height: AtchaSpace.xl),
          SectionHeader(title: l.reportReason),
          for (final reason in {
            'harassment': l.reportHarassment,
            'coercion': l.reportCoercion,
            'sexual': l.reportSexual,
            'spam': l.reportSpam,
            'other': l.reportOther,
          }.entries)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(reason.value, style: context.type.body),
              value: _reason == reason.key,
              onChanged: _busy
                  ? null
                  : (v) =>
                        setState(() => _reason = v == true ? reason.key : null),
            ),
          const SizedBox(height: AtchaSpace.lg),
          TextField(
            controller: _detail,
            maxLength: 2000,
            minLines: 3,
            maxLines: 6,
            enabled: !_busy,
            decoration: InputDecoration(labelText: l.reportDetail),
          ),
        ],
      ],
    );
  }
}
