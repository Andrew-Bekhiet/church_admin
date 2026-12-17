import 'package:dio/dio.dart';

/// The Dio every Core call goes through.
///
/// It gives up on a Core that does not answer, so the notebook says it cannot
/// reach the Core instead of loading for ever: whatever the Core does, the
/// rest of Church Admin keeps working.
abstract final class CoreDio {
  static const Duration _connectTimeout = Duration(seconds: 10);
  static const Duration _receiveTimeout = Duration(seconds: 20);

  static Dio create() => Dio(
    BaseOptions(
      connectTimeout: _connectTimeout,
      receiveTimeout: _receiveTimeout,
    ),
  );
}
