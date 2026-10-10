// Atcha HS 1.0.3: Yolculuklar — catalog, Atcha+ gate, progress from finished
// guides after the start, isolation, and history after access ends.
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();

  Future<List<Map>> catalog(TestUser u) async => (await u.rpc('journey_catalog') as List).cast<Map>();

  Future<void> finishGuide(Couple c, String guide) async {
    final act = await c.a.rpc('start_guide', {'p_guide': guide, 'p_client_id': uuid()}) as String;
    final s = await c.a.rpc('get_session', {'p_activity': act}) as Map;
    for (final u in [c.a, c.b]) {
      for (final item in (s['items'] as List).cast<Map>()) {
        await u.submit(item['id'] as String, answerFor(item));
      }
    }
  }

  test('three five-day journeys built from existing guides', () async {
    final c = await linkedCouple('JourneyCat');
    final list = await catalog(c.a);
    expect(list.map((j) => j['id']), ['j_yakinlasmak', 'j_takdir', 'j_gelecek']);
    for (final j in list) {
      expect(j['total_days'], 5);
      expect(j['done_days'], 0);
      expect(j['started_at'], isNull);
      expect(j['locked'], isFalse, reason: 'the 72 h preview is full Atcha+');
      expect((j['steps'] as List).every((s) => (s as Map)['guide_title'] != null), isTrue);
    }
    expect(
      await Db.scalar('select count(*) from journey_steps s left join guides g on g.id = s.guide_id where g.id is null or not g.is_active'),
      0,
    );
  });

  test('progress counts only guides finished after the start; no streak, nothing lost', () async {
    final c = await linkedCouple('JourneyRun');
    final other = await linkedCouple('JourneyOther');
    await finishGuide(c, 'g_kesintisiz_dinleme');
    var j = await c.a.rpc('start_journey', {'p_journey': 'j_yakinlasmak'}) as Map;
    expect(j['done_days'], 0, reason: 'a guide played before the start does not count');
    expect(j['next_day'], 1);
    await finishGuide(c, 'g_v103_once_anla');
    j = (await catalog(c.b)).firstWhere((x) => x['id'] == 'j_yakinlasmak');
    expect(j['done_days'], 1);
    expect(j['next_day'], 1, reason: 'days can be done in any order; the first open one is next');
    expect(((j['steps'] as List)[2] as Map)['done'], isTrue);
    expect((await catalog(other.a)).firstWhere((x) => x['id'] == 'j_yakinlasmak')['started_at'], isNull);
    expect(await other.a.select('couple_journeys?couple_id=eq.${c.id}'), isEmpty);
    // Access ends: the started journey stays open; a new one needs Atcha+.
    await endPreview(c.id);
    final after = await catalog(c.a);
    expect(after.firstWhere((x) => x['id'] == 'j_yakinlasmak')['locked'], isFalse);
    expect(after.firstWhere((x) => x['id'] == 'j_takdir')['locked'], isTrue);
    await expectCode(c.a.rpc('start_journey', {'p_journey': 'j_takdir'}), 'premium_required');
    expect((await c.a.rpc('start_journey', {'p_journey': 'j_yakinlasmak'}) as Map)['done_days'], 1);
    await expectCode(c.a.rpc('start_journey', {'p_journey': 'j_nope'}), 'not_found');
    for (final fn in ['journey_catalog', 'start_journey']) {
      expectRefused(await anonRpc(fn, fn == 'start_journey' ? {'p_journey': 'j_takdir'} : null), what: fn);
    }
    await expectDenied(c.a.client.from('couple_journeys').insert({'couple_id': c.id, 'journey_id': 'j_gelecek'}));
  });
}
