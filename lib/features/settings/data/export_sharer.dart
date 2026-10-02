import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Hands the export file to the platform share sheet (save to Files, mail
/// to yourself…). Behind a seam so tests can see what would be shared.
abstract interface class ExportSharer {
  Future<void> shareJson(String fileName, String json, {Rect? origin});
}

class PlatformExportSharer implements ExportSharer {
  const PlatformExportSharer();

  @override
  Future<void> shareJson(String fileName, String json, {Rect? origin}) async {
    // In memory: the file never sits in a shared temp directory.
    final file = XFile.fromData(
      Uint8List.fromList(utf8.encode(json)),
      name: fileName,
      mimeType: 'application/json',
    );
    await SharePlus.instance.share(
      ShareParams(
        files: [file],
        fileNameOverrides: [fileName],
        sharePositionOrigin: origin,
      ),
    );
  }
}

final exportSharerProvider = Provider<ExportSharer>(
  (ref) => const PlatformExportSharer(),
);
