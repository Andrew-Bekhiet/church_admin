import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

class RecordingPosthog extends Fake implements Posthog {
  final List<PostHogConfig> setups = [];
  final List<String> identifiedUserIds = [];
  final List<Map<String, Object>?> personPropertyUpdates = [];
  int resetCount = 0;
  String? currentUserId;
  Completer<void>? nextIdentifyHold;
  Object? setupFailure;
  Object? identifyFailure;
  Object? resetFailure;

  @override
  Future<void> setup(PostHogConfig config) async {
    setups.add(config);
    if (setupFailure case final failure?) throw failure;
  }

  @override
  Future<void> identify({
    required String userId,
    Map<String, Object>? userProperties,
    Map<String, Object>? userPropertiesSetOnce,
    Map<String, Object?>? options,
  }) async {
    final hold = nextIdentifyHold;
    nextIdentifyHold = null;
    if (hold != null) await hold.future;
    if (identifyFailure case final failure?) throw failure;
    identifiedUserIds.add(userId);
    currentUserId = userId;
  }

  @override
  Future<void> setPersonProperties({
    Map<String, Object>? userPropertiesToSet,
    Map<String, Object>? userPropertiesToSetOnce,
    Map<String, Object?>? options,
  }) async => personPropertyUpdates.add(userPropertiesToSet);

  @override
  Future<void> reset() async {
    if (resetFailure case final failure?) throw failure;
    resetCount++;
    currentUserId = null;
  }
}
