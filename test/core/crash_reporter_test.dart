import 'package:atcha/core/crash/crash_reporter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a crash report carries the error type, never its message', () {
    final scrubbed = ScrubbedError.of(
      const FormatException('Hilal: bugün seni çok özledim', 'token=abc'),
    );
    expect(scrubbed.toString(), 'FormatException');
    expect(scrubbed.toString(), isNot(contains('Hilal')));
    expect(scrubbed.toString(), isNot(contains('token')));
    expect(
      ScrubbedError.of(StateError('answer text')).toString(),
      'StateError',
    );
  });

  test('tests and debug runs never report', () {
    expect(CrashReporter.supported, isFalse);
  });
}
