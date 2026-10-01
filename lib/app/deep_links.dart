/// Extracts an invite code from the two link shapes partners share:
/// `https://atcha.app/i/<code>` and `atcha://i/<code>`. Returns null for
/// anything else.
String? inviteCodeFromUri(Uri uri) {
  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  final String? code;
  if (uri.scheme == 'atcha' && uri.host == 'i') {
    code = segments.length == 1 ? segments.single : null;
  } else if ((uri.scheme == 'https' || uri.scheme.isEmpty) &&
      (uri.host == 'atcha.app' || uri.host.isEmpty) &&
      segments.length == 2 &&
      segments.first == 'i') {
    code = segments.last;
  } else {
    code = null;
  }
  if (code == null || !_codePattern.hasMatch(code)) return null;
  return code;
}

final _codePattern = RegExp(r'^[A-Za-z0-9-]{4,32}$');
