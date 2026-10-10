import 'package:atcha/design/art/art.dart';
import 'package:atcha/features/inbox/domain/inbox_entry.dart';
import 'package:atcha/features/question/data/set_evidence_repository.dart';
import 'package:flutter/widgets.dart' show ValueKey;

import 'support/play_world.dart';
import 'support/screens.dart';

ScreenWorld evidenceWorld() {
  final w = ScreenWorld.couple()..seedPlay();
  final source = SetEvidence.fromJson(const {
    'set_type': 'guide',
    'set_id': 'g_gunun_sonunda',
    'applies': {
      'tr':
          'Kısa bir anı anlatın ve partnerinizin deneyimini sırayla dinleyin.',
    },
    'source': {
      'citation': 'Reis ve ark. (2010). Are you happy for me?',
      'summary': {
        'tr': 'Güzel bir olayı anlatmak ve karşı tarafın ilgiyle karşılaması, olayın değerini ve karşıdakine duyulan güveni artırdı.',
      },
      'limits': {
        'tr': 'Bulgular genel eğilimleri gösterir; her çift için aynı sonucu vaat etmez.',
      },
      'url': 'https://doi.org/10.1037/a0018344',
    },
  });
  for (final id in w.answers.items.keys) {
    w.evidence.rows[id] = source;
  }
  w.startedGuide('g_gunun_sonunda');
  for (final item in w.guides.sessions['guide-act-1']!.session.items) {
    w.evidence.rows[item.id] = source;
  }
  for (final family in ['would_you_rather', 'red_green', 'predict']) {
    final round = Showcase.round(family);
    w.play.sessions[round.id] = round;
    for (final item in round.items) {
      w.evidence.rows[item.id] = source;
    }
  }
  return w;
}

ScreenWorld inboxWorld() {
  final w = evidenceWorld();
  w.inbox
    ..unseen = 2
    ..rows = [
      InboxEntry(
        id: 2,
        kind: 'discussion_message',
        section: InboxSection.messages,
        createdAt: w.now.subtract(const Duration(minutes: 8)),
        targetType: 'thread',
        targetId: 'a0000000-0000-4000-8000-000000000001',
        unread: true,
        count: 3,
      ),
      InboxEntry(
        id: 1,
        kind: 'memory_added',
        section: InboxSection.activity,
        createdAt: w.now.subtract(const Duration(hours: 8)),
        targetType: 'memory',
        targetId: 'a0000000-0000-4000-8000-000000000002',
      ),
    ];
  return w;
}

void main() {
  surface('continuation', () {
    shot(
      'inbox_badge',
      world: inboxWorld,
      at: Routes.today,
      act: (s) async {
        final bell = find.byKey(const ValueKey('top-actions-bell'));
        expect(s.tester.getSize(bell).height, greaterThanOrEqualTo(48));
        expect(find.byKey(const ValueKey('top-actions-badge')), findsOneWidget);
      },
    );
    shot(
      'inbox',
      world: inboxWorld,
      at: Routes.today,
      act: (s) async {
        await s.tap(find.byKey(const ValueKey('top-actions-bell')));
        expect(s.world.inbox.seenCalls, 1);
      },
    );
    shot(
      'biz_actions',
      world: inboxWorld,
      at: Routes.us,
      act: (s) async {
        expect(
          find.byKey(const ValueKey('top-actions-settings')),
          findsOneWidget,
        );
      },
    );
    shot('settings', world: evidenceWorld, at: Routes.settings);
    shot(
      'settings_full',
      world: evidenceWorld,
      at: Routes.settings,
      fullPage: true,
    );
    shot(
      'settings_name',
      world: evidenceWorld,
      at: Routes.settings,
      act: (s) => s.tap(find.byKey(const ValueKey('settings-edit-name'))),
    );
    shot('explore', world: evidenceWorld, at: Routes.play);
    shot(
      'ideas_full',
      world: evidenceWorld,
      at: Routes.dateIdeas,
      fullPage: true,
    );
    for (final art in [
      AtchaArtwork.dateEvde,
      AtchaArtwork.dateDisarida,
      AtchaArtwork.dateYemek,
      AtchaArtwork.dateKulturSanat,
      AtchaArtwork.dateDoga,
      AtchaArtwork.dateRomantik,
      AtchaArtwork.dateUcretsizBasit,
      AtchaArtwork.dateUzakMesafe,
    ]) {
      shot(
        'idea_${art.name.toLowerCase()}',
        world: evidenceWorld,
        at: Routes.dateIdeas,
        act: (s) async {
          final idea = s.world.ideas.ideas.firstWhere(
            (i) => dateIdeaArtwork(i) == art,
          );
          final title = find.text(idea.title.resolve('tr'));
          await s.scrollTo(title);
          await s.tap(title);
        },
      );
    }
    shot(
      'guides_full',
      world: evidenceWorld,
      at: Routes.guides,
      fullPage: true,
    );
    for (final id in [
      'g_kesintisiz_dinleme',
      'g_gunun_sonunda',
      'g_bes_yil_sonra',
      'g_tartismadan_sonra',
    ]) {
      shot('guide_$id', world: evidenceWorld, at: Routes.guide(id));
    }
    shot(
      'question_evidence',
      world: evidenceWorld,
      at: Routes.answer(Showcase.dailyItemId),
    );
    shot(
      'evidence_sheet',
      world: evidenceWorld,
      at: Routes.answer(Showcase.dailyItemId),
      act: (s) => s.tapText(s.t.strengthenTitle),
    );
    for (final family in ['would_you_rather', 'red_green', 'predict']) {
      shot(
        'round_$family',
        world: evidenceWorld,
        at: Routes.session(Showcase.roundId(family)),
        act: (s) async {
          expect(find.text(s.t.strengthenTitle), findsOneWidget);
        },
      );
    }
    shot(
      'guide_evidence',
      world: evidenceWorld,
      at: Routes.guideSession('guide-act-1'),
      act: (s) async {
        await s.tapText(s.t.guideNext);
        await s.tapText(s.t.guideNext);
      },
    );
  });
}
