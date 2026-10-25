import 'package:atcha/features/memories/data/stored_photo_image.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:atcha/features/session/presentation/avatar_providers.dart';
import 'package:atcha/features/session/presentation/session_controller.dart';
import 'package:atcha/features/settings/data/avatar_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_round4_repositories.dart';
import '../../fakes/fake_session_repository.dart';

class _Session extends SessionController {
  @override
  Future<SessionSnapshot?> build() async {
    final base = TestSessions.connected().toJson();
    return SessionSnapshot.fromJson({
      ...base,
      'avatar_path': 'actual-me/photo1234.jpg',
      'partner': {
        ...(base['partner']! as Map).cast<String, Object?>(),
        'avatar_path': 'actual-partner/photo5678.jpg',
      },
    });
  }
}

void main() {
  test('database paths resolve separately for authenticated user and partner; missing photo stays null', () async {
    final container = ProviderContainer(
      overrides: [
        sessionProvider.overrideWith(_Session.new),
        avatarRepositoryProvider.overrideWithValue(FakeAvatarRepository()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(sessionProvider.future);
    final mine = container.listen(myAvatarImageProvider, (_, _) {});
    final partner = container.listen(partnerAvatarImageProvider, (_, _) {});
    addTearDown(mine.close);
    addTearDown(partner.close);
    // Found by path (no signed link needed to name the image).
    final own = container.read(myAvatarImageProvider)! as StoredPhotoImage;
    final other =
        container.read(partnerAvatarImageProvider)! as StoredPhotoImage;
    expect(own.path, 'actual-me/photo1234.jpg');
    expect(other.path, 'actual-partner/photo5678.jpg');
    expect(own, isNot(other));
    expect(container.read(avatarImageProvider(null)), isNull);
    expect(container.read(avatarImageProvider('')), isNull);
  });
}
