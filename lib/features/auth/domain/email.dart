/// Trims what people paste around an address (spaces, a trailing newline).
String normalizeEmail(String input) => input.trim();

final _plausibleEmail = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@.]{2,}$');

/// A cheap shape check that keeps "Kodu gönder" disabled until the address
/// could work. GoTrue remains the authority on what is deliverable.
bool isPlausibleEmail(String input) =>
    _plausibleEmail.hasMatch(normalizeEmail(input));
