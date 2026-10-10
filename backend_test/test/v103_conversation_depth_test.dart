// Atcha HS 1.0.3: quote replies, single-message reactions, photo messages
// (real Storage API) and the live "threads" pulse.
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();
  final h = http.Client();
  tearDownAll(h.close);

  Future<int> upload(TestUser u, String path) async => (await h.post(
        Uri.parse('${env.url}/storage/v1/object/couple-media/$path'),
        headers: {'apikey': env.anonKey, 'Authorization': 'Bearer ${u.accessToken}', 'Content-Type': 'image/jpeg'},
        body: Uint8List.fromList([0xff, 0xd8, 0xff, 0xd9]),
      ))
          .statusCode;
  Future<int> sign(TestUser u, String path) async => (await h.post(
        Uri.parse('${env.url}/storage/v1/object/sign/couple-media/$path'),
        headers: {'apikey': env.anonKey, 'Authorization': 'Bearer ${u.accessToken}', 'Content-Type': 'application/json'},
        body: jsonEncode({'expiresIn': 60}),
      ))
          .statusCode;
  Future<int> pulse(Couple c) async =>
      await Db.scalar(
            "select coalesce((select version from couple_pulse where couple_id=@c::uuid and topic='threads'),0)",
            {'c': c.id},
          )
          as int;

  /// A daily thread both partners can talk in.
  Future<String> thread(Couple c) async {
    final item = (await c.a.today())['item'] as Map;
    await c.a.submit(item['id'] as String, answerFor(item));
    await c.b.submit(item['id'] as String, answerFor(item));
    return item['activity_id'] as String;
  }

  Future<Map> send(TestUser u, String activity, String body, {String? replyTo, String? photo}) async =>
      await u.rpc('send_rich_message', {
            'p_activity': activity,
            'p_memory': null,
            'p_body': body,
            'p_client_id': uuid(),
            'p_reply_to': replyTo,
            'p_photo_path': photo,
            'p_photo_width': photo == null ? null : 600,
            'p_photo_height': photo == null ? null : 800,
          })
          as Map;

  test('quote replies stay in one thread; reactions are shared, bounded and live', () async {
    final c = await linkedCouple('DepthA');
    final other = await linkedCouple('DepthB');
    final act = await thread(c);
    final before = await pulse(c);
    final first = await send(c.a, act, 'Bu akşam ne yapalım?');
    expect(await pulse(c), greaterThan(before), reason: 'a message bumps the threads pulse');
    final reply = await send(c.b, act, 'Film?', replyTo: first['id'] as String);
    expect((reply['reply_to'] as Map)['id'], first['id']);
    expect((reply['reply_to'] as Map)['body'], 'Bu akşam ne yapalım?');

    final otherAct = await thread(other);
    final foreign = await send(other.a, otherAct, 'başka');
    await expectCode(send(c.a, act, 'x', replyTo: foreign['id'] as String), 'invalid_request');

    await c.b.rpc('toggle_message_reaction', {'p_message': first['id'], 'p_emoji': '❤️', 'p_on': true});
    final summary = await c.a.rpc('toggle_message_reaction', {'p_message': first['id'], 'p_emoji': '❤️', 'p_on': true}) as List;
    expect((summary.single as Map)['count'], 2);
    final page = await c.a.rpc('discussion_message_page', {'p_activity': act}) as List;
    final shown = page.cast<Map>().firstWhere((m) => m['id'] == first['id']);
    expect(((shown['reactions'] as List).single as Map)['count'], 2);
    await expectCode(
      other.a.rpc('toggle_message_reaction', {'p_message': first['id'], 'p_emoji': '❤️', 'p_on': true}),
      'not_found',
    );
    await expectCode(
      c.a.rpc('toggle_message_reaction', {'p_message': first['id'], 'p_emoji': '<b>', 'p_on': true}),
      'invalid_request',
    );
    expect(await other.a.select('message_reactions?message_id=eq.${first['id']}'), isEmpty);
    await expectDenied(c.a.client.from('message_reactions').insert({
      'message_id': first['id'], 'user_id': c.a.id, 'emoji': '🙂',
    }));
    await expectCode(send(c.a, act, '   '), 'invalid_request');
  });

  test('photo messages: own thread path only, partner reads, outsiders cannot, deletion queues the file', () async {
    final c = await linkedCouple('DepthPhoto');
    final other = await linkedCouple('DepthPhotoOther');
    final act = await thread(c);
    final path = '${c.id}/$act/${uuid().replaceAll('-', '')}.jpg';
    expect(await upload(c.a, path), 200);
    final msg = await send(c.a, act, '', photo: path);
    expect((msg['photo'] as Map)['path'], path);
    expect(await sign(c.b, path), 200);
    expect(await sign(other.a, path), isNot(200));

    final otherAct = await thread(other);
    expect(await upload(c.a, '${other.id}/$otherAct/${uuid().replaceAll('-', '')}.jpg'), isNot(200));
    await expectCode(send(c.a, act, 'x', photo: '${c.id}/$act/${uuid().replaceAll('-', '')}.jpg'), 'invalid_request',
        );
    await expectCode(send(c.a, act, 'x', photo: '../$path'), 'invalid_request');

    await c.a.rpc('delete_my_account');
    expect(
      await Db.scalar('select count(*) from media_deletion_queue where storage_path = @p', {'p': path}),
      1,
      reason: 'the photo leaves with the deleted thread',
    );
  });

  test('memory and item reactions refresh open threads', () async {
    final c = await linkedCouple('DepthPulse');
    final memory = await c.a.client.from('memories').insert({
      'couple_id': c.id, 'title': 'Pulse', 'happened_on': '2025-10-10',
    }).select('id').single();
    final before = await pulse(c);
    await c.b.rpc('toggle_memory_reaction', {'p_memory': memory['id'], 'p_emoji': '❤️', 'p_on': true});
    expect(await pulse(c), greaterThan(before));
  });
}
