import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:atcha/core/analytics/analytics.dart';
import 'package:atcha/core/offline/connectivity.dart';
import 'package:atcha/core/offline/outbox.dart';
import 'package:atcha/core/offline/outbox_provider.dart';
import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/core/supabase/supabase_providers.dart';
import 'package:atcha/core/time/clock.dart';
import 'package:atcha/features/auth/data/auth_repository.dart';
import 'package:atcha/features/couple/data/couple_repository.dart';
import 'package:atcha/features/couple/data/invite_sharer.dart';
import 'package:atcha/features/custom_question/data/custom_question_repository.dart';
import 'package:atcha/features/dates/data/date_ideas_repository.dart';
import 'package:atcha/features/dates/data/important_dates_repository.dart';
import 'package:atcha/features/discuss/data/discussion_repository.dart';
import 'package:atcha/features/guides/data/guides_repository.dart';
import 'package:atcha/features/home_widget/widget_sync.dart';
import 'package:atcha/features/inbox/data/inbox_repository.dart';
import 'package:atcha/features/insights/data/insights_repository.dart';
import 'package:atcha/features/memories/data/memory_repository.dart';
import 'package:atcha/features/memories/data/photo_picker.dart';
import 'package:atcha/features/memories/data/photo_processor.dart';
import 'package:atcha/features/memories/domain/memory.dart';
import 'package:atcha/features/notifications/data/push_service.dart';
import 'package:atcha/features/notifications/presentation/push_prompt.dart';
import 'package:atcha/features/onboarding/data/onboarding_repository.dart';
import 'package:atcha/features/play/data/pack_catalog_repository.dart';
import 'package:atcha/features/play/data/play_repository.dart';
import 'package:atcha/features/premium/data/entitlement_repository.dart';
import 'package:atcha/features/premium/data/purchase_verifier.dart';
import 'package:atcha/features/premium/data/store_gateway.dart';
import 'package:atcha/features/premium/domain/entitlement.dart';
import 'package:atcha/features/question/data/answer_draft_store.dart';
import 'package:atcha/features/question/data/answer_repository.dart';
import 'package:atcha/features/question/data/set_evidence_repository.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/saved/data/saved_items_repository.dart';
import 'package:atcha/features/session/data/session_repository.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:atcha/features/settings/data/avatar_repository.dart';
import 'package:atcha/features/settings/data/export_sharer.dart';
import 'package:atcha/features/settings/data/settings_repository.dart';
import 'package:atcha/features/today/data/today_repository.dart';
import 'package:atcha/features/us/data/us_repository.dart';
import 'package:atcha/features/us/domain/us_catalog.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/fakes/fake_account.dart';
import '../../test/fakes/fake_answer_repository.dart';
import '../../test/fakes/fake_discussion_repository.dart';
import '../../test/fakes/fake_entitlement_repository.dart';
import '../../test/fakes/fake_flow_repositories.dart';
import '../../test/fakes/fake_guides_repository.dart';
import '../../test/fakes/fake_outbox.dart';
import '../../test/fakes/fake_play_repository.dart';
import '../../test/fakes/fake_round4_repositories.dart';
import '../../test/fakes/fake_session_repository.dart';
import '../../test/fakes/fake_space_repositories.dart';
import '../../test/fakes/fake_today_repository.dart';
import '../../test/fakes/fake_us_repository.dart';
import '../../test/fakes/fake_v103_repositories.dart';
import '../../test/fakes/mock_preferences.dart';
import '../../test/fakes/recording_analytics.dart';
import '../../test/fakes/seed_content.dart';
import '../../test/fakes/showcase_fixtures.dart';
import 'fixture_http.dart';
import 'output.dart';

/// Everything the real app talks to, faked in memory, pre-filled with the
/// Selin & Emre story ([Showcase]). A shot builds one, adjusts what its
/// state needs (fields are public and mutable), and the harness runs the
/// real `AtchaApp` against it.
///
/// When a feature adds a repository or a platform seam, add its fake here
/// and to [overrides]; Supabase itself is overridden to fail loudly, so a
/// missing fake shows up as an error state in the shot and an exception in
/// the test, never as a silent network call.
class ScreenWorld {
  ScreenWorld({SessionSnapshot? session, this.signedOut = false})
    : sessions = FakeSessionRepository(
        signedOut ? null : (session ?? Showcase.connected()),
      ) {
    final s = sessions.snapshot;
    final solo = s != null && !s.isConnected;
    today = FakeTodayRepository(
      payload: Showcase.todayPayload(solo: solo, openCount: solo ? 0 : 2),
    );
    play.summaries = solo ? [] : Showcase.summaries();
  }

  /// The couple, connected for 18 months, everything in place.
  factory ScreenWorld.couple() => ScreenWorld();

  /// Selin alone, invite pending.
  factory ScreenWorld.solo({bool invite = true}) =>
      ScreenWorld(session: Showcase.solo(invite: invite))
        ..us.rows.clear()
        ..us.insights = null;

  /// Nobody signed in: the welcome and sign-in flow.
  factory ScreenWorld.signedOut() => ScreenWorld(signedOut: true);

  /// Signed in, onboarding not finished.
  factory ScreenWorld.fresh() => ScreenWorld(session: Showcase.fresh());

  final inbox = FakeInboxRepository();
  final evidence = FakeSetEvidenceRepository();
  final bool signedOut;
  DateTime now = Showcase.now;
  bool online = true;

  /// Initial SharedPreferences. The one-time prompts are marked as seen so
  /// they never cover a state by accident; a shot clears them to show one.
  final Map<String, Object> prefs = {
    pushPromptShownKey: true,
    'couple.connected_seen.${Showcase.coupleId}': true,
  };

  final FakeSessionRepository sessions;
  final auth = FakeAuthRepository();
  late final couple = FakeCoupleRepository(now: now)
    ..invites['E7MRE4QX'] = Showcase.partnerName;
  final onboarding = FakeOnboardingRepository();
  final inviteSharer = FakeInviteSharer();

  late FakeTodayRepository today;
  final answers = FakeAnswerRepository(
    items: {
      Showcase.dailyItemId: Showcase.dailyItem(),
      for (final i in Showcase.openItems()) i.id: i,
    },
    open: Showcase.openItems(),
  );

  final play = FakePlayRepository(catalog: Showcase.catalog());
  final ideas = FakeDateIdeasRepository(
    ideas: Showcase.dateIdeas(),
    saved: {...Showcase.savedIdeas},
  );

  final us = FakeUsRepository(
    rows: Showcase.richHistory(),
    insights: Showcase.insights(),
    catalog: seedUsCatalog(),
  );
  final discussion = FakeDiscussionRepository();
  final memories = FixturePhotoMemoryRepository(Showcase.memories());
  final picker = FakePhotoPicker();
  final processor = FakePhotoProcessor();
  final dates = FakeImportantDatesRepository(Showcase.importantDates());

  // Round 4 surfaces (guides, saved reveals, insights, themes, asking,
  // avatars), pre-filled with the RPC-shaped fixtures.
  final guides = FakeGuidesRepository();
  final saved = FakeSavedItemsRepository(items: [Round4Fixtures.savedItem()]);
  final insights = FakeInsightsRepository(overview: Round4Fixtures.insights());
  final packs = FakePackCatalogRepository(
    catalog: Round4Fixtures.packCatalog(),
  );
  final asks = FakeCustomQuestionRepository();
  final avatars = FakeAvatarRepository(userId: Showcase.me);

  final entitlement = FakeEntitlementRepository();
  final store = FakeStoreGateway();
  final verifier = FakePurchaseVerifier();
  final settings = FakeSettingsRepository();
  final exportSharer = FakeExportSharer();
  final push = FakePushService();
  final analytics = RecordingAnalytics();

  final rpc = FakeRpcServer();
  final outboxStore = MemoryOutboxStore();
  final rpcCalls = <(String, Map<String, Object?>)>[];

  SessionSnapshot? get session => sessions.snapshot;

  /// Resumes onboarding at [step] (0 name, 1 relationship, 2 connect), the
  /// way a restarted app restores its draft.
  void onboardingAt(
    int step, {
    String name = Showcase.myName,
    DateTime? start,
    bool longDistance = false,
  }) {
    prefs['onboarding.draft.v1'] = jsonEncode({
      'user': Showcase.me,
      'draft': {
        'step': step,
        'name': name,
        'name_saved': name.isNotEmpty,
        'start': start?.toIso8601String(),
        'long_distance': longDistance,
      },
    });
  }

  /// An invite code that arrived by link before the user could act on it.
  void pendingInviteCode(String code) => prefs['invite.pending_code'] = code;

  /// A half-written answer the composer restores ([value] / [prediction]
  /// as `submit_answer` JSON, e.g. `{'text': '…'}`).
  void draft(
    String itemId,
    Map<String, Object?> value, {
    Map<String, Object?>? prediction,
  }) {
    prefs[AnswerDraftStore.key(Showcase.me, itemId)] = jsonEncode({
      'value': value,
      'prediction': prediction,
    });
  }

  /// An answer waiting in the outbox (sent from this device, not yet
  /// confirmed). [hold] keeps it "sending"; [failure] (a backend code)
  /// marks it refused.
  void queueAnswer(
    String itemId,
    Map<String, Object?> value, {
    Map<String, Object?>? prediction,
    bool hold = false,
    String? failure,
  }) {
    final id = 'ob-$itemId';
    outboxStore.saved.add(
      OutboxItem.fromJson({
        'id': id,
        'rpc': 'submit_answer',
        'params': {
          'p_item': itemId,
          'p_value': value,
          'p_prediction': prediction,
          'p_client_id': id,
        },
        'createdAt': now.toIso8601String(),
        'status': failure == null ? 'queued' : 'failed',
        'attempts': failure == null ? 0 : 1,
        'failure': failure,
      }),
    );
    if (hold) rpc.gate ??= Completer<void>();
  }

  /// The next photo pick returns these fixture photos; once uploaded they
  /// keep showing the same images.
  void pickPhotos(List<String> fileNames) {
    picker.next = [for (final f in fileNames) fixturePhotoBytes(f)];
    memories.uploadFiles = [...fileNames];
  }

  /// Runs against the app's SharedPreferences before launch (e.g. to seed
  /// a cache the way a previous session left it).
  final List<Future<void> Function(SharedPreferences prefs)> beforeLaunch = [];

  /// Makes the couple premium (bought by you).
  void premium({bool byPartner = false}) {
    entitlement.entitlement = Entitlement(
      isPremium: true,
      purchasedByMe: !byPartner,
      purchasedByPartner: byPartner,
      status: 'active',
      willRenew: true,
      expiresAt: DateTime(2027, 10, 24),
    );
    play.catalog = Showcase.catalog(premium: true);
    packs.catalog = Round4Fixtures.packCatalog(premium: true);
    guides.catalog = GuideFixtures.catalog(premium: true);
    ideas.ideas = Showcase.dateIdeas(premium: true);
  }

  /// Profile photos from `screens_test/fixtures/photos`: yours ([mine])
  /// and/or Emre's ([partner]). Also makes uploads and removals in a shot
  /// reach the session, the way `get_session_state` would report them; a
  /// photo uploaded in the shot shows as [uploadAs].
  void avatarPhotos({
    String? mine,
    String? partner,
    String uploadAs = 'cat.jpg',
  }) {
    const myPath = '${Showcase.me}/fixture0001.jpg';
    const partnerPath = '${Showcase.partnerId}/fixture0002.jpg';
    final json = sessions.snapshot!.toJson();
    if (mine != null) {
      json['avatar_path'] = myPath;
      avatars.path = myPath;
    }
    final partnerJson = json['partner'];
    if (partner != null && partnerJson is Map<String, Object?>) {
      partnerJson['avatar_path'] = partnerPath;
    }
    sessions.snapshot = SessionSnapshot.fromJson(json);
    final files = {myPath: ?mine, partnerPath: ?partner};
    avatars
      ..urlFor = ((path) => fixturePhotoUrl(files[path] ?? uploadAs))
      ..onChanged = (path) => sessions.snapshot = SessionSnapshot.fromJson({
        ...sessions.snapshot!.toJson(),
        'avatar_path': path,
      });
  }

  Future<List<Override>> overrides() async {
    final preferences = await mockPreferences(prefs);
    for (final seed in beforeLaunch) {
      await seed(preferences);
    }
    final outbox = testOutbox(
      server: rpc,
      store: outboxStore,
      isOnline: () => online,
      clock: () => now,
    );
    // The app's outbox flushes on creation; restored entries reach their
    // real status (sending, waiting for the network, refused).
    unawaited(outbox.flush());
    return [
      supabaseClientProvider.overrideWith(
        (ref) => throw StateError(
          'A provider reached Supabase in a screen render. Add a fake for '
          'it to ScreenWorld (screens_test/support/world.dart).',
        ),
      ),
      sharedPreferencesProvider.overrideWithValue(preferences),
      clockProvider.overrideWithValue(() => now),
      analyticsProvider.overrideWithValue(analytics),
      rpcInvokerProvider.overrideWithValue(
        (fn, params) async => rpcCalls.add((fn, params)),
      ),
      connectivityProvider.overrideWith((ref) => Stream.value(online)),
      isOnlineProvider.overrideWithValue(online),
      outboxProvider.overrideWithValue(outbox),
      sessionRepositoryProvider.overrideWithValue(sessions),
      authRepositoryProvider.overrideWithValue(auth),
      coupleRepositoryProvider.overrideWithValue(couple),
      onboardingRepositoryProvider.overrideWithValue(onboarding),
      inviteSharerProvider.overrideWithValue(inviteSharer),
      todayRepositoryProvider.overrideWithValue(today),
      deviceTimezoneProvider.overrideWith((ref) async => 'Europe/Istanbul'),
      answerRepositoryProvider.overrideWithValue(answers),
      discussionRepositoryProvider.overrideWithValue(discussion),
      playRepositoryProvider.overrideWithValue(play),
      dateIdeasRepositoryProvider.overrideWithValue(ideas),
      usRepositoryProvider.overrideWithValue(us),
      memoryRepositoryProvider.overrideWithValue(memories),
      photoPickerProvider.overrideWithValue(picker),
      photoProcessorProvider.overrideWithValue(processor),
      importantDatesRepositoryProvider.overrideWithValue(dates),
      guidesRepositoryProvider.overrideWithValue(guides),
      savedItemsRepositoryProvider.overrideWithValue(saved),
      insightsRepositoryProvider.overrideWithValue(insights),
      packCatalogRepositoryProvider.overrideWithValue(packs),
      customQuestionRepositoryProvider.overrideWithValue(asks),
      avatarRepositoryProvider.overrideWithValue(avatars),
      entitlementRepositoryProvider.overrideWithValue(entitlement),
      storeGatewayProvider.overrideWithValue(store),
      purchaseVerifierProvider.overrideWithValue(verifier),
      settingsRepositoryProvider.overrideWithValue(settings),
      inboxRepositoryProvider.overrideWithValue(inbox),
      widgetSyncProvider.overrideWith((ref) {}),
      setEvidenceRepositoryProvider.overrideWithValue(evidence),
      exportSharerProvider.overrideWithValue(exportSharer),
      pushServiceProvider.overrideWithValue(push),
    ];
  }
}

/// The bytes of a fixture photo (`screens_test/fixtures/photos/<name>`),
/// e.g. for the photo picker.
Uint8List fixturePhotoBytes(String name) =>
    File('${packageRoot().path}/screens_test/fixtures/photos/$name')
        .readAsBytesSync();

/// Pack and game titles for Biz, from the seed.
UsCatalog seedUsCatalog() => UsCatalog(
  packs: {
    for (final e in SeedContent.packTitles.entries)
      e.key: LocalizedText.fromJson(e.value),
  },
  gameTypes: {
    for (final e in SeedContent.gameTitles.entries)
      e.key: LocalizedText.fromJson(e.value),
  },
);

/// [FakeMemoryRepository] whose signed URLs resolve to the fixture photos
/// (served by [FixtureHttpOverrides]), so photo tiles show real images.
class FixturePhotoMemoryRepository extends FakeMemoryRepository {
  FixturePhotoMemoryRepository([super.memories]);

  /// Storage path → fixture file; unknown paths get a stable pick.
  final Map<String, String> photoFiles = {...Showcase.photoFiles};

  static const _fallback = [
    'sunset_sea.jpg',
    'beach.jpg',
    'coffee.jpg',
    'city_lights.jpg',
    'mountains.jpg',
    'cat.jpg',
    'stars.jpg',
  ];

  /// When true, signing fails like it does offline (tiles show their
  /// placeholder).
  bool offline = false;

  /// Fixture files of picked photos, by position, so an uploaded photo
  /// shows the image that was picked.
  List<String> uploadFiles = [];

  /// When set, [create] waits for it, like a real network call that spans
  /// frames (the fakes otherwise finish within one microtask burst).
  Completer<void>? createGate;

  @override
  Future<String> create(MemoryDraft draft, {required String coupleId}) async {
    await createGate?.future;
    return super.create(draft, coupleId: coupleId);
  }

  @override
  Future<MemoryPhoto> addPhoto({
    required String coupleId,
    required String memoryId,
    required ProcessedPhoto photo,
    required int position,
  }) async {
    final stored = await super.addPhoto(
      coupleId: coupleId,
      memoryId: memoryId,
      photo: photo,
      position: position,
    );
    if (position < uploadFiles.length) {
      photoFiles[stored.storagePath] = uploadFiles[position];
    }
    return stored;
  }

  @override
  Future<String> signedUrl(String storagePath) async {
    if (offline) return super.signedUrl(storagePath);
    final file =
        photoFiles[storagePath] ??
        _fallback[storagePath.codeUnits.fold(0, (a, b) => a + b) %
            _fallback.length];
    return fixturePhotoUrl(file);
  }

  /// Adds [memory], replacing any with the same id.
  void put(Memory memory) => memories[memory.id] = memory;
}
