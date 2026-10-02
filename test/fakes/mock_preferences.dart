import 'package:shared_preferences/shared_preferences.dart';

/// Fresh in-memory SharedPreferences holding [values], for code outside
/// `test/` (e.g. the screenshot harness in `screens_test/`) that cannot
/// call the test-only `setMockInitialValues` itself.
Future<SharedPreferences> mockPreferences([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}
