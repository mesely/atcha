import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The five places of the app, in bottom-bar order.
enum AppTab { today, explore, discuss, timeline, us }

/// The tab the shell shows. Tab roots stay built (their state and data are
/// kept across switches); they listen here to refresh lazily when shown
/// again, instead of refetching on every switch.
final appTabProvider = NotifierProvider<AppTabController, AppTab>(
  AppTabController.new,
);

class AppTabController extends Notifier<AppTab> {
  @override
  AppTab build() => AppTab.today;

  void show(AppTab tab) {
    if (state != tab) state = tab;
  }
}
