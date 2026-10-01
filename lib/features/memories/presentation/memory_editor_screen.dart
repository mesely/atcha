import 'package:flutter/material.dart';

import '../../../app/placeholder_screens.dart';

/// Stub; replaced by the feature implementation.
class MemoryEditorScreen extends StatelessWidget {
  const MemoryEditorScreen({super.key, this.memoryId});

  /// Null creates a new memory.
  final String? memoryId;
  @override
  Widget build(BuildContext context) =>
      const PlaceholderScreen(title: 'MemoryEditorScreen');
}
