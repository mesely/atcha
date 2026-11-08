import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'overlap_core.dart';

export 'overlap_core.dart';

/// Called by the golden comparators: records (or fails on) the findings.
Future<void> auditAtGolden(String golden) async {
  final mode = Platform.environment['ATOLYE_AUDIT'];
  if (mode == null || mode.isEmpty) return;
  final findings = await auditArtOverText();
  if (mode == 'verbose') {
    File('/tmp/atolye_audit_seen.log').writeAsStringSync(
      '$golden: ${lastAuditSeen.texts} texts, ${lastAuditSeen.arts} art, '
      '${findings.length} findings\n',
      mode: FileMode.append,
    );
  }
  if (findings.isEmpty) return;
  File('/tmp/atolye_audit.log').writeAsStringSync(
    '$golden\n${findings.map((f) => '  $f').join('\n')}\n',
    mode: FileMode.append,
  );
  if (mode == 'fail') {
    fail(
      'Art and text land on each other in $golden:\n  ${findings.join('\n  ')}',
    );
  }
}
