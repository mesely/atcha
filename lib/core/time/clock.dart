import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Current time. Inject a fixed clock in tests instead of calling
/// `DateTime.now()` directly.
typedef Clock = DateTime Function();

final clockProvider = Provider<Clock>((ref) => DateTime.now);
