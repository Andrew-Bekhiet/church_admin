import 'package:dio/dio.dart';
import 'package:universal_io/universal_io.dart';

/// The query of a signed link opens its file to anyone who reads it.
extension UriSecretsRemoval on Uri {
  Uri removeUserInfoQueryAndFragment() =>
      Uri(scheme: scheme, host: host, port: port, path: path);
}

extension HttpErrorUriSecretsRemoval on Object {
  /// A [DioException] also loses its response, which repeats the address.
  /// Errors of other kinds are returned unchanged.
  Object maybeRemoveUriSecretsFromHttpError() => switch (this) {
    HttpException(:final message, :final uri?) => HttpException(
      message,
      uri: uri.removeUserInfoQueryAndFragment(),
    ),
    DioException(
      :final requestOptions,
      :final type,
      :final error,
      :final stackTrace,
      :final message,
    ) =>
      DioException(
        requestOptions: RequestOptions(
          method: requestOptions.method,
          path: requestOptions.uri.removeUserInfoQueryAndFragment().toString(),
        ),
        type: type,
        error: error?.maybeRemoveUriSecretsFromHttpError(),
        stackTrace: stackTrace,
        message: message,
      ),
    _ => this,
  };
}
