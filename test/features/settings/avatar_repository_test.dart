import 'dart:typed_data';

import 'package:atcha/features/memories/data/photo_processor.dart';
import 'package:atcha/features/settings/data/avatar_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../fakes/fake_round4_repositories.dart';

const _uid = '40a21acc-58c7-4e1c-85b0-b1fa553bd70b';

ProcessedPhoto _photo(int bytes) =>
    ProcessedPhoto(bytes: Uint8List(bytes), width: 512, height: 512);

void main() {
  test('isAvatarPath accepts exactly the shape the server accepts', () {
    expect(isAvatarPath('$_uid/0123456789abcdef.jpg', _uid), isTrue);
    expect(isAvatarPath('$_uid/avatar_0001.webp', _uid), isTrue);
    expect(isAvatarPath('$_uid/short.jpg', _uid), isFalse);
    expect(isAvatarPath('$_uid/0123456789abcdef.gif', _uid), isFalse);
    expect(isAvatarPath('$_uid/../other/0123456789abcdef.jpg', _uid), isFalse);
    expect(isAvatarPath('other-user/0123456789abcdef.jpg', _uid), isFalse);
  });

  test('an oversized photo is refused before any request', () async {
    final client = SupabaseClient('http://127.0.0.1:9', 'anon');
    addTearDown(client.dispose);
    await expectLater(
      SupabaseAvatarRepository(client).setAvatar(_photo(maxAvatarBytes + 1)),
      throwsA(
        isA<PhotoProcessingException>().having(
          (e) => e.problem,
          'problem',
          PhotoProblem.tooLarge,
        ),
      ),
    );
  });

  test('FakeAvatarRepository sets, replaces and clears', () async {
    final repo = FakeAvatarRepository(userId: _uid);
    final first = await repo.setAvatar(_photo(10));
    expect(isAvatarPath(first, _uid), isTrue);
    final second = await repo.setAvatar(_photo(10));
    expect(second, isNot(first));
    expect(repo.path, second);
    await repo.clearAvatar();
    expect(repo.path, isNull);
    expect(await repo.signedUrl(second), contains(second));
  });
}
