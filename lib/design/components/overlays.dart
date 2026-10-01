import 'package:flutter/material.dart';

import '../../core/text/tr_case.dart';
import '../theme.dart';
import '../tokens.dart';
import 'atcha_button.dart';
import 'inputs.dart';

/// Chrome of a bottom sheet: drag handle, optional serif title, content.
/// Open one with [showAtchaBottomSheet].
class AtchaBottomSheet extends StatelessWidget {
  const AtchaBottomSheet({super.key, required this.child, this.title});

  final Widget child;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Transparent Material so text and fields render correctly even when the
    // sheet is shown outside showModalBottomSheet.
    return Material(
      type: MaterialType.transparency,
      child: Container(
        decoration: BoxDecoration(
          color: colors.surfaceElevated,
          borderRadius: AtchaRadius.lgTop,
          boxShadow: colors.floatingShadow,
          border: colors.isDark
              ? Border(top: BorderSide(color: colors.borderSubtle))
              : null,
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AtchaSpace.gutter,
              AtchaSpace.md,
              AtchaSpace.gutter,
              AtchaSpace.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Semantics(
                    label: context.l10n.sheetDragHandle,
                    child: Container(
                      width: AtchaSpace.x2l + AtchaSpace.xs,
                      height: AtchaSpace.xs,
                      decoration: BoxDecoration(
                        color: colors.borderSubtle,
                        borderRadius: AtchaRadius.pillAll,
                      ),
                    ),
                  ),
                ),
                if (title != null) ...[
                  const SizedBox(height: AtchaSpace.xl),
                  Semantics(
                    header: true,
                    child: Text(
                      title!,
                      style: context.type.headline.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AtchaSpace.xl),
                Flexible(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Modal bottom sheet in ATCHA chrome (scrim, top radius lg, handle).
Future<T?> showAtchaBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? title,
  bool isDismissible = true,
}) {
  final colors = context.colors;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: isDismissible,
    backgroundColor: Colors.transparent,
    barrierColor: colors.scrim,
    elevation: 0,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: AtchaBottomSheet(title: title, child: builder(context)),
    ),
  );
}

/// Confirmation dialog. [typedConfirmation] requires the user to type a word
/// (Turkish-insensitive to case) before the confirm action enables; used
/// for irreversible actions such as unlinking.
class AtchaDialog extends StatefulWidget {
  const AtchaDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.onConfirm,
    required this.onCancel,
    this.cancelLabel,
    this.destructive = false,
    this.typedConfirmation,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String? cancelLabel;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final bool destructive;
  final String? typedConfirmation;

  @override
  State<AtchaDialog> createState() => _AtchaDialogState();
}

class _AtchaDialogState extends State<AtchaDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _confirmed {
    final word = widget.typedConfirmation;
    if (word == null) return true;
    return trLower(_controller.text.trim()) == trLower(word.trim());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final word = widget.typedConfirmation;

    // Transparent Material: text fields need one, and the dialog must work
    // outside showDialog too (tests, inline previews).
    return Material(
      type: MaterialType.transparency,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420),
        decoration: BoxDecoration(
          color: colors.surfaceElevated,
          borderRadius: AtchaRadius.lgAll,
          boxShadow: colors.floatingShadow,
          border: colors.floatingBorder,
        ),
        padding: const EdgeInsets.all(AtchaSpace.xl),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  widget.title,
                  style: type.quote.copyWith(color: colors.textPrimary),
                ),
              ),
              const SizedBox(height: AtchaSpace.md),
              Text(
                widget.message,
                style: type.body.copyWith(color: colors.textSecondary),
              ),
              if (word != null) ...[
                const SizedBox(height: AtchaSpace.xl),
                AtchaTextField(
                  controller: _controller,
                  label: l10n.typeToConfirm(word),
                  hint: word,
                  onChanged: (_) => setState(() {}),
                ),
              ],
              const SizedBox(height: AtchaSpace.xl),
              AtchaButton(
                label: widget.confirmLabel,
                variant: widget.destructive
                    ? AtchaButtonVariant.destructive
                    : AtchaButtonVariant.primary,
                onPressed: _confirmed ? widget.onConfirm : null,
              ),
              const SizedBox(height: AtchaSpace.sm),
              AtchaButton.tertiary(
                label: widget.cancelLabel ?? l10n.commonCancel,
                onPressed: widget.onCancel,
                expand: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows an [AtchaDialog]; resolves true when confirmed.
Future<bool> showAtchaConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = false,
  String? typedConfirmation,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierColor: context.colors.scrim,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(AtchaSpace.gutter),
      child: AtchaDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        destructive: destructive,
        typedConfirmation: typedConfirmation,
        onConfirm: () => Navigator.of(context).pop(true),
        onCancel: () => Navigator.of(context).pop(false),
      ),
    ),
  );
  return result ?? false;
}
