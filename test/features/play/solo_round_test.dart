import 'dart:async';

import 'package:atcha/core/supabase/supabase_providers.dart';
import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/play/presentation/solo_round_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import 'play_test_harness.dart';

/// What `solo_round` and `save_solo_session` answer, in memory.
class _FakeBuilder extends Fake implements PostgrestFilterBuilder<Object?> {
  _FakeBuilder(this.value);

  final Object? value;

  @override
  Future<R> then<R>(
    FutureOr<R> Function(Object? value) onValue, {
    Function? onError,
  }) => Future<Object?>.value(value).then(onValue, onError: onError);

  @override
  Future<Object?> timeout(
    Duration timeLimit, {
    FutureOr<Object?> Function()? onTimeout,
  }) => Future<Object?>.value(value);
}

class _FakeClient extends Fake implements SupabaseClient {
  final saved = <Map<String, Object?>>[];

  @override
  PostgrestFilterBuilder<T> rpc<T>(
    String fn, {
    Map<String, dynamic>? params,
    dynamic get = false,
  }) {
    if (fn == 'save_solo_session') {
      saved.add(params!.cast<String, Object?>());
      return _FakeBuilder(null) as PostgrestFilterBuilder<T>;
    }
    return _FakeBuilder({
      'title': {'tr': 'Bu mu, O mu?'},
      'items': [
        for (var i = 0; i < 2; i++)
          {
            'id': 'solo-$i',
            'format': 'binary',
            'mode': 'match',
            'prompt': {'tr': i == 0 ? 'Tatil için' : 'Akşam için'},
            'options': [
              {
                'id': 'a',
                'label': {'tr': i == 0 ? 'Deniz' : 'Film'},
              },
              {
                'id': 'b',
                'label': {'tr': i == 0 ? 'Dağ' : 'Yürüyüş'},
              },
            ],
          },
      ],
    }) as PostgrestFilterBuilder<T>;
  }
}

void main() {
  void t(String name, Future<void> Function(WidgetTester) body) =>
      testWidgets(name, (tester) async {
        try {
          await body(tester);
        } finally {
          debugDisableShadows = true;
        }
      });

  Future<void> open(
    WidgetTester tester,
    _FakeClient client, {
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    double textScale = 1,
    AtchaDevice device = AtchaDevice.standard,
  }) async {
    await tester.pumpWidget(const SizedBox());
    final kit = PlayKit();
    final List<Override> overrides = [
      ...await kit.overrides(),
      supabaseClientProvider.overrideWithValue(client),
    ];
    await pumpScreen(
      tester,
      const SoloRoundScreen(gameTypeId: 'this_or_that'),
      overrides: overrides,
      variant: variant,
      textScale: textScale,
      device: device,
      forGolden: true,
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester tester, String name) async {
    await settleImages(tester, finishArtFade: true);
    expect(tester.takeException(), isNull);
    await boardShot(tester, name);
  }

  t('a round on one phone: names, first, hand over, second, both opened', (
    tester,
  ) async {
    final client = _FakeClient();
    await open(tester, client);
    expect(find.text('Bu mu, O mu?'), findsOneWidget);
    await shot(tester, 'solo_names_red');

    await tester.tap(find.text('Başla'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('SIRA: SEN'), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);
    await tester.tap(find.text('Deniz'));
    await tester.pump(const Duration(milliseconds: 400));
    await shot(tester, 'solo_answer_red');
    await tester.tap(find.text('Sonraki'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Yürüyüş'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Bitir'));
    await tester.pump(const Duration(milliseconds: 600));

    // The phone changes hands: the first player's answers stay closed.
    expect(find.textContaining('Telefonu'), findsOneWidget);
    expect(find.text('Deniz'), findsNothing);
    await shot(tester, 'solo_handoff_red');
    await tester.tap(find.textContaining('hazırım'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('SIRA: PARTNERİN'), findsOneWidget);
    await tester.tap(find.text('Dağ'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Sonraki'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Yürüyüş'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Bitir'));
    await tester.pump(const Duration(milliseconds: 600));

    // Both opened together, and kept for Geçmiş.
    expect(find.text('İKİNİZİN CEVAPLARI'), findsOneWidget);
    expect(find.textContaining('Sen: Deniz'), findsOneWidget);
    expect(find.textContaining('Partnerin: Dağ'), findsOneWidget);
    expect(client.saved, hasLength(1));
    await shot(tester, 'solo_reveal_red');
  });

  t('the one-phone round, the light look', (tester) async {
    final client = _FakeClient();
    await open(tester, client, variant: AtchaThemeVariant.yellow);
    await shot(tester, 'solo_names_yellow');
    await tester.tap(find.text('Başla'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Deniz'));
    await tester.pump(const Duration(milliseconds: 400));
    await shot(tester, 'solo_answer_yellow');
  });

  t('names at 2x text on a small phone do not overflow', (tester) async {
    await open(tester, _FakeClient(), textScale: 2, device: AtchaDevice.small);
    await shot(tester, 'solo_names_2x');
    await tester.tap(find.text('Başla'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
  });
}
