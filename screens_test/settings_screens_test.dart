import 'package:atcha/features/notifications/data/push_service.dart';
import 'package:atcha/features/settings/domain/notification_prefs.dart';

import 'support/screens.dart';

/// Ayarlar: the page, its sections and every destructive flow.
void main() {
  surface('settings', () {
    shot(
      'main',
      note: 'Settings as opened from the couple mark.',
      world: ScreenWorld.couple,
      at: Routes.settings,
    );

    shot(
      'main_full',
      note: 'Every section on one page.',
      world: ScreenWorld.couple,
      at: Routes.settings,
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'notifications_ask',
      note: 'Notifications section; permission not asked yet.',
      world: ScreenWorld.couple,
      at: Routes.settings,
      act: (s) => s.scrollTo(find.text(s.t.settingsNotifDaily)),
    );

    shot(
      'notifications_granted',
      note: 'Notifications allowed; reminder switched on.',
      world: () => ScreenWorld.couple()
        ..push.state = PushPermission.granted
        ..settings.prefs = NotificationPrefs.fromJson(const {
          'gentle_reminder': true,
          'milestones': false,
        }),
      at: Routes.settings,
      act: (s) => s.scrollTo(find.text(s.t.settingsNotifDaily)),
    );

    shot(
      'notifications_denied',
      note: 'Notifications turned off in the phone settings.',
      world: () => ScreenWorld.couple()..push.state = PushPermission.denied,
      at: Routes.settings,
      act: (s) => s.scrollTo(find.text(s.t.settingsPushDenied)),
    );

    shot(
      'flirty_off',
      note: 'Flirty questions: off.',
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
      note: 'Both opted in: flirty questions can come.',
      world: () => ScreenWorld(
        session: Showcase.connected(allowFlirty: true, flirtyEnabled: true),
      ),
      at: Routes.settings,
      act: (s) => s.scrollTo(find.text(s.t.settingsFlirty)),
    );

    shot(
      'name_sheet',
      note: 'Changing your name.',
      world: ScreenWorld.couple,
      at: Routes.settings,
      act: (s) => s.tapText(s.t.settingsName),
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
      act: (s) => s.tapText(s.t.settingsExport, settle: false),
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
      note: 'Premium couple.',
      world: () => ScreenWorld.couple()..premium(),
      at: Routes.settings,
      act: (s) => s.scrollTo(find.text(s.t.settingsPremium)),
    );

    shot(
      'partner_left',
      note:
          'After the partner unlinked: back to solo (the app has no '
          'dedicated "partner left" message yet).',
      world: () => ScreenWorld.solo(invite: false),
      at: Routes.settings,
    );
  });
}
