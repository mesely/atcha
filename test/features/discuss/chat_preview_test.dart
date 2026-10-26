@Tags(['golden'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:atcha/design/design.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/discuss/presentation/widgets/message_thread.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/golden.dart';
import '../../helpers/pump.dart';

DiscussionMessage _m(
  String id,
  String body, {
  required bool mine,
  int ago = 5,
  List<ReactionSummary> reactions = const [],
  MessageQuote? quote,
}) => DiscussionMessage(
  id: id,
  activityId: 'a',
  userId: mine ? 'me' : 'her',
  body: body,
  clientId: id,
  createdAt: DateTime.now().subtract(Duration(minutes: ago)),
  mine: mine,
  reactions: reactions,
  replyTo: quote,
);

/// The redesigned thread, once per theme, written to the scratchpad (or
/// `CHAT_PREVIEW_DIR`) for a look: two bubble tones, a quote without a box,
/// one, two and three reactions, the unread line.
void main() {
  installTolerantGoldenComparator();
  final dir = Platform.environment['CHAT_PREVIEW_DIR'];
  for (final variant in AtchaThemeVariant.values) {
    testWidgets('chat preview ${variant.name}', (t) async {
      final key = GlobalKey();
      await pumpScreen(
        t,
        RepaintBoundary(
          key: key,
          child: AtchaBackdrop(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: ListView(
                padding: const EdgeInsets.fromLTRB(24, 80, 24, 24),
                children: [
                  MessageThread(
                    messages: [
                      _m(
                        '1',
                        'Bu akşam deniz kenarına gidelim mi?',
                        mine: false,
                        ago: 40,
                      ),
                      _m(
                        '2',
                        'Olur, gün batımında.',
                        mine: true,
                        ago: 38,
                        reactions: const [
                          ReactionSummary(
                            emoji: '❤️',
                            count: 1,
                            mine: false,
                            userIds: ['her'],
                          ),
                        ],
                      ),
                      _m(
                        '3',
                        'Çay da alırız yanımıza ☕',
                        mine: false,
                        ago: 30,
                        reactions: const [
                          ReactionSummary(
                            emoji: '😂',
                            count: 1,
                            mine: true,
                            userIds: ['me'],
                          ),
                          ReactionSummary(
                            emoji: '🔥',
                            count: 1,
                            mine: false,
                            userIds: ['her'],
                          ),
                        ],
                      ),
                      _m(
                        '4',
                        "Tamam, 6'da çıkıyorum.",
                        mine: true,
                        ago: 12,
                        quote: const MessageQuote(
                          id: '3',
                          userId: 'her',
                          body: 'Çay da alırız yanımıza ☕',
                        ),
                        reactions: const [
                          ReactionSummary(
                            emoji: '❤️',
                            count: 1,
                            mine: false,
                            userIds: ['her'],
                          ),
                          ReactionSummary(
                            emoji: '🥹',
                            count: 1,
                            mine: false,
                            userIds: ['her'],
                          ),
                          ReactionSummary(
                            emoji: '👀',
                            count: 1,
                            mine: true,
                            userIds: ['me'],
                          ),
                        ],
                      ),
                      _m('5', 'Geldim!', mine: false, ago: 2),
                    ],
                    myName: 'Selman',
                    partnerName: 'Hilal',
                    myUserId: 'me',
                    unreadBoundary: 4,
                    unreadLabel: 'Yeni mesajlar',
                    onRetry: (_) {},
                    onReact: (_, _) {},
                    onReply: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ),
        device: AtchaDevice.standard,
        variant: variant,
      );
      await settleImages(t);
      await t.pump(const Duration(milliseconds: 700));
      if (dir != null) {
        await t.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$dir/chat_${variant.name}.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
    });
  }
}
