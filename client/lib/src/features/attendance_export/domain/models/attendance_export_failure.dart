import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:dio/dio.dart';
import 'package:universal_io/universal_io.dart';

enum AttendanceExportFailure {
  offline,
  permissionDenied,
  noAttendanceDays,
  noMatchingPeople,
  unknown;

  static AttendanceExportFailure of(Object error) => switch (error) {
    FirebaseFunctionsException(code: 'permission-denied') => permissionDenied,
    FirebaseFunctionsException(details: {'reason': 'no-attendance-days'}) =>
      noAttendanceDays,
    FirebaseFunctionsException(details: {'reason': 'no-matching-people'}) =>
      noMatchingPeople,
    FirebaseFunctionsException(code: 'unavailable' || 'deadline-exceeded') ||
    DioException(
      type: DioExceptionType.connectionError ||
          DioExceptionType.connectionTimeout ||
          DioExceptionType.receiveTimeout ||
          DioExceptionType.sendTimeout,
    ) ||
    SocketException() ||
    TimeoutException() => offline,
    _ => unknown,
  };
}
