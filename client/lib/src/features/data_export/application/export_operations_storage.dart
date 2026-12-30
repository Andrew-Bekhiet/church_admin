import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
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
      loggingService: ref.read(loggingServiceProvider),
    ),
  );

  final Dio _dioClient;
  final FileSystem _fileSystem;
  final LoggingService _loggingService;

  int _deletionsCount = 0;

  int get deletionsCount => _deletionsCount;

  ExportOperationsStorage({
    required this._dioClient,
    required this._fileSystem,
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

    final exportsDir = await _maybeCreateExportsDirectory();
    final downloadDir = await exportsDir.createTemp('.unfinished');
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

      savedFile = download.renameSync(_findUnusedPathIn(exportsDir, fileName));
    } finally {
      await _tryDeleteDownloadDirectory(downloadDir);
    }
    _throwIfDeletedSince(deletionsCountBeforeRequest);

    return DataExportFile.fromFile(savedFile);
  }

  Future<List<DataExportFile>> listSavedFiles() async {
    final exportsDir = await _maybeCreateExportsDirectory();

    return exportsDir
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

  Future<Directory> _maybeCreateExportsDirectory() async {
    final exportsDir = await getExportsDirectory();

    return exportsDir.create(recursive: true);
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
