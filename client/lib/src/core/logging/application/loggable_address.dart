import 'package:dio/dio.dart';
import 'package:universal_io/universal_io.dart';

/// The query of a signed link opens its file to anyone who reads it.
abstract final class LoggableAddress {
  static Uri withoutQuery(Uri address) => Uri(
    scheme: address.scheme,
    host: address.host,
    port: address.port,
    path: address.path,
  );

  static Object stripQueryFromError(Object error) => switch (error) {
    HttpException(:final message, :final uri?) => HttpException(
      message,
      uri: withoutQuery(uri),
    ),
    DioException(error: final HttpException cause) => error.copyWith(
      error: stripQueryFromError(cause),
    ),
    _ => error,
  };
}
