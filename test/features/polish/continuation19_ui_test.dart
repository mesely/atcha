import 'dart:io';
import 'dart:ui' as ui;

import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/dates/data/date_ideas_repository.dart';
import 'package:atcha/features/dates/domain/date_idea.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/discuss/presentation/widgets/discussion_result.dart';
import 'package:atcha/features/insights/presentation/insights_providers.dart';
import 'package:atcha/features/memories/presentation/memory_editor_screen.dart';
import 'package:atcha/features/memories/presentation/memory_providers.dart';
import 'package:atcha/features/question/data/set_evidence_repository.dart';
import 'package:atcha/features/us/weekly/weekly_data.dart';
import 'package:atcha/features/us/weekly/weekly_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/biz_fixtures.dart';
import '../../fakes/fake_play_repository.dart';
import '../../fakes/fake_v103_repositories.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import '../memories/memories_test.dart' show SpaceKit;
import '../play/play_test_harness.dart';
import '../question/set_evidence_test.dart' show evidence;
import '../us/weekly/weekly_test.dart' show overview;

Future<void> capture(WidgetTester tester, String name) async {
  await settleImages(tester, finishArtFade: true);
  await tester.runAsync(() async {
    final image = await tester
        .renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first)
        .toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('docs/previews/v104-build20-$name.png')
        .writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  for (final theme in AtchaThemeVariant.values) {
    testWidgets(
      'weekly ${theme.name}: distinct tabs, activity/topic bars and neutral open answers',
      (tester) async {
        final kit = PlayKit();
        await pumpScreen(
          tester,
          ProviderScope(
            overrides: [
              ...await kit.overrides(),
              weeklyOverviewProvider.overrideWith((ref) async => overview()),
              insightsOverviewProvider.overrideWith(
                (ref) async => BizFixtures.richOverview(),
              ),
            ],
            child: const WeeklyScreen(),
          ),
          variant: theme,
        );
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(find.text('Her şeyin başladığı soru'), findsNothing);
        expect(find.textContaining('benzerlik'), findsNothing);
        // Counts, not percentages: a week is not graded.
        expect(find.text('14 Aynı'), findsOneWidget);
        expect(find.textContaining('%'), findsNothing);
        await capture(tester, 'week-${theme.name}');
        await tester.tap(find.text('Konular'));
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        // This week's own topics, display-only (no all-time leftovers).
        expect(
          find.text('Birlikte geçirdiğiniz tüm zamanlardan'),
          findsNothing,
        );
        expect(find.byKey(const ValueKey('week-topic-gunluk')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('week-topic-romantik')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('week-topic-gunluk')),
            matching: find.byType(AtchaPressable),
          ),
          findsNothing,
        );
        expect(find.byType(TopicMedal), findsNWidgets(2));
        await capture(tester, 'week-topics-${theme.name}');
        await tester.tap(find.text('Öğrendiklerimiz'));
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(find.textContaining('İkinizin de cevapladığı'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
    testWidgets(
      'plan import ${theme.name}: prefill is editable and photo optional',
      (tester) async {
        final kit = SpaceKit();
        final idea = PlayFixtures.ideas().first;
        final repo = FakeDateIdeasRepository(ideas: [idea])
          ..plans[idea.id] = DatePlan(
            planId: 'plan1',
            ideaId: idea.id,
            venue: 'Bahçe',
            when: PlanWhen.date,
            date: DateTime(2026, 10),
          );
        const child = MemoryEditorScreen();
        final wrapped = await kit.wrap(child) as ProviderScope;
        await pumpScreen(
          tester,
          ProviderScope(
            overrides: [
              ...wrapped.overrides,
              dateIdeasRepositoryProvider.overrideWithValue(repo),
            ],
            child: child,
          ),
          variant: theme,
        );
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        await capture(tester, 'memory-${theme.name}');
        await tester.tap(find.byKey(const ValueKey('import-plan')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(idea.title.resolve('tr')));
        await tester.pumpAndSettle();
        final container = ProviderScope.containerOf(
          tester.element(find.byWidget(child)),
        );
        final state = container.read(memoryEditorProvider(null)).value!;
        expect(state.draft.title, idea.title.resolve('tr'));
        expect(state.draft.locationLabel, 'Bahçe');
        expect(state.draft.happenedOn, DateTime(2026, 10));
        expect(state.photos, isEmpty);
        final title = find.byType(EditableText).first;
        await tester.enterText(title, 'Yeni anımız');
        await tester.pump();
        expect(
          container.read(memoryEditorProvider(null)).value!.draft.title,
          'Yeni anımız',
        );
        tester.testTextInput.hide();
        await tester.pump();
        await capture(tester, 'memory-prefill-${theme.name}');
        expect(tester.takeException(), isNull);
      },
    );
    testWidgets(
      'history evidence ${theme.name}: shared answers retain concise attribution',
      (tester) async {
        final repo = FakeSetEvidenceRepository()..rows['item'] = evidence();
        final detail = DiscussionDetail.fromJson(const {
          'id': 'activity',
          'kind': 'daily',
          'category': 'question',
          'total': 1,
          'my_answered': 1,
          'partner_answered': 1,
          'revealed': 1,
          'can_discuss': true,
          'items': [
            {
              'id': 'item',
              'format': 'text',
              'prompt': {'tr': 'Birlikte ne öğrendik?'},
              'mine': {'text': 'Birbirimizi dinlemeyi'},
              'partner': {'text': 'Birlikte sakin kalmayı'},
              'revealed': true,
            },
          ],
          'messages': [],
        });
        await pumpScreen(
          tester,
          ProviderScope(
            overrides: [
              ...await PlayKit().overrides(),
              setEvidenceRepositoryProvider.overrideWithValue(repo),
            ],
            child: const SizedBox.shrink(),
          ),
          variant: theme,
        );
        await pumpScreen(
          tester,
          ProviderScope(
            overrides: [
              ...await PlayKit().overrides(),
              setEvidenceRepositoryProvider.overrideWithValue(repo),
            ],
            child: AtchaPage(
              children: [
                DiscussionResult(
                  detail: detail,
                  myName: 'Kullanıcı',
                  partnerName: 'Partner',
                ),
              ],
            ),
          ),
          variant: theme,
        );
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(find.byKey(const ValueKey('strengthen-item')), findsOneWidget);
        expect(find.text(evidence().citation), findsNothing);
        expect(find.text('Araştırma ne diyor'), findsNothing);
        await capture(tester, 'history-evidence-${theme.name}');
        expect(tester.takeException(), isNull);
      },
    );
  }
}
