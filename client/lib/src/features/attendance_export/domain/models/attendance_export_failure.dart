import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:dio/dio.dart';
import 'package:universal_io/universal_io.dart';

enum AttendanceExportFailure {
  offline,
  timedOut,
  permissionDenied,
  noAttendanceDays,
  noMatchingPeople,
  unknown;

  /// What the error alone tells. Being offline can also arrive as [unknown]:
  /// the iOS SDK turns only a timeout into an error of its own.
  static AttendanceExportFailure of(Object error) => switch (error) {
    FirebaseFunctionsException(code: 'permission-denied') => permissionDenied,
    FirebaseFunctionsException(details: {'reason': 'no-attendance-days'}) =>
      noAttendanceDays,
    FirebaseFunctionsException(details: {'reason': 'no-matching-people'}) =>
      noMatchingPeople,
    FirebaseFunctionsException(code: 'deadline-exceeded') ||
    DioException(type: DioExceptionType.receiveTimeout) ||
    TimeoutException() => timedOut,
    DioException(
      type: DioExceptionType.connectionError ||
          DioExceptionType.connectionTimeout ||
          DioExceptionType.sendTimeout,
    ) ||
    SocketException() => offline,
    _ => unknown,
  };
}
