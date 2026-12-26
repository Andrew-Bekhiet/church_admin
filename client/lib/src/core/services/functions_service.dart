import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dio/dio.dart';

class FunctionsService {
  static FunctionsService get I =>
      globalProviderContainer.read(functionsServiceProvider);

  static const Duration _attendanceExportTimeout = Duration(minutes: 3);

  final Dio _dio;

  final _pendingDownloadUrls = <int, Future<String>>{};

  FunctionsService({required this._dio});

  HttpsCallable httpsCallable(
    String functionName, {
    HttpsCallableOptions? options,
  }) {
    return globalProviderContainer
        .read(firebaseFunctionsProvider)
        .httpsCallable(functionName, options: options);
  }

  Future<String> getDownloadUrl(
    String table,
    String id, {
    String? contentType,
  }) async {
    final hash = Object.hash(table, id, contentType);
    _pendingDownloadUrls[hash] ??= httpsCallable('getDownloadUrl')
        .call({'table': table, 'id': id, 'contentType': contentType})
        .then((value) {
          // Map.remove returns the removed value
          // which the analyzer marks as unawaited
          unawaited(_pendingDownloadUrls.remove(hash));

          return value.data;
        });

    try {
      return await _pendingDownloadUrls[hash]!;
    } catch (e) {
      // Map.remove returns the removed value
      // which the analyzer marks as unawaited
      unawaited(_pendingDownloadUrls.remove(hash));
      rethrow;
    }
  }

  Future<String> getUploadUrl(
    String table,
    String id, {
    String? contentType,
  }) async {
    return (await httpsCallable(
      'getUploadUrl',
    ).call({'table': table, 'id': id, 'contentType': contentType})).data;
  }

  Future<void> deletePhoto(String table, String id) async {
    await httpsCallable('deletePhoto').call({'table': table, 'id': id});
  }

  Future<bool> tryClaimAccount() async {
    try {
      await httpsCallable('tryClaimAccount').call<void>();

      return true;
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'unauthenticated' ||
          e.code == 'not-found' ||
          e.code == 'aborted') {
        return false;
      }

      rethrow;
    }
  }

  Future<Response> uploadPhoto({
    required String url,
    required Stream<List<int>> fileStream,
    String? contentType,
    int? fileLength,
    void Function(int, int)? onSendProgress,
  }) {
    return _dio.put(
      url,
      data: fileStream,
      options: Options(
        contentType: contentType,
        headers: {'content-length': ?fileLength},
      ),
      onSendProgress: onSendProgress,
    );
  }

  Future<bool> checkHasuraHealth() async {
    final res = await _dio
        .getUri(
          Uri.parse(
            SecretsService.I.hasuraServer,
          ).replace(pathSegments: ['healthz']),
        )
        .timeout(const Duration(seconds: 15));

    return res.data == 'OK';
  }

  Future<void> applyInvitationCode(String invitationCode) async {
    await httpsCallable('applyInvitationCode').call({'code': invitationCode});
  }

  Future<void> registerFirebaseInstallation(String installationId) async {
    await httpsCallable(
      'registerFirebaseInstallation',
    ).call({'installationId': installationId});
  }

  Future<String> getAppDownloadLink(String platform) async {
    final response = await httpsCallable(
      'getAppDownloadLink',
    ).call({'platform': platform});

    return response.data;
  }

  Future<void> deleteMyAccount() async {
    await httpsCallable('deleteMyAccount').call();
  }

  Future<String> createUser(CreateUserRequest request) async {
    final result = await httpsCallable('createUser').call(request.toJson());

    return result.data['uid'] as String;
  }

  Future<String> exportData({
    List<String> areasIds = const [],
    List<String> servicesIds = const [],
    List<String> classesIds = const [],
    List<String> groupsIds = const [],
  }) async {
    final response = await httpsCallable('exportData').call({
      'areasIds': areasIds,
      'servicesIds': servicesIds,
      'classesIds': classesIds,
      'groupsIds': groupsIds,
    });

    return _downloadUrlIn(response.data);
  }

  Future<String> exportAttendance({
    required Meeting meeting,
    required AttendanceExportOptions options,
  }) async {
    final range = options.period.range;
    final response =
        await httpsCallable(
          'exportAttendance',
          options: HttpsCallableOptions(timeout: _attendanceExportTimeout),
        ).call({
          'meetingId': meeting.id,
          'audience': options.audience.name,
          'dayFrom': dateToString(range.start),
          'dayTo': dateToString(range.end),
          'studyYears': options.studyYears.toList(),
          'isMale': options.gender.isMale,
        });

    return _downloadUrlIn(response.data);
  }

  String _downloadUrlIn(Object? exportResponse) {
    if (exportResponse case {'downloadUrl': final String downloadUrl}) {
      return downloadUrl;
    }

    throw Exception(
      'Failed to parse export data response, expected Map<String, dynamic> got $exportResponse',
    );
  }
}
