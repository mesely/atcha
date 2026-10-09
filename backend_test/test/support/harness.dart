// Shared harness for the backend tests. Talks to the local stack started by
// tool/local_stack/start.sh through the real gateway (GoTrue + PostgREST) with
// real user JWTs. A superuser Postgres connection is used only for fixtures,
// time travel (expiring invites, aging ended couples) and assertions about
// rows a client must not be able to see.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:postgres/postgres.dart';
import 'package:supabase/supabase.dart';
import 'package:test/test.dart';

const tz = 'Europe/Istanbul';

class StackEnv {
  StackEnv(this.url, this.anonKey, this.serviceKey, this.dbUrl);
  final String url;
  final String anonKey;
  final String serviceKey;
  final Uri dbUrl;

  static StackEnv load() {
    final path = Platform.environment['ATCHA_STACK_ENV'] ?? _defaultEnvPath();
    final file = File(path);
    if (!file.existsSync()) {
      throw StateError('Missing $path. Run tool/local_stack/start.sh first.');
    }
    final map = <String, String>{};
    for (final line in file.readAsLinesSync()) {
      final i = line.indexOf('=');
      if (i > 0) map[line.substring(0, i)] = line.substring(i + 1);
    }
    return StackEnv(
      map['SUPABASE_URL']!,
      map['SUPABASE_ANON_KEY']!,
      map['SUPABASE_SERVICE_ROLE_KEY']!,
      Uri.parse(map['DATABASE_URL']!),
    );
  }

  static String _defaultEnvPath() {
    // Works from backend_test/ (dart test) and from the repo root.
    for (final p in ['../tool/.stack/env', 'tool/.stack/env']) {
      if (File(p).existsSync()) return p;
    }
    return '../tool/.stack/env';
  }
}

final env = StackEnv.load();
final _rand = Random.secure();
final runId =
    '${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}${_rand.nextInt(1 << 20).toRadixString(36)}';
var _userSeq = 0;
final _clients = <SupabaseClient>[];

String uuid() {
  final b = List<int>.generate(16, (_) => _rand.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
}

// ─────────────────────────────────────────────────────────────────────────────
// Users
// ─────────────────────────────────────────────────────────────────────────────
class TestUser {
  TestUser(this.label, this.client, this.id, this.email, this.accessToken);
  final String label;
  final SupabaseClient client;
  final String id;
  final String email;
  final String accessToken;

  Future<dynamic> rpc(String fn, [Map<String, dynamic>? params]) =>
      client.rpc(fn, params: params ?? {});

  /// Raw REST call with this user's JWT (for filters/headers the SDK hides).
  Future<RestResponse> rest(
    String method,
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) =>
      restCall(method, path, token: accessToken, body: body, headers: headers);

  Future<List<dynamic>> select(String path) async {
    final r = await rest('GET', path);
    expect(r.status, 200, reason: 'GET $path -> ${r.status} ${r.body}');
    return r.json as List<dynamic>;
  }

  Future<Map<String, dynamic>> today() async =>
      (await rpc('get_today', {'p_timezone': tz})) as Map<String, dynamic>;

  Future<Map<String, dynamic>> submit(
    String item,
    Map<String, dynamic> value, {
    Map<String, dynamic>? prediction,
    String? clientId,
  }) async {
    return (await rpc('submit_answer', {
          'p_item': item,
          'p_value': value,
          'p_prediction': prediction,
          'p_client_id': clientId ?? uuid(),
        }))
        as Map<String, dynamic>;
  }

  @override
  String toString() => 'TestUser($label)';
}

SupabaseClient _newClient(String key) {
  final c = SupabaseClient(
    env.url,
    key,
    authOptions: const AuthClientOptions(
      autoRefreshToken: false,
      authFlowType: AuthFlowType.implicit,
    ),
  );
  _clients.add(c);
  return c;
}

Future<TestUser> newUser(String label) async {
  final c = _newClient(env.anonKey);
  final email = 't_${runId}_${label.toLowerCase()}_${_userSeq++}@atcha.test';
  final res = await c.auth.signUp(
    email: email,
    password: 'Pw-$runId-x9!',
    data: {'display_name': label},
  );
  expect(
    res.session,
    isNotNull,
    reason: 'GoTrue autoconfirm must return a session',
  );
  await c.rpc(
    'accept_legal',
    params: {
      'p_adult': true,
      'p_terms_version': '2026-10-09',
      'p_privacy_version': '2026-10-09',
    },
  );
  return TestUser(label, c, res.user!.id, email, res.session!.accessToken);
}

/// Service-role client (what edge functions use). Bypasses RLS.
final service = _newClient(env.serviceKey);

Future<void> disposeClients() async {
  for (final c in _clients) {
    await c.dispose();
  }
  _clients.clear();
  await Db.close();
}

class Couple {
  Couple(this.a, this.b, this.id);
  final TestUser a;
  final TestUser b;
  final String id;
}

/// A invites, B accepts. Both have a daily item afterwards (A called get_today).
Future<Couple> linkedCouple(String tag) async {
  final a = await newUser('${tag}A');
  final b = await newUser('${tag}B');
  await a.today();
  final code = ((await a.rpc('create_invite')) as List).first['code'] as String;
  final acc =
      ((await b.rpc('accept_invite', {'p_code': code})) as List).first as Map;
  expect(acc['restored'], false);
  return Couple(a, b, acc['couple_id'] as String);
}

/// Flirty content is on by default; tests about its absence start from both
/// partners switching it off.
Future<void> optOutFlirty(Couple c) async {
  await c.a.rpc('set_flirty_consent', {'p_allow': false});
  await c.b.rpc('set_flirty_consent', {'p_allow': false});
}

// ─────────────────────────────────────────────────────────────────────────────
// Raw REST
// ─────────────────────────────────────────────────────────────────────────────
class RestResponse {
  RestResponse(this.status, this.body, this.headers);
  final int status;
  final String body;
  final Map<String, String> headers;
  dynamic get json => body.isEmpty ? null : jsonDecode(body);
  bool get ok => status >= 200 && status < 300;
  String? get code => json is Map ? (json as Map)['code'] as String? : null;
  String? get message =>
      json is Map ? (json as Map)['message'] as String? : null;
  @override
  String toString() => 'HTTP $status $body';
}

final _http = http.Client();

/// [token] null = anon key (no user). Pass `''` to send no Authorization.
Future<RestResponse> restCall(
  String method,
  String path, {
  String? token,
  Object? body,
  Map<String, String>? headers,
  String? apikey,
}) async {
  final uri = Uri.parse('${env.url}/rest/v1/$path');
  final req = http.Request(method, uri);
  req.headers['apikey'] = apikey ?? env.anonKey;
  final t = token ?? env.anonKey;
  if (t.isNotEmpty) req.headers['Authorization'] = 'Bearer $t';
  req.headers['Content-Type'] = 'application/json';
  req.headers['Accept'] = 'application/json';
  if (headers != null) req.headers.addAll(headers);
  if (body != null) req.body = jsonEncode(body);
  final res = await http.Response.fromStream(await _http.send(req));
  return RestResponse(res.statusCode, res.body, res.headers);
}

Future<RestResponse> anonRpc(String fn, [Map<String, dynamic>? params]) =>
    restCall('POST', 'rpc/$fn', body: params ?? {});

// ─────────────────────────────────────────────────────────────────────────────
// Error assertions
// ─────────────────────────────────────────────────────────────────────────────
/// Expects the SDK call to fail with a stable error code in the message.
Future<void> expectCode(Future<dynamic> f, String code) async {
  try {
    final v = await f;
    fail('expected "$code" but call succeeded with: $v');
  } on PostgrestException catch (e) {
    expect(
      e.message,
      code,
      reason: 'full error: ${e.code} ${e.message} ${e.details}',
    );
  }
}

/// Expects a privilege/RLS denial (42501) from the SDK.
Future<void> expectDenied(Future<dynamic> f) async {
  try {
    final v = await f;
    fail('expected permission denied but call succeeded with: $v');
  } on PostgrestException catch (e) {
    expect(
      e.code,
      anyOf('42501', 'PGRST202', '401', '403'),
      reason: 'full error: ${e.code} ${e.message}',
    );
  }
}

/// HTTP response must be a refusal (no data): 401/403/404, or 2xx with [] / null.
void expectNoData(RestResponse r, {String? what}) {
  final why = '${what ?? ''} -> $r';
  if (r.ok) {
    final j = r.json;
    expect(j == null || (j is List && j.isEmpty), isTrue, reason: why);
  } else {
    expect(r.status, anyOf(401, 403, 404), reason: why);
  }
}

void expectRefused(RestResponse r, {String? what}) {
  expect(r.ok, isFalse, reason: '${what ?? ''} -> $r');
  expect(
    r.status,
    anyOf(400, 401, 403, 404, 409),
    reason: '${what ?? ''} -> $r',
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Answers by format
// ─────────────────────────────────────────────────────────────────────────────
Map<String, dynamic> answerFor(Map item, {int variant = 0, String? text}) {
  switch (item['format']) {
    case 'text':
      return {'text': text ?? 'answer $variant $runId'};
    case 'choice':
    case 'binary':
      final opts = item['options'] as List;
      return {'choice': opts[variant % opts.length]['id']};
    case 'scale':
      return {'scale': 1 + variant % 5};
    case 'who':
      return {'who': variant.isEven ? 'me' : 'partner'};
  }
  throw StateError('unknown format ${item['format']}');
}

// ─────────────────────────────────────────────────────────────────────────────
// Database (superuser) — fixtures, time travel and hidden-state assertions.
// ─────────────────────────────────────────────────────────────────────────────
class Db {
  static Connection? _conn;

  static Future<Connection> open() async {
    final u = env.dbUrl;
    final info = u.userInfo.split(':');
    return Connection.open(
      Endpoint(
        host: u.host,
        port: u.port == 0 ? 5432 : u.port,
        database: u.pathSegments.first,
        username: info[0],
        password: info.length > 1 ? info[1] : null,
      ),
      settings: const ConnectionSettings(sslMode: SslMode.disable),
    );
  }

  static Future<Connection> get conn async => _conn ??= await open();

  static Future<Result> sql(String q, [Map<String, dynamic>? params]) async =>
      (await conn).execute(Sql.named(q), parameters: params);

  static Future<dynamic> scalar(
    String q, [
    Map<String, dynamic>? params,
  ]) async {
    final r = await sql(q, params);
    return r.isEmpty ? null : r.first[0];
  }

  static Future<void> close() async {
    await _conn?.close();
    _conn = null;
  }
}

/// Runs [body] as an `authenticated` Postgres session for [uid], exactly like
/// PostgREST/Storage do (`set role` + `request.jwt.claims`). Always rolls back.
Future<T> asUser<T>(
  String? uid,
  Future<T> Function(Connection c) body, {
  String role = 'authenticated',
}) async {
  final c = await Db.open();
  try {
    await c.execute('begin');
    await c.execute('set local role $role');
    await c.execute(
      Sql.named("select set_config('request.jwt.claims', @c, true)"),
      parameters: {
        'c': jsonEncode({if (uid != null) 'sub': uid, 'role': role}),
      },
    );
    return await body(c);
  } finally {
    try {
      await c.execute('rollback');
    } catch (_) {}
    await c.close();
  }
}

/// Minimal catalog owned by the tests (ids prefixed `t_`), independent of
/// supabase/seed.sql. Daily questions get very low ranks so they are picked
/// first for every fresh couple.
Future<void> ensureFixtures() async {
  final c = await Db.open();
  try {
    await c.execute('''
insert into public.game_types (id, title, subtitle, mode, round_size, sort_order) values
  ('t_match',   '{"tr":"T eşleş","en":"T match"}',   '{"tr":"t"}', 'match',   3, 900),
  ('t_pchoice', '{"tr":"T tahmin seç"}',              '{"tr":"t"}', 'predict', 1, 901),
  ('t_pscale',  '{"tr":"T tahmin ölçek"}',            '{"tr":"t"}', 'predict', 1, 902),
  ('t_ptext',   '{"tr":"T tahmin metin"}',            '{"tr":"t"}', 'predict', 1, 903),
  ('t_who',     '{"tr":"T hangimiz"}',                '{"tr":"t"}', 'who',     1, 904)
on conflict (id) do update set mode = excluded.mode, round_size = excluded.round_size, is_active = true;

insert into public.content_packs (id, title, description, tone, is_premium, sort_order) values
  ('t_daily',   '{"tr":"T günlük"}',  '{"tr":"t"}', 'light', false, 900),
  ('t_free',    '{"tr":"T ücretsiz"}','{"tr":"t"}', 'light', false, 901),
  ('t_premium', '{"tr":"T premium"}', '{"tr":"t"}', 'deep',  true,  902),
  ('t_flirty',  '{"tr":"T flörtöz"}', '{"tr":"t"}', 'flirty', false, 903)
on conflict (id) do update set is_premium = excluded.is_premium, tone = excluded.tone, is_active = true;

insert into public.date_ideas (id, title, body, tags, budget, is_premium, sort_order) values
  ('t_idea_free', '{"tr":"T ücretsiz fikir"}', '{"tr":"t"}', array['evde'], 0, false, 900),
  ('t_idea_prem', '{"tr":"T premium fikir"}',  '{"tr":"t"}', array['disarida'], 2, true, 901)
on conflict (id) do update set is_premium = excluded.is_premium, is_active = true;

insert into public.questions (id, pack_id, game_type_id, format, prompt, options, scale_labels, tone, daily_rank) values
  ('t_daily_text',   't_daily', null, 'text', '{"tr":"T bugün seni ne güldürdü?","en":"T what made you laugh?"}', null, null, 'light', -1000000),
  ('t_daily_choice', 't_daily', null, 'choice', '{"tr":"T kahve mi çay mı?"}',
     '[{"id":"a","label":{"tr":"Kahve"}},{"id":"b","label":{"tr":"Çay"}}]', null, 'light', -999999),
  ('t_m_choice_1', 't_free', 't_match', 'choice', '{"tr":"T deniz mi dağ mı?"}',
     '[{"id":"a","label":{"tr":"Deniz"}},{"id":"b","label":{"tr":"Dağ"}},{"id":"c","label":{"tr":"İkisi"}}]', null, 'light', null),
  ('t_m_choice_2', 't_free', 't_match', 'choice', '{"tr":"T sabah mı akşam mı?"}',
     '[{"id":"a","label":{"tr":"Sabah"}},{"id":"b","label":{"tr":"Akşam"}}]', null, 'light', null),
  ('t_m_choice_3', 't_free', 't_match', 'binary', '{"tr":"T evet mi hayır mı?"}',
     '[{"id":"y","label":{"tr":"Evet"}},{"id":"n","label":{"tr":"Hayır"}}]', null, 'light', null),
  ('t_prem_1', 't_premium', 't_match', 'choice', '{"tr":"T PREMIUM soru 1"}',
     '[{"id":"a","label":{"tr":"A"}},{"id":"b","label":{"tr":"B"}}]', null, 'deep', null),
  ('t_prem_2', 't_premium', 't_match', 'choice', '{"tr":"T PREMIUM soru 2"}',
     '[{"id":"a","label":{"tr":"A"}},{"id":"b","label":{"tr":"B"}}]', null, 'deep', null),
  ('t_pc_choice', 't_free', 't_pchoice', 'choice', '{"tr":"T hangi renk?"}',
     '[{"id":"r","label":{"tr":"Kırmızı"}},{"id":"g","label":{"tr":"Yeşil"}},{"id":"b","label":{"tr":"Mavi"}}]', null, 'light', null),
  ('t_ps_scale', 't_free', 't_pscale', 'scale', '{"tr":"T ne kadar yorgunsun?"}', null,
     '{"min":{"tr":"Hiç"},"max":{"tr":"Çok"}}', 'light', null),
  ('t_pt_text', 't_free', 't_ptext', 'text', '{"tr":"T en sevdiğin yemek?"}', null, null, 'light', null),
  ('t_who_1', 't_free', 't_who', 'who', '{"tr":"T hangimiz daha dağınık?"}', null, null, 'light', null),
  ('t_flirty_1', 't_flirty', 't_match', 'binary', '{"tr":"T FLÖRTÖZ soru"}',
     '[{"id":"y","label":{"tr":"Evet"}},{"id":"n","label":{"tr":"Hayır"}}]', null, 'flirty', null)
on conflict (id) do update set pack_id = excluded.pack_id, game_type_id = excluded.game_type_id,
  format = excluded.format, options = excluded.options, daily_rank = excluded.daily_rank, is_active = true;
''', queryMode: QueryMode.simple);
    await c.execute(_round4Fixtures, queryMode: QueryMode.simple);
  } finally {
    await c.close();
  }
}

/// Round 4 fixtures (daily formats, guides, a mixed-tone pack). Daily items
/// rank far above the onboarding run (<= 14), so the first two days of every
/// fresh couple still get t_daily_text and t_daily_choice.
const _round4Fixtures = r'''
-- Its own game type, so t_match rounds (and their tests) never draw from it.
insert into public.game_types (id, title, subtitle, mode, round_size, sort_order) values
  ('t_mix', '{"tr":"T karışık oyun"}', '{"tr":"t"}', 'match', 2, 905)
on conflict (id) do update set mode = excluded.mode, round_size = excluded.round_size, is_active = true;

insert into public.content_packs (id, title, description, tone, is_premium, sort_order, art) values
  ('t_mixed', '{"tr":"T karışık"}', '{"tr":"t"}', 'light', false, 904, 'puzzle')
on conflict (id) do update set is_premium = excluded.is_premium, tone = excluded.tone, is_active = true, art = excluded.art;

update public.questions set follow_up = '{"tr":"T SONRA KONUŞ","en":"T TALK LATER"}' where id = 't_daily_text';

insert into public.questions (id, pack_id, game_type_id, format, prompt, options, scale_labels, tone, daily_rank, presentation, follow_up) values
  ('t_daily_q2', 't_daily', null, 'text', '{"tr":"T düz soru","en":"T plain question"}', null, null, 'light', 900000, 'question', null),
  ('t_daily_wyr', 't_daily', null, 'binary', '{"tr":"T deniz mi dağ mı?","en":"T sea or mountain?"}',
     '[{"id":"a","label":{"tr":"Deniz","en":"Sea"}},{"id":"b","label":{"tr":"Dağ","en":"Mountain"}}]', null, 'light', 900001, 'would_you_rather', null),
  ('t_daily_checkin', 't_daily', null, 'scale', '{"tr":"T bugün nasılsın?","en":"T how are you?"}', null,
     '{"min":{"tr":"Yorgun","en":"Tired"},"max":{"tr":"İyi","en":"Good"}}', 'light', 900002, 'check_in', null),
  ('t_daily_pred', 't_daily', null, 'choice', '{"tr":"T kahve mi çay mı, tahmin et","en":"T coffee or tea, guess"}',
     '[{"id":"a","label":{"tr":"Kahve","en":"Coffee"}},{"id":"b","label":{"tr":"Çay","en":"Tea"}}]', null, 'light', 900003, 'prediction', null),
  ('t_daily_memory', 't_daily', null, 'text', '{"tr":"T ilk buluşma","en":"T first date"}', null, null, 'light', 900004, 'memory_prompt', null),
  ('t_daily_challenge', 't_daily', null, 'text', '{"tr":"T bugün birlikte yürüyün","en":"T walk together"}', null, null, 'light', 900005, 'tiny_challenge', null),
  ('t_daily_convo', 't_daily', null, 'text', '{"tr":"T derin sohbet","en":"T deep talk"}', null, null, 'deep', 900006, 'conversation',
     '{"tr":"T SOHBET DEVAMI","en":"T TALK MORE"}'),
  ('t_daily_flirty', 't_daily', null, 'text', '{"tr":"T FLÖRTÖZ GÜNLÜK","en":"T FLIRTY DAILY"}', null, null, 'flirty', 900007, 'question', null),
  ('t_mix_1', 't_mixed', 't_mix', 'binary', '{"tr":"T karışık 1"}',
     '[{"id":"a","label":{"tr":"A"}},{"id":"b","label":{"tr":"B"}}]', null, 'light', null, null, null),
  ('t_mix_flirty', 't_mixed', 't_mix', 'binary', '{"tr":"T KARIŞIK FLÖRTÖZ"}',
     '[{"id":"a","label":{"tr":"A"}},{"id":"b","label":{"tr":"B"}}]', null, 'flirty', null, null, null)
on conflict (id) do update set pack_id = excluded.pack_id, game_type_id = excluded.game_type_id, format = excluded.format,
  options = excluded.options, scale_labels = excluded.scale_labels, tone = excluded.tone, daily_rank = excluded.daily_rank,
  presentation = excluded.presentation, follow_up = excluded.follow_up, is_active = true;

update public.date_ideas set art = 'coffee', minutes = 30 where id = 't_idea_free';
update public.date_ideas set art = 'theatre', minutes = 180 where id = 't_idea_prem';

insert into public.guides (id, pack_id, category, title, subtitle, intro, minutes, tone, is_premium, art, sort_order, steps) values
  ('t_guide_free', 't_free', 'conversation', '{"tr":"T rehber","en":"T guide"}', '{"tr":"T alt","en":"T sub"}',
   '{"tr":"T giriş","en":"T intro"}', 5, 'light', false, 'coffee', 900,
   '[{"kind":"read","body":{"tr":"T OKU","en":"T READ"}},
     {"kind":"answer","prompt":{"tr":"T rehber metin sorusu","en":"T guide text"},"format":"text"},
     {"kind":"together","title":{"tr":"T birlikte","en":"T together"},"body":{"tr":"T BİRLİKTE","en":"T TOGETHER"},"timer_seconds":60},
     {"kind":"answer","prompt":{"tr":"T rehber seçim","en":"T guide choice"},"format":"choice",
      "options":[{"id":"a","label":{"tr":"A","en":"A"}},{"id":"b","label":{"tr":"B","en":"B"}}]}]'),
  ('t_guide_prem', 't_premium', 'repair', '{"tr":"T premium rehber","en":"T premium guide"}', '{"tr":"T alt","en":"T sub"}',
   '{"tr":"T premium giriş","en":"T premium intro"}', 10, 'deep', true, 'tea', 901,
   '[{"kind":"read","body":{"tr":"T PREMIUM REHBER GİZLİ OKUMA","en":"T PREMIUM SECRET READ"}},
     {"kind":"together","body":{"tr":"T PREMIUM REHBER GİZLİ BİRLİKTE","en":"T PREMIUM SECRET TOGETHER"}},
     {"kind":"answer","prompt":{"tr":"T PREMIUM REHBER GİZLİ SORU","en":"T PREMIUM SECRET PROMPT"},"format":"scale",
      "scale_labels":{"min":{"tr":"Az","en":"Low"},"max":{"tr":"Çok","en":"High"}}}]'),
  ('t_guide_flirty', 't_flirty', 'ritual', '{"tr":"T flörtöz rehber","en":"T flirty guide"}', '{"tr":"T alt","en":"T sub"}',
   '{"tr":"T FLÖRTÖZ GİRİŞ","en":"T FLIRTY INTRO"}', 5, 'flirty', false, 'wine', 902,
   '[{"kind":"read","body":{"tr":"T FLÖRTÖZ OKU","en":"T FLIRTY READ"}},
     {"kind":"together","body":{"tr":"T FLÖRTÖZ BİRLİKTE","en":"T FLIRTY TOGETHER"}},
     {"kind":"answer","prompt":{"tr":"T FLÖRTÖZ SORU","en":"T FLIRTY PROMPT"},"format":"text"}]')
on conflict (id) do update set pack_id = excluded.pack_id, is_premium = excluded.is_premium, tone = excluded.tone,
  steps = excluded.steps, is_active = true;
''';

/// Grants [user] an active subscription exactly as the verify-purchase edge
/// function does: a service-role insert into `purchases`.
Future<void> grantPremium(
  TestUser user, {
  Duration validFor = const Duration(days: 30),
  String status = 'active',
}) async {
  await service.from('purchases').insert({
    'user_id': user.id,
    'platform': 'app_store',
    'product_id': 'atcha_plus_monthly',
    'store_ref': 't_${uuid()}',
    'status': status,
    'auto_renewing': true,
    'expires_at': DateTime.now().toUtc().add(validFor).toIso8601String(),
    'environment': 'sandbox',
  });
}

/// Ends a couple's three-day Atcha+ preview (as if it had run out), so the
/// couple is on the free plan unless someone paid.
Future<void> endPreview(String coupleId) => Db.sql(
  "update couples set preview_started_at = now() - interval '4 days', "
  "preview_expires_at = now() - interval '1 day' where id = @c",
  {'c': coupleId},
);

/// A linked couple on the free plan (preview over, nobody paid).
Future<Couple> freeCouple(String tag) async {
  final c = await linkedCouple(tag);
  await endPreview(c.id);
  return c;
}

void setUpHarness() {
  setUpAll(ensureFixtures);
  tearDownAll(disposeClients);
}
