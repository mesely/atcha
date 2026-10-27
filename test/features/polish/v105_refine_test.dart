import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/custom_question/domain/custom_question.dart';
import 'package:atcha/features/custom_question/presentation/ask_screen.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/discuss/presentation/discussion_screen.dart';
import 'package:atcha/features/duel/duel_data.dart';
import 'package:atcha/features/duel/duel_screen.dart';
import 'package:atcha/features/memories/data/history_repository.dart';
import 'package:atcha/features/memories/data/stored_photo_image.dart';
import 'package:atcha/features/memories/presentation/widgets/history_widgets.dart';
import 'package:atcha/features/notifications/domain/push_route.dart';
import 'package:atcha/features/play/presentation/play_format.dart';
import 'package:atcha/features/play/presentation/play_screen.dart';
import 'package:atcha/features/question/data/set_evidence_repository.dart';
import 'package:atcha/features/question/presentation/widgets/strengthen_link.dart';
import 'package:atcha/features/session/presentation/avatar_providers.dart';
import 'package:atcha/features/today/presentation/widgets/today_progress.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';

Future<void> preview(WidgetTester tester, String name) async {
  // Asset images decode off the fake clock: load them for real first.
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate().toList()) {
      final image = (e.widget as Image).image;
      await precacheImage(
        image,
        e,
      ).timeout(const Duration(seconds: 3), onTimeout: () {});
    }
  });
  await tester.pump();
  await tester.runAsync(() async {
    final image = await tester
        .renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first)
        .toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('docs/previews/v105r-$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

/// One duel week, as `duel_match` returns it.
class FakeDuels implements DuelRepository {
  FakeDuels({this.joinedMe = false, this.joinedPartner = false});
  bool joinedMe;
  bool joinedPartner;
  int invites = 0;
  final state = DuelProgress.start(64, 'tatli');

  Map<String, Object?> _json() => {
    'week': '2026-10-12',
    'topic': {
      'id': 'tatli',
      'title': {'tr': 'En iyi tatlı?'},
      'tone': 'light',
      'options': [for (var i = 0; i < 64; i++) 'Tatlı ${i + 1}'],
    },
    'state': state.toJson(),
    'joined_me': joinedMe,
    'joined_partner': joinedPartner,
    'my_pick': null,
    'partner_picked': false,
    'partner_pick': null,
    'conflict': false,
    'finished': false,
  };

  @override
  Future<DuelMatch> match() async => DuelMatch.fromJson(_json());

  @override
  Future<DuelMatch> join() async {
    joinedMe = true;
    return DuelMatch.fromJson(_json());
  }

  @override
  Future<DuelMatch> pick(int next, String side) async =>
      DuelMatch.fromJson(_json());

  @override
  Future<DateTime> invite() async {
    invites++;
    return DateTime(2026, 10, 2, 10).add(duelInviteCooldown);
  }
}

class _Evidence implements SetEvidenceRepository {
  @override
  Future<SetEvidence?> forItem(String itemId) async =>
      SetEvidence.fromJson(const {
        'set_type': 'pack',
        'set_id': 'romantik',
        'applies': {'tr': 'Küçük merak anları yakınlığı besler.'},
        'source': {
          'citation': 'Gottman, J. (1999). The Seven Principles.',
          'summary': {'tr': 'Sevgi haritaları ilişkiyi güçlendirir.'},
          'limits': {'tr': 'Tek çalışma.'},
          'url': 'https://example.org/article',
        },
      });

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _tall = AtchaDevice(
  name: 'tall',
  size: Size(393, 2600),
  pixelRatio: 3,
  padding: EdgeInsets.only(top: 59, bottom: 34),
);

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  test('Turkish name endings follow the name (Hilal is soft)', () {
    expect(turkishCase('Hilal', TurkishCase.accusative), "Hilal'i");
    expect(turkishCase('Hilal', TurkishCase.dative), "Hilal'e");
    expect(turkishCase('Hilal', TurkishCase.comitative), "Hilal'le");
    expect(turkishCase('Bora', TurkishCase.accusative), "Bora'yı");
    expect(turkishCase('Emre', TurkishCase.comitative), "Emre'yle");
    expect(turkishCase('Selman', TurkishCase.dative), "Selman'a");
  });

  test('Today is complete only when both of you finished all three', () {
    const mineOnly = [TodayStep.both, TodayStep.mine, TodayStep.both];
    expect(todayAllDone(mineOnly), isFalse);
    expect(
      todaySummary(mineOnly, partnerName: 'Hilal'),
      'Senin tarafın tamam, Hilal bekleniyor.',
    );
    const all = [TodayStep.both, TodayStep.both, TodayStep.both];
    expect(todayAllDone(all), isTrue);
    expect(todaySummary(all), 'Bugün üçünü de birlikte bitirdiniz.');
  });

  test('Today art follows the topic, inside one pool', () {
    expect(AtchaArtwork.forTopic('aile'), AtchaArtwork.topicFamily);
    expect(AtchaArtwork.forTopic('kiskanclik'), AtchaArtwork.topicTrust);
    expect(AtchaArtwork.forTopic('anilar'), AtchaArtwork.topicMemories);
    expect(AtchaArtwork.forTopic('gelecek'), AtchaArtwork.topicFuture);
    expect(AtchaArtwork.forTopic('romantik'), AtchaArtwork.topicRomance);
    expect(AtchaArtwork.forTopic(null), isNull);
    // Every pooled art is built in both themes (no blank card).
    for (final a in [
      AtchaArtwork.customQuestion,
      for (final a in AtchaArtwork.values)
        if (a.key.startsWith('topic_') &&
            a.category == AtchaArtworkCategory.today)
          a,
    ]) {
      for (final v in AtchaThemeVariant.values) {
        expect(a.isBuilt(v), isTrue, reason: '${a.key} ${v.name}');
        expect(File(a.assetFor(v)).existsSync(), isTrue);
      }
    }
  });

  test('a duel invitation opens the duel', () {
    expect(
      pushRoute(const PushTap(kind: 'duel_invite', targetType: 'duel')),
      '/play/duel',
    );
    expect(pushRoute(const PushTap(kind: 'duel_invite')), '/play/duel');
  });

  test('custom Kaç Kalp and Sırala drafts reuse the game formats', () {
    const hearts = AskDraft(
      prompt: 'Birlikte kahvaltı haftamın en güzel anı.',
      format: AskFormat.hearts,
    );
    expect(hearts.isValid, isTrue);
    expect(hearts.toParams('id')['p_format'], 'hearts');
    expect(hearts.toParams('id')['p_options'], isNull);
    const shortRank = AskDraft(
      prompt: 'İdeal pazar için sırala',
      format: AskFormat.rank,
      options: ['Kahvaltı', 'Yürüyüş'],
    );
    expect(shortRank.problem, AskProblem.tooFewOptions);
    const rank = AskDraft(
      prompt: 'İdeal pazar için sırala',
      format: AskFormat.rank,
      options: ['Kahvaltı', 'Yürüyüş', 'Film', 'Uyku', 'Kitap'],
    );
    expect(rank.isValid, isTrue);
    expect(rank.toParams('id')['p_options'], hasLength(5));
  });

  testWidgets('a stored photo that failed is not kept as failed', (
    tester,
  ) async {
    var calls = 0;
    final photo = StoredPhotoImage(
      'c/m/aaaaaaaa.jpg',
      sign: () async {
        calls++;
        throw StateError('offline');
      },
    ).sized(200, 2);
    expect(
      photo,
      StoredPhotoImage('c/m/aaaaaaaa.jpg', sign: () async => '', width: 720),
    );
    final cache = PaintingBinding.instance.imageCache;
    await tester.runAsync(() async {
      photo
          .resolve(ImageConfiguration.empty)
          .addListener(ImageStreamListener((_, _) {}, onError: (_, _) {}));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    expect(calls, 1);
    // A finished download never waits on itself (it used to hang forever).
    await tester.runAsync(() async {
      var signs = 0;
      Object? error;
      try {
        await StoredPhotoCache.instance
            .bytes('c/m/bbbbbbbb.jpg', () async {
              signs++;
              return 'https://example.invalid/p.jpg';
            })
            .timeout(const Duration(seconds: 5));
      } on TimeoutException catch (e) {
        error = e;
      } on Object {
        // The test HTTP client answers 400: a normal, finished failure.
      }
      expect(error, isNull);
      expect(signs, 2);
    });
    expect(cache.containsKey(photo), isFalse);
  });

  for (final theme in AtchaThemeVariant.values) {
    testWidgets(
      'Keşfet: duel card and tiles without faint labels ${theme.name}',
      (tester) async {
        await pumpScreen(
          tester,
          ProviderScope(
            overrides: [
              ...await PlayKit(premium: true).overrides(),
              duelRepositoryProvider.overrideWithValue(FakeDuels()),
              duelSignalProvider.overrideWithValue(const NoDuelSignal()),
            ],
            child: const PlayScreen(),
          ),
          device: _tall,
          variant: theme,
          captureBoundary: true,
        );
        await settle(tester);
        expect(find.byKey(const ValueKey('duel-entry')), findsOneWidget);
        expect(find.text('Haftanın Düellosu'), findsOneWidget);
        expect(find.byKey(const ValueKey('duel-entry-line')), findsOneWidget);
        expect(find.textContaining('64 seçenek'), findsNothing);
        expect(find.textContaining('ikiniz birlikte'), findsNothing);
        expect(find.text('Hafif'), findsNothing);
        // The duel scene is drawn large, like the tiles' art.
        expect(
          tester.getSize(find.byKey(const ValueKey('duel-entry-art'))).height,
          greaterThanOrEqualTo(96),
        );
        await preview(tester, 'explore-${theme.name}');
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'duel page: who joined, count, invite with cooldown ${theme.name}',
      (tester) async {
        final repo = FakeDuels();
        final kit = await PlayKit().overrides();
        Future<void> pump() async {
          await pumpScreen(
            tester,
            ProviderScope(
              key: UniqueKey(),
              overrides: [
                ...kit,
                duelRepositoryProvider.overrideWithValue(repo),
                duelSignalProvider.overrideWithValue(const NoDuelSignal()),
              ],
              child: DuelScreen(key: UniqueKey()),
            ),
            variant: theme,
            captureBoundary: true,
          );
          await settle(tester);
        }

        await pump();
        expect(find.text('Sen katıldın · Hilal bekleniyor'), findsOneWidget);
        expect(find.text('64 seçenek'), findsOneWidget);
        expect(find.text("Hilal'i davet et"), findsOneWidget);
        await preview(tester, 'duel-lobby-${theme.name}');
        await tester.tap(find.byKey(const ValueKey('duel-invite')));
        await settle(tester);
        expect(repo.invites, 1);
        expect(find.text("Hilal'e bildirim gönderildi"), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('duel-invite')));
        await settle(tester);
        expect(repo.invites, 1);
        // Leaving and coming back keeps the rest (same prefs, new screen).
        await pump();
        expect(find.text("Hilal'e bildirim gönderildi"), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('duel-invite')));
        await settle(tester);
        expect(repo.invites, 1);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Geçmiş card: question, then the answer, inside ${theme.name}',
      (tester) async {
        final learned = HistoryDay.fromJson(const {
          'day': '2026-10-11',
          'learned': {
            'prompt': {'tr': 'Seni en çok ne güldürür?'},
            'text': 'Kedinin bize bakışı her seferinde',
            'activity_id': 'a1',
          },
          'activities': [],
          'questions': [],
          'solo': [],
        }).learned!;
        await pumpScreen(
          tester,
          Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(20),
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 170,
                  child: LearnedTile(
                    learned: learned,
                    day: DateTime(2026, 10, 11),
                    partnerName: 'Hilal',
                  ),
                ),
              ),
            ),
          ),
          variant: theme,
          captureBoundary: true,
        );
        final card = tester.getRect(find.byType(LearnedTile));
        final q = tester.getRect(
          find.byKey(const ValueKey('learned-question')),
        );
        final a = tester.getRect(find.byKey(const ValueKey('learned-answer')));
        expect(q.top, lessThan(a.top));
        expect(find.text('CEVAP'), findsOneWidget);
        for (final r in [q, a]) {
          expect(
            card.contains(r.topLeft) &&
                card.contains(r.bottomRight.translate(-1, -1)),
            isTrue,
          );
        }
        await preview(tester, 'learned-${theme.name}');
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('Kendi sorunu sor: photos, copy, formats ${theme.name}', (
      tester,
    ) async {
      final photo = MemoryImage(
        Uint8List.fromList(const [
          0x89,
          0x50,
          0x4E,
          0x47,
          0x0D,
          0x0A,
          0x1A,
          0x0A,
          0x00,
          0x00,
          0x00,
          0x0D,
          0x49,
          0x48,
          0x44,
          0x52,
          0x00,
          0x00,
          0x00,
          0x01,
          0x00,
          0x00,
          0x00,
          0x01,
          0x08,
          0x06,
          0x00,
          0x00,
          0x00,
          0x1F,
          0x15,
          0xC4,
          0x89,
          0x00,
          0x00,
          0x00,
          0x0D,
          0x49,
          0x44,
          0x41,
          0x54,
          0x78,
          0x9C,
          0x63,
          0xF8,
          0xCF,
          0xC0,
          0xF0,
          0x1F,
          0x00,
          0x05,
          0x00,
          0x01,
          0xFF,
          0x89,
          0x99,
          0x3D,
          0x1D,
          0x00,
          0x00,
          0x00,
          0x00,
          0x49,
          0x45,
          0x4E,
          0x44,
          0xAE,
          0x42,
          0x60,
          0x82,
        ]),
      );
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: [
            ...await PlayKit(premium: true).overrides(),
            askedQuestionsProvider.overrideWith((ref) async => const []),
            myAvatarImageProvider.overrideWith((ref) => photo),
            partnerAvatarImageProvider.overrideWith((ref) => photo),
          ],
          child: const AskScreen(),
        ),
        device: _tall,
        variant: theme,
        captureBoundary: true,
      );
      await settle(tester);
      for (final key in ['ask-avatar-me', 'ask-avatar-partner']) {
        final avatar = tester.widget<Avatar>(find.byKey(ValueKey(key)));
        expect(avatar.image, same(photo));
      }
      expect(
        find.text("Hilal'le birlikte cevaplamak istediğin soruyu yaz."),
        findsOneWidget,
      );
      expect(find.textContaining('neyi merak'), findsNothing);
      expect(find.text('Kaç Kalp?'), findsOneWidget);
      expect(find.text('Sırala'), findsOneWidget);
      await preview(tester, 'ask-${theme.name}');
      await tester.tap(find.byKey(const ValueKey('ask-kind-rank')));
      await settle(tester);
      // Three lines to rank from the start.
      expect(find.text('Seçenek 3'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('ask-kind-hearts')));
      await settle(tester);
      expect(find.text('Seçenek 1'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('evidence sheet: body, italic source, Anladım ${theme.name}', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: [
            setEvidenceRepositoryProvider.overrideWithValue(_Evidence()),
          ],
          child: const Scaffold(body: StrengthenSheet(itemId: 'i1')),
        ),
        variant: theme,
        captureBoundary: true,
      );
      await settle(tester);
      expect(find.text('Kısaca'), findsNothing);
      expect(find.text('Nasıl yardım ediyor'), findsNothing);
      expect(find.textContaining('Makale'), findsNothing);
      expect(find.text('Anladım'), findsOneWidget);
      final citation = tester.widget<Text>(
        find.byKey(const ValueKey('strengthen-citation')),
      );
      expect(citation.style?.fontStyle, FontStyle.italic);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'Geçmiş opens a read-only recap; Konuş stays live ${theme.name}',
      (tester) async {
        final kit = PlayKit();
        kit.discussion.messages.add(
          DiscussionMessage.fromJson(const {
            'id': 'm1',
            'activity_id': 'a1',
            'user_id': 'u-hilal',
            'body': 'Bu cevabına çok güldüm',
            'client_id': 'c1',
            'created_at': '2026-10-11T19:00:00Z',
          }),
        );
        final overrides = await kit.overrides();
        await pumpScreen(
          tester,
          ProviderScope(
            overrides: overrides,
            child: const DiscussionScreen(activityId: 'a1', recap: true),
          ),
          variant: theme,
          captureBoundary: true,
        );
        await settle(tester);
        expect(find.byKey(const ValueKey('discussion-recap')), findsOneWidget);
        expect(find.byKey(const ValueKey('recap-messages')), findsOneWidget);
        expect(find.text('Bu cevabına çok güldüm'), findsOneWidget);
        expect(find.byType(TextField), findsNothing);
        await preview(tester, 'recap-${theme.name}');

        await pumpScreen(
          tester,
          ProviderScope(
            key: UniqueKey(),
            overrides: overrides,
            child: const DiscussionScreen(activityId: 'a1'),
          ),
          variant: theme,
        );
        await settle(tester);
        expect(find.byKey(const ValueKey('discussion-recap')), findsNothing);
        expect(find.byType(TextField), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
