/// Everything a screens_test file needs.
library;

export 'dart:async' show Completer;

export 'package:atcha/app/router.dart' show Routes;
export 'package:atcha/core/offline/outbox.dart' show OutboxItem, OutboxStatus;
export 'package:atcha/core/supabase/failure.dart';
export 'package:atcha/features/notifications/presentation/push_prompt.dart'
    show pushPromptShownKey;
export 'package:atcha/features/premium/domain/entitlement.dart';
export 'package:atcha/features/premium/domain/store.dart';
export 'package:atcha/features/question/domain/activity_item.dart';
export 'package:atcha/features/question/domain/item_outcome.dart';
export 'package:flutter/material.dart' show EditableText, Icons, TextField;
export 'package:flutter_test/flutter_test.dart';

export '../../test/fakes/seed_content.dart';
export '../../test/fakes/showcase_fixtures.dart';
export 'devices.dart';
export 'harness.dart';
export 'world.dart';
