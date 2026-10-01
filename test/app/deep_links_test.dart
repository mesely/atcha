import 'package:atcha/app/deep_links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('universal link', () {
    expect(
      inviteCodeFromUri(Uri.parse('https://atcha.app/i/K7QM2X')),
      'K7QM2X',
    );
  });

  test('custom scheme', () {
    expect(inviteCodeFromUri(Uri.parse('atcha://i/K7QM2X')), 'K7QM2X');
  });

  test('router location after the platform strips the host', () {
    expect(inviteCodeFromUri(Uri.parse('/i/K7QM2X')), 'K7QM2X');
  });

  test('rejects other hosts, paths and malformed codes', () {
    for (final link in [
      'https://evil.example/i/K7QM2X',
      'https://atcha.app/x/K7QM2X',
      'https://atcha.app/i/',
      'https://atcha.app/i/K7/extra',
      'atcha://join/K7QM2X',
      'atcha://i/<script>',
      '/today',
    ]) {
      expect(inviteCodeFromUri(Uri.parse(link)), isNull, reason: link);
    }
  });
}
