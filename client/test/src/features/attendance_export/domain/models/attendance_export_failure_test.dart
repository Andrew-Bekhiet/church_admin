import 'dart:async';

import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_failure.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('a failed attendance export', () {
    FirebaseFunctionsException serverError(String code, [Object? details]) =>
        FirebaseFunctionsException(
          code: code,
          message: code,
          details: details,
        );

    final failuresOfErrors = <(Object, AttendanceExportFailure)>[
      (
        serverError('permission-denied'),
        AttendanceExportFailure.permissionDenied,
      ),
      (
        serverError('failed-precondition', {'reason': 'no-attendance-days'}),
        AttendanceExportFailure.noAttendanceDays,
      ),
      (
        serverError('failed-precondition', {'reason': 'no-matching-people'}),
        AttendanceExportFailure.noMatchingPeople,
      ),
      (serverError('unavailable'), AttendanceExportFailure.unknown),
      (serverError('unknown'), AttendanceExportFailure.unknown),
      (serverError('deadline-exceeded'), AttendanceExportFailure.timedOut),
      (TimeoutException('slow'), AttendanceExportFailure.timedOut),
      (
        DioException.receiveTimeout(
          timeout: const Duration(minutes: 1),
          requestOptions: RequestOptions(),
        ),
        AttendanceExportFailure.timedOut,
      ),
      (
        DioException.connectionError(
          requestOptions: RequestOptions(),
          reason: 'offline',
        ),
        AttendanceExportFailure.offline,
      ),
      (serverError('not-found'), AttendanceExportFailure.unknown),
      (
        serverError('failed-precondition', {'reason': 'from-a-newer-server'}),
        AttendanceExportFailure.unknown,
      ),
    ];

    for (final (error, failure) in failuresOfErrors) {
      final cause = switch (error) {
        FirebaseFunctionsException(:final code, :final details) =>
          '$code ${details ?? ''}'.trim(),
        DioException(:final type) => type.name,
        _ => '${error.runtimeType}',
      };

      test('caused by $cause is ${failure.name}', () {
        expect(AttendanceExportFailure.of(error), failure);
      });
    }
  });
}
