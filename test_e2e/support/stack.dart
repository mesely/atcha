// Real-backend plumbing for the E2E suite: the local stack's keys, the mail
// catcher, a network the test can unplug, and partner clients driven from
// Dart. Nothing here fakes the backend; every call goes over HTTP to the
// stack started by `tool/local_stack/start.sh`.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Keys written by `tool/local_stack/start.sh` (gitignored).
class StackEnv {
  StackEnv._(this.url, this.anonKey, this.serviceKey, this.mailDir);

  final String url;
  final String anonKey;
  final String serviceKey;
  final Directory mailDir;

  static const path = 'tool/.stack/env';

  /// Null when the stack has never been started on this machine.
  static StackEnv? tryLoad() {
    final file = File(Platform.environment['ATCHA_STACK_ENV'] ?? path);
    if (!file.existsSync()) return null;
    final map = <String, String>{};
    for (final line in file.readAsLinesSync()) {
      final i = line.indexOf('=');
      if (i > 0) map[line.substring(0, i)] = line.substring(i + 1);
    }
    final url = map['SUPABASE_URL'];
    final anon = map['SUPABASE_ANON_KEY'];
    final service = map['SUPABASE_SERVICE_ROLE_KEY'];
    if (url == null || anon == null || service == null) return null;
    return StackEnv._(
      url,
      anon,
      service,
      Directory(map['MAIL_DIR'] ?? 'tool/.stack/mail'),
    );
  }

  /// Why the suite is skipped, or null when the stack answers.
  static String? skipReason() {
    final env = tryLoad();
    if (env == null) {
      return 'Local stack not started (missing $path). '
          'Run tool/local_stack/start.sh first.';
    }
    if (!env.mailDir.existsSync()) {
      return 'Local stack has no mail catcher (${env.mailDir.path}). '
          'Restart it with tool/local_stack/start.sh.';
    }
    return null;
  }
}

final _rand = Random.secure();

/// Unique per run, so reruns never collide with earlier users.
final runId =
    '${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}'
    '${_rand.nextInt(1 << 20).toRadixString(36)}';
var _seq = 0;
String uniqueEmail(String label) {
  final ascii = label.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), 'x');
  return 'e2e_${runId}_${ascii}_${_seq++}@atcha.test';
}

String uuid() {
  final b = List<int>.generate(16, (_) => _rand.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
      '${h.substring(16, 20)}-${h.substring(20)}';
}

/// The newest 6-digit code the mail catcher holds for [email], read from
/// `tool/.stack/mail/*.json`; null when none arrived yet.
String? latestMailCode(StackEnv env, String email, {int after = 0}) {
  final files =
      env.mailDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => b.path.compareTo(a.path));
  for (final f in files) {
    final m = (jsonDecode(f.readAsStringSync()) as Map).cast<String, Object?>();
    if ((m['id']! as int) <= after) continue;
    final to = (m['to']! as List).cast<String>();
    if (to.contains(email.toLowerCase()) && m['code'] != null) {
      return m['code']! as String;
    }
  }
  return null;
}

/// Every message the catcher holds for [email].
List<Map<String, Object?>> mailFor(StackEnv env, String email) => [
  for (final f in env.mailDir.listSync().whereType<File>())
    if (f.path.endsWith('.json'))
      (jsonDecode(f.readAsStringSync()) as Map).cast<String, Object?>(),
].where((m) => (m['to']! as List).contains(email.toLowerCase())).toList();

/// An HTTP client the test can unplug. Requests always run in the root
/// zone, so the socket timers of `dart:io` never land in the widget test's
/// fake clock. While [online] is false, requests are sent to a closed port
/// on localhost: the app sees a genuine connection-refused error, exactly
/// what a dead network produces.
class SwitchableNetwork extends http.BaseClient {
  SwitchableNetwork() : _inner = IOClient(HttpClient());

  final http.Client _inner;
  bool online = true;

  /// Requests that reached the dead port while offline.
  int refused = 0;

  /// Every request path sent while online (`/rest/v1/rpc/submit_answer`).
  final sent = <String>[];

  /// Start (`>`) and end (`<`) of every online request, in order.
  final log = <String>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    if (online) {
      final path = request.url.path;
      sent.add(path);
      log.add('> $path');
      return _inRootZone(() async {
        final response = await _inner.send(request);
        log.add('< $path ${response.statusCode}');
        return response;
      });
    }
    refused++;
    final dead = request.url.replace(host: '127.0.0.1', port: 9);
    final copy = http.Request(request.method, dead)
      ..headers.addAll(request.headers)
      ..followRedirects = request.followRedirects;
    if (request is http.Request) copy.bodyBytes = request.bodyBytes;
    return _inRootZone(() => _inner.send(copy));
  }

  /// Runs [send] in the root zone and hands the outcome back through a
  /// completer owned by the caller's zone. Returning the root-zone future
  /// directly would not work for failures: Dart never lets an error cross
  /// into another error zone, so a refused connection would surface as an
  /// uncaught error instead of reaching the app's `catch`.
  Future<T> _inRootZone<T>(Future<T> Function() send) {
    final result = Completer<T>();
    Zone.root.run(
      () => send().then(result.complete, onError: result.completeError),
    );
    return result.future;
  }

  @override
  void close() => _inner.close();
}

/// PKCE verifier storage for the app's client (the app keeps it in secure
/// storage; tests keep it in memory).
class MemoryAsyncStorage extends GotrueAsyncStorage {
  final _items = <String, String>{};

  @override
  Future<String?> getItem({required String key}) async => _items[key];

  @override
  Future<void> removeItem({required String key}) async => _items.remove(key);

  @override
  Future<void> setItem({required String key, required String value}) async =>
      _items[key] = value;
}

/// The client the app under test talks through: PKCE like the shipped app,
/// a switchable network, no background refresh timer (the test drives
/// refreshes explicitly so nothing ticks in the fake clock).
SupabaseClient appClient(StackEnv env, SwitchableNetwork network) =>
    SupabaseClient(
      env.url,
      env.anonKey,
      httpClient: network,
      authOptions: AuthClientOptions(
        autoRefreshToken: false,
        pkceAsyncStorage: MemoryAsyncStorage(),
      ),
    );

/// A second person, driven through the API (no UI), as the partner.
class Partner {
  Partner._(this.client, this.id, this.email, this.name);

  final SupabaseClient client;
  final String id;
  final String email;
  final String name;

  /// Signs up with a password (the local stack autoconfirms) and finishes
  /// onboarding, so this person is ready to accept an invite.
  static Future<Partner> create(
    StackEnv env,
    String name, {
    bool onboard = true,
  }) async {
    final client = SupabaseClient(
      env.url,
      env.anonKey,
      httpClient: SwitchableNetwork(),
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
    );
    final email = uniqueEmail(name);
    final res = await client.auth.signUp(
      email: email,
      password: 'Pw-$runId-x9!',
    );
    final user = res.user;
    if (res.session == null || user == null) {
      throw StateError('signUp returned no session for $email');
    }
    final partner = Partner._(client, user.id, email, name);
    if (onboard) {
      await client.rpc<Object?>(
        'complete_onboarding',
        params: {
          'p_display_name': name,
          'p_relationship_start': null,
          'p_long_distance': false,
          'p_timezone': 'Europe/Istanbul',
        },
      );
    }
    return partner;
  }

  Future<Object?> rpc(String fn, [Map<String, Object?>? params]) =>
      client.rpc<Object?>(fn, params: params);

  Future<Map<String, Object?>> today() async =>
      ((await rpc('get_today', {'p_timezone': 'Europe/Istanbul'}))! as Map)
          .cast<String, Object?>();

  Future<Map<String, Object?>> acceptInvite(String code) async =>
      (((await rpc('accept_invite', {'p_code': code}))! as List).first as Map)
          .cast<String, Object?>();

  Future<String> createInvite() async =>
      (((await rpc('create_invite'))! as List).first as Map)['code']! as String;

  Future<void> answerText(String itemId, String text) => rpc('submit_answer', {
    'p_item': itemId,
    'p_value': {'text': text},
    'p_prediction': null,
    'p_client_id': uuid(),
  });

  /// Answers [item] (a `get_today` item) with something valid for its
  /// format; text questions get [text].
  Future<void> answer(Map<String, Object?> item, String text) {
    final format = item['format'];
    final Map<String, Object?> value = switch (format) {
      'text' => {'text': text},
      'choice' ||
      'binary' => {'choice': ((item['options']! as List).first as Map)['id']},
      'scale' => {'scale': 4},
      'who' => {'who': 'me'},
      _ => throw StateError('unknown format $format'),
    };
    return rpc('submit_answer', {
      'p_item': item['id'],
      'p_value': value,
      'p_prediction': null,
      'p_client_id': uuid(),
    });
  }

  /// Rows on `answers` this person's JWT can read for [itemId] (RLS).
  Future<List<Map<String, Object?>>> visibleAnswers(String itemId) async => [
    for (final r
        in await client
            .from('answers')
            .select('item_id, user_id, value')
            .eq('item_id', itemId))
      r.cast<String, Object?>(),
  ];

  Future<List<Map<String, Object?>>> visibleReactions(String itemId) async => [
    for (final r
        in await client
            .from('reactions')
            .select('item_id, user_id, kind, note')
            .eq('item_id', itemId))
      r.cast<String, Object?>(),
  ];

  Future<void> dispose() => client.dispose();
}

/// Service-role access for assertions about rows no client may see
/// (exact row counts for idempotency). Bypasses RLS; never used to drive
/// the app.
class Admin {
  Admin(StackEnv env)
    : client = SupabaseClient(
        env.url,
        env.serviceKey,
        httpClient: SwitchableNetwork(),
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );

  final SupabaseClient client;

  Future<List<Map<String, Object?>>> answers({
    required String itemId,
    String? userId,
  }) async {
    var query = client
        .from('answers')
        .select('item_id, user_id, value, client_id')
        .eq('item_id', itemId);
    if (userId != null) query = query.eq('user_id', userId);
    return [for (final r in await query) r.cast<String, Object?>()];
  }

  Future<String?> userIdFor(String email) async {
    final users = await client.auth.admin.listUsers(perPage: 1000);
    for (final u in users) {
      if (u.email == email.toLowerCase()) return u.id;
    }
    return null;
  }

  Future<void> dispose() => client.dispose();
}
