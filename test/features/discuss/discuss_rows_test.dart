import 'dart:io';
import 'dart:ui' as ui;

import 'package:atcha/core/realtime/couple_pulse.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/discuss/data/discussion_repository.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/discuss/presentation/discuss_screen.dart';
import 'package:atcha/features/discuss/presentation/discussion_providers.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_discussion_repository.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';

DiscussionSummary _row(
  String id, {
  Map<String, Object?>? last,
  bool unread = false,
}) => DiscussionSummary.fromJson({
  'id': id,
  'kind': 'daily',
  'category': 'question',
  'day': '2026-10-01',
  'at': '2026-10-01T18:00:00Z',
  'prompt': const {'tr': 'Birlikte en çok güldüğümüz an?'},
  'total': 1,
  'my_answered': 1,
  'partner_answered': 1,
  'revealed': 1,
  'message_count': last == null ? 0 : 3,
  'reactions': const [],
  'last_message': ?last,
  'unread': unread,
});

Future<ProviderContainer> _pump(
  WidgetTester tester,
  FakeDiscussionRepository repo,
  Widget child, {
  AtchaThemeVariant variant = AtchaThemeVariant.red,
}) async {
  final overrides = await PlayKit(discussion: repo).overrides();
  await pumpScreen(
    tester,
    ProviderScope(overrides: overrides, child: child),
    variant: variant,
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  return ProviderScope.containerOf(tester.element(find.byWidget(child)));
}

void main() {
  for (final theme in AtchaThemeVariant.values) {
    testWidgets(
      'rows ${theme.name} carry context: title, last line said, unread',
      (tester) async {
        final repo = FakeDiscussionRepository()
          ..rows.addAll([
            _row(
              'a1',
              last: {
                'body': 'Bunu çok\nsevdim',
                'mine': false,
                'at': '2026-10-01T18:05:00Z',
              },
              unread: true,
            ),
            _row(
              'a2',
              last: {
                'body': 'Haftaya yine',
                'mine': true,
                'at': '2026-10-01T17:00:00Z',
              },
            ),
          ]);
        await _pump(
          tester,
          repo,
          const RepaintBoundary(child: DiscussScreen()),
          variant: theme,
        );
        expect(find.text('Birlikte en çok güldüğümüz an?'), findsNWidgets(2));
        // 1.0.9: the last line said is part of the context (one line, line
        // breaks folded), yours marked "Sen".
        expect(find.textContaining('Bunu çok sevdim'), findsOneWidget);
        expect(find.text('Sen: Haftaya yine'), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('Yeni mesaj var')), findsOneWidget);
        await settleImages(tester);
        await tester.runAsync(() async {
          final image = await tester
              .renderObject<RenderRepaintBoundary>(
                find.byType(RepaintBoundary).first,
              )
              .toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('docs/previews/v104-build19-discuss-${theme.name}.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
          image.dispose();
        });
        expect(tester.takeException(), isNull);
      },
    );
  }

  test('opening a thread marks it read', () async {
    final repo = FakeDiscussionRepository();
    final container = ProviderContainer(
      overrides: [discussionRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    final sub = container.listen(discussionProvider('a1'), (_, _) {});
    addTearDown(sub.close);
    await container.read(discussionProvider('a1').future);
    await Future<void>.delayed(Duration.zero);
    expect(repo.reads, ['a1']);
  });
  testWidgets(
    'a partner pulse refreshes history order without an app restart',
    (tester) async {
      final repo = FakeDiscussionRepository()
        ..rows.addAll([_row('old'), _row('new')]);
      final c = await _pump(tester, repo, const DiscussScreen());
      repo.rows
        ..clear()
        ..addAll([_row('new'), _row('old')]);
      c.read(pulseVersionsProvider.notifier).bump(PulseTopic.threads);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        c
            .read(discussionHistoryProvider(DiscussionFilter.all))
            .value!
            .rows
            .first
            .id,
        'new',
      );
    },
  );
}
