// Bugün fits one screen: on a standard and a small phone, at default text
// size, the whole day's card (its journey foot included) sits above the tab
// bar's raised tab with air to spare, without scrolling; on a standard phone
// the full day's last line ("Yarın …") too.
import 'dart:io';

import 'package:atcha/design/design.dart';
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:atcha/features/today/presentation/widgets/today_head.dart';
import 'package:atcha/features/today/presentation/widgets/today_hero.dart'
    show topicSticker;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/cast_faces.dart';
import '../../helpers/pump.dart';
import 'today_days.dart';
import 'today_frame.dart';

/// The chosen tab's paper rises this far above the shelf.
const _tabRise = 12.0;

/// The least air between the card and the raised tab.
const _air = 12.0;

void main() {
  for (final device in [AtchaDevice.standard, AtchaDevice.small]) {
    for (final name in [
      'today_day_fresh',
      'today_day_waiting',
      'today_day_warm',
      'today_day_done',
      'today_s0_solo',
    ]) {
      testWidgets('${device.name}: $name shows its whole card above the bar', (
        tester,
      ) async {
        final env = todayDays[name]!();
        await env.init();
        await pumpScreen(
          tester,
          env.scope(const TabFrame(child: TodayScreen()), more: castFaces()),
          device: device,
        );
        await tester.pump(const Duration(seconds: 1));
        final card = find.byKey(
          ValueKey(
            name == 'today_s0_solo' ? 'today-focus-question' : 'today-flow',
          ),
        );
        final bottom = tester.getRect(card).bottom;
        final bar = tester.getRect(find.byKey(const ValueKey('nav-shelf'))).top;
        expect(bottom, lessThanOrEqualTo(bar - _tabRise - _air), reason: name);
        if (name == 'today_day_done' && device == AtchaDevice.standard) {
          final end = find.byKey(const ValueKey('today-tomorrow'));
          expect(end, findsOneWidget);
          expect(
            tester.getRect(end).bottom,
            lessThanOrEqualTo(bar - _tabRise - _air),
          );
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  // Every topic's line under the greeting stays on one line on the small
  // phone at default text size (the lines live in the migration).
  testWidgets('every topic line fits one line on a small phone', (
    tester,
  ) async {
    final sql = File('supabase/migrations/20261208000100_v140_pack_lines.sql')
        .readAsStringSync();
    final lines = [
      for (final m in RegExp(r"\('([a-z_]+)', '([^']+)'\)").allMatches(sql))
        (m.group(1)!, m.group(2)!),
    ];
    expect(lines, hasLength(30));
    for (final (id, line) in lines) {
      final (object, hue) = topicSticker(id);
      await pumpScreen(
        tester,
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.gutter),
            child: TodayHead(
              headline: 'Günaydın, <i>Selman</i>',
              sub: TodayTopicLine(
                line: line,
                object: object,
                hue: hue,
                semanticLabel: line,
              ),
            ),
          ),
        ),
        device: AtchaDevice.small,
        pumpFor: Duration.zero,
      );
      // One line of AtType.small is 20 pt high.
      expect(
        tester.getSize(find.text(line)).height,
        lessThan(30),
        reason: '$id: $line',
      );
    }
  });
}
