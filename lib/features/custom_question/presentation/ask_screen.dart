import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../premium/data/entitlement_repository.dart';
import '../../session/presentation/session_controller.dart';
import '../data/custom_question_repository.dart';
import '../domain/custom_question.dart';

final askedQuestionsProvider = FutureProvider<List<AskedQuestion>>((ref) async {
  final couple = ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
  if (couple == null) return const [];
  return ref.watch(customQuestionRepositoryProvider).list();
}, retry: (_, _) => null);

/// A custom question uses the same answer and reveal journey as a daily item.
class AskScreen extends ConsumerStatefulWidget {
  const AskScreen({super.key});

  @override
  ConsumerState<AskScreen> createState() => _AskScreenState();
}

class _AskScreenState extends ConsumerState<AskScreen> {
  final _prompt = TextEditingController();
  final _options = List.generate(4, (_) => TextEditingController());
  AskFormat _format = AskFormat.text;
  int _optionCount = 2;
  bool _sending = false;
  String? _error;
  String _clientId = const Uuid().v4();

  AskDraft get _draft => AskDraft(
    prompt: _prompt.text,
    format: _format,
    options: _options
        .take(_format == AskFormat.binary ? 2 : _optionCount)
        .map((c) => c.text)
        .toList(),
  );

  void _changed() => setState(() {
    _error = null;
    // Edits form a new request; unchanged retries retain their idempotency key.
    _clientId = const Uuid().v4();
  });

  @override
  void dispose() {
    _prompt.dispose();
    for (final option in _options) {
      option.dispose();
    }
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending || !_draft.isValid) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(customQuestionRepositoryProvider)
          .ask(_draft, clientId: _clientId);
      ref.invalidate(askedQuestionsProvider);
      if (!mounted) return;
      _prompt.clear();
      for (final option in _options) {
        option.clear();
      }
      _clientId = const Uuid().v4();
      await context.push(Routes.answer(result.itemId));
      if (mounted) ref.invalidate(askedQuestionsProvider);
    } catch (e) {
      if (mounted) setState(() => _error = mapError(e).message(context.l10n));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = ref.watch(sessionProvider).value;
    final entitlement = ref.watch(entitlementProvider);
    final questions = ref.watch(askedQuestionsProvider);
    final connected = session?.isConnected == true;
    final premium = entitlement.value?.isPremium == true;
    final canWrite = connected && premium;
    final locale = Localizations.localeOf(context).languageCode;
    return AtchaPage(
      title: l10n.askTitle,
      notice: _error,
      onRefresh: () async {
        ref.invalidate(askedQuestionsProvider);
        await ref.read(askedQuestionsProvider.future);
      },
      children: [
        AtchaPageTitle(title: l10n.askTitle, lead: l10n.askLead),
        const SizedBox(height: AtchaSpace.xl),
        if (!connected) ...[
          Text(l10n.askPartnerRequired, style: context.type.body),
          const SizedBox(height: AtchaSpace.lg),
          AtchaButton.primary(
            label: l10n.todayInvite,
            onPressed: () => context.push(Routes.connect),
          ),
        ] else if (entitlement.isLoading) ...[
          SkeletonBox.lines(2),
        ] else if (entitlement.hasError) ...[
          ErrorState(
            message: mapError(entitlement.error!).message(l10n),
            onRetry: () => ref.invalidate(entitlementProvider),
          ),
        ] else if (!premium) ...[
          Text(
            l10n.askPremium,
            style: context.type.body.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          const SizedBox(height: AtchaSpace.lg),
          AtchaButton.primary(
            label: l10n.askExplorePremium,
            onPressed: () async {
              await context.push(Routes.premium(source: 'custom_question'));
              if (mounted) ref.invalidate(entitlementProvider);
            },
          ),
        ],
        if (canWrite) ...[
          AtchaTextArea(
            controller: _prompt,
            maxLength: askPromptMax,
            label: l10n.askPrompt,
            hint: l10n.askHint,
            enabled: !_sending,
            onChanged: (_) => _changed(),
          ),
          const SizedBox(height: AtchaSpace.lg),
          Wrap(
            spacing: AtchaSpace.sm,
            runSpacing: AtchaSpace.sm,
            children: [
              for (final format in AskFormat.values)
                AtchaChip(
                  label: switch (format) {
                    AskFormat.text => l10n.askText,
                    AskFormat.choice => l10n.askChoice,
                    AskFormat.binary => l10n.askBinary,
                  },
                  selected: _format == format,
                  onPressed: _sending
                      ? null
                      : () {
                          _format = format;
                          _changed();
                        },
                ),
            ],
          ),
          if (_format != AskFormat.text) ...[
            for (
              var i = 0;
              i < (_format == AskFormat.binary ? 2 : _optionCount);
              i++
            ) ...[
              const SizedBox(height: AtchaSpace.md),
              AtchaTextField(
                controller: _options[i],
                maxLength: askOptionMax,
                label: l10n.askOption(i + 1),
                enabled: !_sending,
                onChanged: (_) => _changed(),
              ),
            ],
            if (_format == AskFormat.choice) ...[
              if (_optionCount < 4)
                AtchaButton.tertiary(
                  label: l10n.askAddOption,
                  onPressed: _sending
                      ? null
                      : () {
                          _optionCount++;
                          _changed();
                        },
                ),
              if (_optionCount > 2)
                AtchaButton.tertiary(
                  label: l10n.askRemoveOption,
                  onPressed: _sending
                      ? null
                      : () {
                          _optionCount--;
                          _changed();
                        },
                ),
            ],
          ],
          if (_draft.problem != null && _prompt.text.isNotEmpty) ...[
            const SizedBox(height: AtchaSpace.md),
            Text(
              l10n.askInvalid,
              style: context.type.caption.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: AtchaSpace.xl),
          AtchaButton.primary(
            label: l10n.askSend,
            loading: _sending,
            onPressed: _draft.isValid && !_sending ? _send : null,
          ),
        ],
        const SizedBox(height: AtchaSpace.x3l),
        Text(l10n.askRecent, style: context.type.title3),
        const SizedBox(height: AtchaSpace.lg),
        ...questions.when(
          loading: () => [SkeletonBox.lines(3)],
          error: (e, _) => [
            ErrorState(
              message: mapError(e).message(l10n),
              onRetry: () => ref.invalidate(askedQuestionsProvider),
            ),
          ],
          data: (rows) => rows.isEmpty
              ? [
                  Text(
                    l10n.askEmpty,
                    style: context.type.body.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ]
              : [
                  for (final row in rows) ...[
                    AtchaCard(
                      onPressed: () async {
                        await context.push(Routes.answer(row.item.id));
                        if (mounted) ref.invalidate(askedQuestionsProvider);
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            row.item.prompt.resolve(locale),
                            style: context.type.headline,
                          ),
                          const SizedBox(height: AtchaSpace.sm),
                          Text(
                            row.revealed
                                ? l10n.askRevealed
                                : row.yourTurn
                                ? l10n.askYourTurn
                                : l10n.askWaiting,
                            style: context.type.caption.copyWith(
                              color: context.colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AtchaSpace.md),
                  ],
                ],
        ),
      ],
    );
  }
}
