import 'package:church_admin/src/core/logging/utils/uri_secrets_removal.dart';
import 'package:dio/dio.dart';
import 'package:universal_io/universal_io.dart';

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
