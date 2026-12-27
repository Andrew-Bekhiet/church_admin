import 'package:church_admin/church_admin.dart';
import 'package:dio/dio.dart';
import 'package:file/file.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart' as p;
import 'package:rxdart/rxdart.dart';

class ExportOperationsStorage {
  static ExportOperationsStorage get I =>
      globalProviderContainer.read(provider);
  static final provider = Provider<ExportOperationsStorage>(
    (ref) => ExportOperationsStorage(
      dioClient: ref.read(dioProvider),
      fileSystem: ref.read(fileSystemProvider),
      userDataWiper: ref.read(userDataWiperProvider),
    ),
  );

  final Dio _dioClient;
  final FileSystem _fileSystem;

  int _deletionsCount = 0;

  ExportOperationsStorage({
    required this._dioClient,
    required this._fileSystem,
    required UserDataWiper userDataWiper,
  }) {
    userDataWiper.register(deleteSavedFiles);
  }

  Future<DataExportFile> saveFile({
    required String downloadUrl,
    required void Function(double) onProgress,
  }) async {
    final downloadUri = Uri.parse(downloadUrl);
    final deletionsCountBefore = _deletionsCount;

    final file = await _unusedFileNamedAfter(downloadUri);
    await _dioClient.downloadUri(
      downloadUri,
      file.path,
      onReceiveProgress: (count, total) {
        if (total <= 0) return;

        onProgress(count / total);
      },
    );

    if (_deletionsCount != deletionsCountBefore) {
      if (await file.exists()) await file.delete();
      throw const SavedExportsDeletedException();
    }

    return DataExportFile.fromFile(file);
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

  Future<File> _unusedFileNamedAfter(Uri uri) async {
    final exportsDir = await _maybeCreateExportsDirectory();

    final fileName = uri.pathSegments.last;
    final nameWithoutExtension = p.basenameWithoutExtension(fileName);
    final extension = p.extension(fileName);

    File file = _fileSystem.file(p.join(exportsDir.path, fileName));
    for (var copy = 2; await file.exists(); copy++) {
      file = _fileSystem.file(
        p.join(exportsDir.path, '$nameWithoutExtension ($copy)$extension'),
      );
    }

    return file;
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
