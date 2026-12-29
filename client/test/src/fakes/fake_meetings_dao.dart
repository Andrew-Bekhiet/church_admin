import 'dart:async';

import 'package:church_admin/src/core/services/database/gql_definintions/meetings_dao.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeMeetingsDAO extends Fake implements MeetingsDAO {
  final List<Meeting> createdMeetings = [];
  final List<Meeting> updatedMeetings = [];
  Object? createError;
  bool updatesFindNothing = false;
  Completer<void>? saveGate;

  @override
  Future<Meeting> createObject({required Meeting newObject}) async {
    await saveGate?.future;
    if (createError case final error?) throw error;
    createdMeetings.add(newObject);

    return newObject;
  }

  @override
  Future<Meeting?> updateObject({
    required Meeting newObject,
    required Meeting oldObject,
  }) async {
    await saveGate?.future;
    if (updatesFindNothing) return null;
    if (newObject != oldObject) updatedMeetings.add(newObject);

    return newObject;
  }
}
