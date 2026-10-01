import 'package:flutter/material.dart';

import '../../../app/placeholder_screens.dart';

/// Stub; replaced by the feature implementation.
class GameScreen extends StatelessWidget {
  const GameScreen({super.key, required this.gameTypeId});

  final String gameTypeId;
  @override
  Widget build(BuildContext context) =>
      const PlaceholderScreen(title: 'GameScreen');
}
