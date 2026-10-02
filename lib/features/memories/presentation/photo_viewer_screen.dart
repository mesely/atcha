import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// Full-screen photos of one memory. Placeholder; wave 2 builds it.
class PhotoViewerScreen extends StatelessWidget {
  const PhotoViewerScreen({
    super.key,
    required this.memoryId,
    required this.index,
  });

  final String memoryId;
  final int index;

  @override
  Widget build(BuildContext context) => const AtchaPage(children: []);
}
