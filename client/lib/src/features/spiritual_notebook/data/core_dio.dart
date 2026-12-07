import 'package:dio/dio.dart';

/// The Dio every Core call goes through.
///
/// It gives up on a Core that does not answer, so the notebook says it cannot
/// reach the Core instead of loading for ever: Church Admin must never stop
/// because of the Core (church-admin.md Part A).
abstract final class CoreDio {
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 20);

  static Dio create() => Dio(
    BaseOptions(
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
    ),
  );
}
