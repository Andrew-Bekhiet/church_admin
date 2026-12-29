import 'package:dio/dio.dart';
import 'package:universal_io/universal_io.dart';

/// The query of a signed link opens its file to anyone who reads it.
extension UriSecretsRemoval on Uri {
  Uri removeUserInfoQueryAndFragment() =>
      Uri(scheme: scheme, host: host, port: port, path: path);
}

extension HttpExceptionUriSecretsRemoval on Object {
  /// Errors that are no [HttpException] and carry none are returned unchanged.
  Object maybeRemoveHttpExceptionUriSecrets() => switch (this) {
    HttpException(:final message, :final uri?) => HttpException(
      message,
      uri: uri.removeUserInfoQueryAndFragment(),
    ),
    final DioException exception when exception.error is HttpException =>
      exception.copyWith(
        error: exception.error?.maybeRemoveHttpExceptionUriSecrets(),
      ),
    _ => this,
  };
}
