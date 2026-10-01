import 'package:flutter/material.dart';

import '../../../app/placeholder_screens.dart';

/// Stub; replaced by the feature implementation.
class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key, this.source});

  /// Where the paywall was opened from (analytics only).
  final String? source;
  @override
  Widget build(BuildContext context) =>
      const PlaceholderScreen(title: 'PaywallScreen');
}
