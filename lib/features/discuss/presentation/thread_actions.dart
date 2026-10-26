import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../domain/discussion.dart';
import 'discussion_providers.dart';

/// Reply, edit and delete for a thread, shared by the thread screen and the
/// conversation under an answer: one composer with three modes (a new
/// message, a reply, an edit of your own message).
mixin ThreadActions<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  TextEditingController get threadInput;
  FocusNode get threadFocus;
  DiscussionController get threadController;

  /// The message being answered, or null.
  DiscussionMessage? replyTo;

  /// Your message being edited, or null.
  DiscussionMessage? editing;

  void reply(DiscussionMessage message) {
    if (editing != null) threadInput.clear();
    setState(() {
      editing = null;
      replyTo = message;
    });
    threadFocus.requestFocus();
  }

  void edit(DiscussionMessage message) {
    setState(() {
      replyTo = null;
      editing = message;
    });
    threadInput
      ..text = message.body
      ..selection = TextSelection.collapsed(offset: message.body.length);
    threadFocus.requestFocus();
  }

  /// Leaves a reply or an edit; an edit's text goes with it.
  void cancelCompose() {
    if (editing != null) threadInput.clear();
    setState(() {
      replyTo = null;
      editing = null;
    });
  }

  /// Asks once, then deletes your [message] for both of you.
  Future<void> delete(DiscussionMessage message) async {
    final l10n = context.l10n;
    final yes = await showAtchaConfirm(
      context,
      title: l10n.discussDeleteTitle,
      message: l10n.discussDeleteBody,
      confirmLabel: l10n.discussDelete,
      cancelLabel: l10n.commonCancel,
      destructive: true,
    );
    if (!yes || !mounted) return;
    if (editing?.id == message.id) cancelCompose();
    try {
      await threadController.delete(message);
    } on Object catch (e) {
      if (mounted) {
        Toast.show(context, mapError(e).message(l10n), kind: ToastKind.error);
      }
    }
  }

  /// Puts an emoji on a message (or takes it back); failures say so.
  Future<void> react(DiscussionMessage message, String emoji) async {
    try {
      await threadController.toggleMessageReaction(message, emoji);
    } on Object catch (e) {
      if (mounted) {
        Toast.show(
          context,
          mapError(e).message(context.l10n),
          kind: ToastKind.error,
        );
      }
    }
  }

  /// Sends what the composer holds: the edit, or a new message (a reply
  /// when one is set). True when a new message went out.
  Future<bool> submitCompose() async {
    final text = threadInput.text;
    if (text.trim().isEmpty) return false;
    final editing = this.editing;
    final replyTo = this.replyTo;
    threadInput.clear();
    unawaited(AtchaHaptics.light());
    setState(() {
      this.editing = null;
      this.replyTo = null;
    });
    if (editing != null) {
      try {
        await threadController.edit(editing, text);
      } on Object catch (e) {
        if (mounted) {
          Toast.show(
            context,
            mapError(e).message(context.l10n),
            kind: ToastKind.error,
          );
        }
      }
      return false;
    }
    await threadController.send(text, replyTo: replyTo);
    return true;
  }

  /// The line above the composer: "Mesajını düzenliyorsun" or "Replying to
  /// …", with the message's first line.
  String? composeTitle(String myName, String partnerName) => editing != null
      ? context.l10n.discussEditing
      : replyTo == null
      ? null
      : context.l10n.discussReplyingTo(replyTo!.mine ? myName : partnerName);

  String? get composeSnippet => (editing ?? replyTo)?.body;
}
