import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/logging/utils/http_error_uri_secrets_removal.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/features/auth/data/repos/user_data_wiper.dart';
import 'package:church_admin/src/features/data_export/domain/models/data_export_file.dart';
import 'package:dio/dio.dart';
import 'package:file/file.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart' as p;
import 'package:rxdart/rxdart.dart';

class ExportOperationsStorage {
  static final provider = Provider<ExportOperationsStorage>(
    (ref) => ExportOperationsStorage(
      dioClient: ref.read(dioProvider),
      fileSystem: ref.read(fileSystemProvider),
      userDataWiper: ref.read(userDataWiperProvider),
      readAccountId: () => ref.read(authBlocProvider).currentUserData?.uid,
      loggingService: ref.read(loggingServiceProvider),
    ),
  );

  final Dio _dioClient;
  final FileSystem _fileSystem;
  final String? Function() _readAccountId;
  final LoggingService _loggingService;

  int _deletionsCount = 0;

  int get deletionsCount => _deletionsCount;

  ExportOperationsStorage({
    required this._dioClient,
    required this._fileSystem,
    required this._readAccountId,
    required this._loggingService,
    required UserDataWiper userDataWiper,
  }) {
    userDataWiper.register(deleteSavedFiles);
  }

  Future<DataExportFile> saveFile({
    required String downloadUrl,
    required int deletionsCountBeforeRequest,
    required void Function(double) onProgress,
  }) async {
    _throwIfDeletedSince(deletionsCountBeforeRequest);

    final downloadUri = Uri.parse(downloadUrl);
    final File savedFile;

    final Directory accountDir;
    final Directory downloadDir;
    try {
      accountDir =
          await _createAccountDirectoryAndMoveOldFilesIfSignedIn() ??
          (throw const SavedExportsDeletedException());
      downloadDir = await accountDir.createTemp('.unfinished');
    } on FileSystemException {
      _throwIfDeletedSince(deletionsCountBeforeRequest);
      rethrow;
    }
    try {
      final fileName = downloadUri.pathSegments.last;
      final download = downloadDir.childFile(fileName);
      await _dioClient.downloadUri(
        downloadUri,
        download.path,
        onReceiveProgress: (count, total) {
          if (total <= 0) return;

          onProgress(count / total);
        },
      );
      _throwIfDeletedSince(deletionsCountBeforeRequest);

      savedFile = download.renameSync(_findUnusedPathIn(accountDir, fileName));
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        error.maybeRemoveUriSecretsFromHttpError(),
        stackTrace,
      );
    } finally {
      await _tryDeleteDownloadDirectory(downloadDir);
    }
    _throwIfDeletedSince(deletionsCountBeforeRequest);

    return DataExportFile.fromFile(savedFile);
  }

  Future<List<DataExportFile>> listSavedFiles() async {
    final accountDir = await _createAccountDirectoryAndMoveOldFilesIfSignedIn();
    if (accountDir == null) return const [];

    return accountDir
        .list()
        .whereType<File>()
        .map(DataExportFile.fromFile)
        .toList();
  }

  Future<void> deleteSavedFiles() async {
    if (kIsWeb) return;

    _deletionsCount++;

    final exportsDir = await getExportsDirectory();

    if (await exportsDir.exists()) await exportsDir.delete(recursive: true);
  }

  void _throwIfDeletedSince(int deletionsCountBefore) {
    if (_deletionsCount != deletionsCountBefore) {
      throw const SavedExportsDeletedException();
    }
  }

  Future<void> _tryDeleteDownloadDirectory(Directory downloadDir) async {
    try {
      if (await downloadDir.exists()) await downloadDir.delete(recursive: true);
    } on FileSystemException catch (error, stackTrace) {
      unawaited(
        _loggingService.exception(
          LogRecord(
            moduleName: '$ExportOperationsStorage',
            error: error,
            stackTrace: stackTrace,
          ),
        ),
      );
    }
  }

  String _findUnusedPathIn(Directory directory, String fileName) {
    final nameWithoutExtension = p.basenameWithoutExtension(fileName);
    final extension = p.extension(fileName);

    String path = p.join(directory.path, fileName);
    for (var copy = 2; _fileSystem.file(path).existsSync(); copy++) {
      path = p.join(directory.path, '$nameWithoutExtension ($copy)$extension');
    }

    return path;
  }

  // Each account has its own directory, so that files a sign-out has not
  // deleted yet, or could not delete, never show up for the next account. Files
  // saved before accounts had directories do not say whose they are: they go to
  // the account that is signed in.
  Future<Directory?> _createAccountDirectoryAndMoveOldFilesIfSignedIn() async {
    final accountId = _readAccountId();
    if (accountId == null) return null;

    final exportsDir = await getExportsDirectory();
    final accountDir = await exportsDir
        .childDirectory(accountId)
        .create(recursive: true);
    _moveFilesSavedOutsideAccountDirectories(from: exportsDir, to: accountDir);

    return accountDir;
  }

  void _moveFilesSavedOutsideAccountDirectories({
    required Directory from,
    required Directory to,
  }) {
    for (final file in from.listSync().whereType<File>()) {
      file.renameSync(_findUnusedPathIn(to, p.basename(file.path)));
    }
  }

  @visibleForTesting
  Future<Directory> getExportsDirectory() async {
    final documentsDir = await p.getApplicationDocumentsDirectory();

    return _fileSystem.directory(
      p.join(documentsDir.path, 'exports'),
    );
  }
}

final class SavedExportsDeletedException implements Exception {
  const SavedExportsDeletedException();

  @override
  String toString() => 'The saved exports were deleted during a download';
}
