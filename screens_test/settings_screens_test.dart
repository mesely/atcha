import 'package:atcha/features/notifications/data/push_service.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:atcha/features/settings/domain/notification_prefs.dart';

import 'support/screens.dart';

/// Ayarlar: the page, profile, notifications, and every destructive flow.
void main() {
  /// The couple with both photos.
  ScreenWorld withPhotos() =>
      ScreenWorld.couple()
        ..avatarPhotos(mine: 'sunset_sea.jpg', partner: 'cat.jpg');

  surface('settings', () {
    shot(
      'main',
      note: 'Settings as opened from the couple mark: the two of you on paper.',
      world: withPhotos,
      at: Routes.settings,
    );

    shot(
      'main_full',
      note: 'Every section on one page.',
      world: withPhotos,
      at: Routes.settings,
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'main_no_photos',
      note: 'No photos yet: initials.',
      world: ScreenWorld.couple,
      at: Routes.settings,
    );

    shot(
      'appearance',
      note:
          'Görünüm: both themes previewed in their own colors, the '
          'current one checked.',
      world: withPhotos,
      at: Routes.settings,
      act: (s) => s.scrollTo(find.text(s.t.settingsSectionAppearance)),
    );

    shot(
      'appearance_switched',
      note:
          'Tapping the other theme (real control): the whole page turns '
          'to it at once.',
      world: withPhotos,
      at: Routes.settings,
      act: (s) async {
        await s.scrollTo(find.text(s.t.settingsSectionAppearance));
        await s.tapText(s.t.settingsThemeYellow);
        await s.settle();
      },
    );

    shot(
      'notifications_summary',
      note: 'The notifications row and the premium entry.',
      world: withPhotos,
      at: Routes.settings,
      act: (s) => s.scrollTo(find.text(s.t.settingsPremium)),
    );

    shot(
      'notifications_ask',
      note: 'Notifications screen; permission not asked yet.',
      world: ScreenWorld.couple,
      at: Routes.settings,
      act: (s) async {
        await s.scrollTo(find.text(s.t.settingsNotifSummaryAsk));
        await s.tapText(s.t.settingsNotifSummaryAsk);
      },
    );

    shot(
      'notifications_granted',
      note: 'Allowed on this phone; reminder on, special days off.',
      world: () => ScreenWorld.couple()
        ..push.state = PushPermission.granted
        ..settings.prefs = NotificationPrefs.fromJson(const {
          'gentle_reminder': true,
          'milestones': false,
        }),
      at: Routes.notificationSettings,
    );

    shot(
      'notifications_denied',
      note: 'Turned off in the phone settings; choices wait.',
      world: () => ScreenWorld.couple()..push.state = PushPermission.denied,
      at: Routes.notificationSettings,
    );

    shot(
      'notifications_asked_then_granted',
      note: 'Tapped "allow" on the ask card; the phone said yes.',
      world: ScreenWorld.couple,
      at: Routes.notificationSettings,
      act: (s) => s.tapText(s.t.settingsPushAllow, last: true),
    );

    shot(
      'flirty_off',
      note: 'Flirty questions: off. Emre’s side is private.',
      world: ScreenWorld.couple,
      at: Routes.settings,
      act: (s) => s.scrollTo(find.text(s.t.settingsFlirty)),
    );

    shot(
      'flirty_mine_only',
      note: 'You opted in; Emre’s choice stays private.',
      world: () => ScreenWorld(session: Showcase.connected(allowFlirty: true)),
      at: Routes.settings,
      act: (s) => s.scrollTo(find.text(s.t.settingsFlirty)),
    );

    shot(
      'flirty_both',
      note: 'Both opted in: the overlap lights up.',
      world: () => ScreenWorld(
        session: Showcase.connected(allowFlirty: true, flirtyEnabled: true),
      ),
      at: Routes.settings,
      act: (s) => s.scrollTo(find.text(s.t.settingsFlirty)),
    );

    shot(
      'start_date_sheet',
      note: 'Changing the relationship start date.',
      world: ScreenWorld.couple,
      at: Routes.settings,
      act: (s) => s.tapText(s.t.settingsStartDate),
    );

    shot(
      'export_done',
      note: 'Data export shared: confirmation toast.',
      world: ScreenWorld.couple,
      at: Routes.settings,
      act: (s) async {
        await s.tapText(s.t.settingsExport, settle: false);
        await s.pump();
        await s.pump(const Duration(milliseconds: 400));
      },
    );

    shot(
      'unlink_step1',
      note: 'Unlinking, step 1: what happens, export first.',
      world: ScreenWorld.couple,
      at: Routes.settings,
      act: (s) => s.tapText(s.t.settingsUnlink),
    );

    shot(
      'unlink_step2_typed',
      note: 'Unlinking, step 2: the word typed, confirm enabled.',
      world: ScreenWorld.couple,
      at: Routes.settings,
      act: (s) async {
        await s.tapText(s.t.settingsUnlink);
        await s.tapText(s.t.settingsUnlink, last: true);
        await s.type(s.t.settingsUnlinkWord);
      },
    );

    shot(
      'delete_typed',
      note: 'Deleting the account: the word typed.',
      world: ScreenWorld.couple,
      at: Routes.settings,
      act: (s) async {
        await s.tapText(s.t.settingsDeleteAccount);
        await s.type(s.t.settingsDeleteWord);
      },
    );

    shot(
      'sign_out_confirm',
      note: 'Signing out asks first.',
      world: ScreenWorld.couple,
      at: Routes.settings,
      act: (s) => s.tapText(s.t.settingsSignOut),
    );

    shot(
      'premium_on',
      note: 'Premium couple: the champagne entry says so.',
      world: () => ScreenWorld.couple()..premium(),
      at: Routes.settings,
      act: (s) => s.scrollTo(find.text(s.t.settingsPremium)),
    );

    shot(
      'solo',
      note: 'Selin alone, invite pending: the partner’s place waits.',
      world: ScreenWorld.solo,
      at: Routes.settings,
    );

    shot(
      'partner_left',
      note: 'After an unlink: the shared space is closed, the way back.',
      world: () => ScreenWorld(
        session: SessionSnapshot.fromJson(const {
          'user_id': Showcase.me,
          'display_name': Showcase.myName,
          'onboarded': true,
          'allow_flirty': false,
        }),
      ),
      at: Routes.settings,
    );

    shot(
      'licenses',
      note: 'Licenses and credits: fonts, art and packages.',
      world: ScreenWorld.couple,
      at: Routes.settings,
      act: (s) async {
        await s.tapText(s.t.settingsLicenses);
        await s.settle();
      },
    );

    // ── Profile ──

    shot(
      'profile_with_photo',
      note: 'Your profile with a photo; tapped from the header.',
      world: withPhotos,
      at: Routes.settings,
      act: (s) => s.tapText(
        s.t.settingsCoupleNames(Showcase.myName, Showcase.partnerName),
      ),
    );

    shot(
      'profile_without_photo',
      note: 'No photo yet: the initial and "add a photo".',
      world: () => ScreenWorld.couple()..avatarPhotos(),
      at: Routes.profile,
    );

    shot(
      'profile_uploading',
      note: 'A photo picked: shown at once while it uploads.',
      world: () => ScreenWorld.couple()
        ..avatarPhotos()
        ..picker.next = [fixturePhotoBytes('cat.jpg')]
        ..avatars.gate = Completer<void>(),
      at: Routes.profile,
      act: (s) async {
        await s.tapText(s.t.profileAddPhoto, settle: false);
        await s.pump();
        await s.pump(const Duration(milliseconds: 400));
      },
    );

    shot(
      'profile_uploaded',
      note: 'Upload done: the photo stays, a quiet toast.',
      world: () => ScreenWorld.couple()
        ..avatarPhotos()
        ..picker.next = [fixturePhotoBytes('cat.jpg')],
      at: Routes.profile,
      act: (s) async {
        await s.tapText(s.t.profileAddPhoto, settle: false);
        for (var i = 0; i < 6; i++) {
          await s.pump(const Duration(milliseconds: 150));
        }
      },
    );

    shot(
      'profile_error',
      note: 'The upload failed (offline): said plainly, nothing changed.',
      world: () => ScreenWorld.couple()
        ..avatarPhotos(mine: 'sunset_sea.jpg')
        ..picker.next = [fixturePhotoBytes('cat.jpg')]
        ..avatars.failure = const OfflineFailure(),
      at: Routes.profile,
      act: (s) => s.tapText(s.t.profileChangePhoto),
    );

    shot(
      'profile_permission_denied',
      note: 'The library refused access: how to allow it.',
      world: () => ScreenWorld.couple()
        ..avatarPhotos()
        ..picker.denied = true,
      at: Routes.profile,
      act: (s) => s.tapText(s.t.profileAddPhoto),
    );

    shot(
      'profile_remove_confirm',
      note: 'Removing the photo asks first.',
      world: () => ScreenWorld.couple()..avatarPhotos(mine: 'sunset_sea.jpg'),
      at: Routes.profile,
      act: (s) => s.tapText(s.t.profileRemovePhoto),
    );

    shot(
      'profile_name_sheet',
      note: 'Changing your name.',
      world: ScreenWorld.couple,
      at: Routes.profile,
      act: (s) => s.tapText(s.t.settingsName),
    );
  });
}
