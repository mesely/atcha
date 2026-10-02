// Phase 4, Biz against the real backend (Postgres + PostgREST + the real
// Storage API): a memory with a photo carrying GPS metadata, created in the
// UI, stored without it, readable by the partner and nobody else; edited,
// deleted; important dates shared by the couple only.
@Tags(['e2e'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:atcha/features/memories/data/photo_picker.dart';
import 'package:atcha/features/memories/data/photo_processor.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/driver.dart';
import 'support/flows.dart';
import 'support/phase4.dart';
import 'support/stack.dart';

final _skip =
    StackEnv.skipReason() ??
    (File(Platform.environment['ATCHA_STACK_ENV'] ?? StackEnv.path)
                .existsSync() &&
            !File(Platform.environment['ATCHA_STACK_ENV'] ?? StackEnv.path)
                .readAsLinesSync()
                .contains('STORAGE_MODE=api')
        ? 'Storage API not running (STORAGE_MODE=stub)'
        : null);

void main() {
  testWidgets('a memory with a photo: created in the UI, stored without its '
      'location metadata, shared with the partner only, edited and deleted', (
    tester,
  ) async {
    final d = Driver(tester, StackEnv.tryLoad()!);
    await d.boot();
    final admin = Admin(d.env);
    Partner? b;
    Partner? outsider;
    try {
      await signUpAndOnboardApi(d, 'Mert');
      b = await linkPartnerApi(d, 'Lale');
      await d.launch(
        extra: [
          photoPickerProvider.overrideWithValue(
            E2ePhotoPicker([jpegWithLocation()]),
          ),
          photoProcessorProvider.overrideWithValue(
            const StripOnlyPhotoProcessor(),
          ),
        ],
      );
      await landOnToday(d);

      await d.tapText('Biz');
      await d.untilLocation('/us');
      await d.tapLabel('Anı ekle');
      await d.untilText('Yeni anı');
      await d.type('Moda sahilinde gün batımı');
      await d.tapText('Buluşma');
      await d.tapLabel('Fotoğraf ekle');
      await d.untilText('1/10');
      await d.screenshot('p4_mem_01_editor');
      await d.tapText('Kaydet');
      await d.untilLocation('/us');
      await d.untilText('Moda sahilinde gün batımı');
      await d.screenshot('p4_mem_02_timeline');

      // Server: one memory, one photo under <couple>/<memory>/.
      final memory = await d.api(
        () => admin.client
            .from('memories')
            .select(
              'id, couple_id, title, category, memory_media(storage_path)',
            )
            .eq('title', 'Moda sahilinde gün batımı')
            .eq('created_by', d.client.auth.currentUser!.id)
            .single(),
      );
      expect(memory['category'], 'date');
      final media = (memory['memory_media']! as List).single as Map;
      final path = media['storage_path']! as String;
      expect(path, startsWith('${memory['couple_id']}/${memory['id']}/'));

      // The stored object carries no location or device metadata.
      final stored = await d.api(
        () => admin.client.storage.from('couple-media').download(path),
      );
      final text = latin1.decode(stored);
      expect(text, isNot(contains('GPS')));
      expect(text, isNot(contains('Exif')));
      expect(text, isNot(contains('Pixel 9')));
      expect(text, isNot(contains('Moda sahili')), reason: 'JPEG comment gone');

      // The partner reads the memory and the photo; another couple can't.
      expect(
        await d.api(() => b!.client.from('memories').select('id')),
        hasLength(1),
      );
      final partnerCopy = await d.api(
        () => b!.client.storage.from('couple-media').download(path),
      );
      expect(partnerCopy, stored);
      outsider = await d.api(() => Partner.create(d.env, 'Selin'));
      await d.api(() => outsider!.today());
      expect(
        await d.api(() => outsider!.client.from('memories').select('id')),
        isEmpty,
      );
      final outsiderRead = await d.api(() async {
        try {
          await outsider!.client.storage.from('couple-media').download(path);
          return 'downloaded';
        } on Object {
          return 'refused';
        }
      });
      expect(outsiderRead, 'refused');

      // Detail → edit → the new title.
      await d.tapText('Moda sahilinde gün batımı');
      await d.until(
        () => d.location()?.startsWith('/memories/') ?? false,
        reason: 'memory detail',
      );
      await d.untilText('Sen ekledin');
      await d.screenshot('p4_mem_03_detail');
      await d.tapLabel('Düzenle');
      await d.untilText('Anıyı düzenle');
      await d.type('Moda sahilinde ilk gün batımımız');
      await d.tapText('Kaydet');
      // The new title is in the editor's field too: wait for the editor to
      // close, then for the detail page to show it.
      await d.until(
        () => !d.showsText('Anıyı düzenle'),
        reason: 'editor closed after saving',
      );
      await d.untilText('Moda sahilinde ilk gün batımımız');

      // Delete asks first; the photo file is queued for the janitor.
      await d.tapLabel('Sil');
      await d.untilText('Bu anı silinsin mi?');
      await d.tapText('Anıyı sil');
      await d.untilLocation('/us');
      await d.untilServer(
        () async =>
            (await admin.client
                    .from('memories')
                    .select('id')
                    .eq('id', memory['id']! as String))
                .isEmpty,
        reason: 'memory deleted',
      );
      final queued = await d.api(
        () => admin.client
            .from('media_deletion_queue')
            .select('storage_path')
            .eq('storage_path', path),
      );
      expect(queued, hasLength(1));
      d.expectCleanFrame();
    } finally {
      await d.dispose();
      await disposeClient(tester, admin.client);
      if (b != null) await disposeClient(tester, b.client);
      if (outsider != null) await disposeClient(tester, outsider.client);
    }
  }, skip: _skip != null);

  testWidgets('important dates: added in the UI, seen by the partner, '
      'invisible to another couple', (tester) async {
    final d = Driver(tester, StackEnv.tryLoad()!);
    await d.boot();
    Partner? b;
    Partner? outsider;
    try {
      await signUpAndOnboardApi(d, 'Arda');
      b = await linkPartnerApi(d, 'Nil');
      await d.launch();
      await landOnToday(d);
      await d.tapText('Biz');
      await d.untilLocation('/us');
      await d.tapText('Önemli günler');
      await d.untilText('Gün ekle');
      await d.tapText('Gün ekle');
      await d.untilText('Yeni gün');
      await d.type('Nil doğum günü');
      await d.tapText('Doğum günü');
      await d.screenshot('p4_dates_00_sheet');
      await d.tapText('Kaydet');
      // The typed title is in the sheet's field too: wait for the sheet to
      // close and the day to reach the server.
      await d.until(() => !d.showsText('Yeni gün'), reason: 'sheet closed');
      await d.untilServer(
        () async =>
            (await b!.client.from('important_dates').select()).isNotEmpty,
        reason: 'the date reached the server',
      );
      await d.untilText('Nil doğum günü');
      await d.screenshot('p4_dates_01_list');

      final rows = await d.api(
        () =>
            b!.client.from('important_dates').select('title, kind, recurring'),
      );
      expect(rows, [
        {'title': 'Nil doğum günü', 'kind': 'birthday', 'recurring': true},
      ]);
      outsider = await d.api(() => Partner.create(d.env, 'Ozan'));
      await d.api(() => outsider!.today());
      expect(
        await d.api(() => outsider!.client.from('important_dates').select()),
        isEmpty,
      );
      d.expectCleanFrame();
    } finally {
      await d.dispose();
      if (b != null) await disposeClient(tester, b.client);
      if (outsider != null) await disposeClient(tester, outsider.client);
    }
  }, skip: _skip != null);
}
