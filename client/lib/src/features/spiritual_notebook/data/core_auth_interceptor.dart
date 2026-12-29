import 'package:church_admin/src/features/spiritual_notebook/data/core_error_mapper.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_session_manager.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:dio/dio.dart';

class CoreAuthInterceptor extends QueuedInterceptor {
  static const String _authorizationHeader = 'Authorization';

  final Dio _dio;
  final CoreSessionManager _sessionManager;
  final String _appVersion;

  late final Dio _retryDio = Dio(_dio.options)
    ..httpClientAdapter = _dio.httpClientAdapter;

  CoreAuthInterceptor({
    required this._dio,
    required this._sessionManager,
    required this._appVersion,
  });

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final accessToken = await _sessionManager.validAccessToken();
      options.headers[_authorizationHeader] = 'Bearer $accessToken';
      if (_appVersion.isNotEmpty) {
        options.headers['X-App-Version'] = _appVersion;
      }
      handler.next(options);
    } on CoreApiException catch (exception) {
      handler.reject(DioException(requestOptions: options, error: exception));
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final mapped = CoreErrorMapper.fromDioException(err);
    final sessionWasRefused =
        mapped is CoreTokenExpiredException ||
        mapped is CoreUnauthenticatedException;
    if (!sessionWasRefused || err.response == null) {
      handler.next(err);

      return;
    }

    final options = err.requestOptions;
    try {
      final renewed = await _sessionManager.refreshUnlessAlreadyReplaced(
        _bearerTokenOf(options),
      );
      final replayed = options.copyWith(
        headers: {
          ...options.headers,
          _authorizationHeader: 'Bearer ${renewed.accessToken}',
        },
      );
      handler.resolve(await _retryDio.fetch<dynamic>(replayed));
    } on CoreApiException catch (exception) {
      handler.next(DioException(requestOptions: options, error: exception));
    } on DioException catch (replayError) {
      handler.next(replayError);
    }
  }

  String _bearerTokenOf(RequestOptions options) {
    final header = options.headers[_authorizationHeader]?.toString() ?? '';

    return header.replaceFirst('Bearer ', '');
  }
}
