import 'package:atcha/features/question/presentation/widgets/session_faces.dart';
import 'package:atcha/features/session/presentation/avatar_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

/// The fixture couple with the profile pictures they chose: Selman (you)
/// wears Selo, Hilal (your partner) Hilo. Goldens that show faces next to
/// answers use them, as the app does for anyone who set a picture.
List<Override> castFaces() => [
  myAvatarImageProvider.overrideWith(
    (ref) => const AssetImage('assets/atcha/cast/avatar_selo.webp'),
  ),
  partnerAvatarImageProvider.overrideWith(
    (ref) => const AssetImage('assets/atcha/cast/avatar_hilo.webp'),
  ),
];

/// Decodes both faces before a golden: a face drawn as a decoration is not
/// waited for by the image settling, and the first test to show it would
/// capture an empty disc.
Future<void> precacheCastFaces(WidgetTester tester) async {
  final context = tester.element(find.byType(WidgetsApp).first);
  await tester.runAsync(() async {
    for (final face in const [
      AssetImage('assets/atcha/cast/avatar_selo.webp'),
      AssetImage('assets/atcha/cast/avatar_hilo.webp'),
    ]) {
      await precacheImage(face, context);
    }
  });
  await tester.pump();
}

/// The cast asset of the face next to [name]: the nearest row holding that
/// name and a face ([FaceDisc]). Null when the face shows a photo that is
/// not a cast asset, or a letter.
String? faceAssetBeside(WidgetTester tester, String name, {Finder? within}) {
  var text = find.text(name);
  if (within != null) text = find.descendant(of: within, matching: text);
  final row = find.ancestor(of: text, matching: find.byType(Row)).first;
  final disc = tester.widget<FaceDisc>(
    find.descendant(of: row, matching: find.byType(FaceDisc)).first,
  );
  return switch (disc.image) {
    final AssetImage a => a.assetName,
    _ => null,
  };
}
