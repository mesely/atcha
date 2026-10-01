import 'package:atcha/core/supabase/secure_session_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late _MockSecureStorage secure;

  setUp(() {
    secure = _MockSecureStorage();
    when(
      () => secure.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((_) async {});
    when(() => secure.delete(key: any(named: 'key'))).thenAnswer((_) async {});
  });

  test('session lives only in secure storage', () async {
    when(() => secure.read(key: 'atcha.auth.session'))
        .thenAnswer((_) async => '{"access_token":"t"}');
    when(() => secure.containsKey(key: 'atcha.auth.session'))
        .thenAnswer((_) async => true);
    final storage = SecureSessionStorage(storage: secure);

    await storage.persistSession('{"access_token":"t"}');
    verify(
      () => secure.write(
        key: 'atcha.auth.session',
        value: '{"access_token":"t"}',
      ),
    ).called(1);
    expect(await storage.hasAccessToken(), isTrue);
    expect(await storage.accessToken(), '{"access_token":"t"}');

    await storage.removePersistedSession();
    verify(() => secure.delete(key: 'atcha.auth.session')).called(1);
  });

  test('PKCE verifiers are namespaced', () async {
    when(() => secure.read(key: 'atcha.auth.pkce.v'))
        .thenAnswer((_) async => 'abc');
    final pkce = SecurePkceStorage(storage: secure);
    await pkce.setItem(key: 'v', value: 'abc');
    verify(() => secure.write(key: 'atcha.auth.pkce.v', value: 'abc'))
        .called(1);
    expect(await pkce.getItem(key: 'v'), 'abc');
    await pkce.removeItem(key: 'v');
    verify(() => secure.delete(key: 'atcha.auth.pkce.v')).called(1);
  });
}
