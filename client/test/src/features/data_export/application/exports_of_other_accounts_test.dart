import 'dart:async';

import 'package:church_admin/src/features/auth/data/repos/user_data_wiper.dart';
import 'package:church_admin/src/features/data_export/application/export_operations_storage.dart';
import 'package:church_admin/src/features/data_export/domain/models/data_export_file.dart';
import 'package:dio/dio.dart';
import 'package:file/file.dart';
import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import '../../../fakes/fake_logging_service.dart';

import 'package:universal_io/universal_io.dart' show HttpException;

void main() {
  late MemoryFileSystem fileSystem;
  late _MockDio dio;
  late ExportOperationsStorage storage;
  late String? signedInAccountId;

  ExportOperationsStorage createStorage(FileSystem fileSystem) =>
      ExportOperationsStorage(
        dioClient: dio,
        fileSystem: fileSystem,
        userDataWiper: _MockUserDataWiper(),
        loggingService: FakeLoggingService(),
        readAccountId: () => signedInAccountId,
      );

  setUp(() {
    registerFallbackValue(Uri.base);
    PathProviderPlatform.instance = _FakePathProviderPlatform();
    fileSystem = MemoryFileSystem();
    dio = _MockDio();
    signedInAccountId = 'account-1';
    storage = createStorage(fileSystem);
    when(
      () => dio.downloadUri(
        any(),
        any(),
        onReceiveProgress: any(named: 'onReceiveProgress'),
      ),
    ).thenAnswer((invocation) async {
      fileSystem.file(invocation.positionalArguments[1] as String).createSync();

      return _MockResponse();
    });
  });

  Future<DataExportFile> downloadAndSaveAttendanceExport() => storage.saveFile(
    downloadUrl: 'https://example.com/attendance.xlsx?signature=secret',
    deletionsCountBeforeRequest: storage.deletionsCount,
    onProgress: (_) {},
  );

  Future<List<String>> listSavedFileNames() async => [
    for (final file in await storage.listSavedFiles()) p.basename(file.path),
  ];

  test('a file is listed only for the account that saved it', () async {
    final file = await downloadAndSaveAttendanceExport();

    signedInAccountId = 'account-2';
    expect(await storage.listSavedFiles(), isEmpty);

    signedInAccountId = null;
    expect(await storage.listSavedFiles(), isEmpty);

    signedInAccountId = 'account-1';
    expect(await storage.listSavedFiles(), [file]);
  });

  test('deleting the saved files deletes those of every account', () async {
    await downloadAndSaveAttendanceExport();
    signedInAccountId = 'account-2';
    await downloadAndSaveAttendanceExport();

    await storage.deleteSavedFiles();

    final exportsDirectory = await storage.getExportsDirectory();
    expect(exportsDirectory.existsSync(), isFalse);
  });

  test('nothing is saved while nobody is signed in', () async {
    signedInAccountId = null;

    await expectLater(
      downloadAndSaveAttendanceExport(),
      throwsA(isA<SavedExportsDeletedException>()),
    );
  });

  test('files saved before each account had a directory go to the account that '
      'is signed in', () async {
    final exportsDirectory = await storage.getExportsDirectory();
    exportsDirectory.childFile('old.xlsx').createSync(recursive: true);

    expect(await listSavedFileNames(), ['old.xlsx']);

    signedInAccountId = 'account-2';
    expect(await listSavedFileNames(), isEmpty);
  });

  test(
    'a sign-out before the download can start is reported as such',
    () async {
      late final ExportOperationsStorage storage;
      final fileSystem = MemoryFileSystem(
        opHandle: (path, operation) {
          final isCreatingDownloadDirectory =
              operation == FileSystemOp.create && path.contains('.unfinished');
          if (!isCreatingDownloadDirectory) return;

          unawaited(storage.deleteSavedFiles());
          throw FileSystemException('No such directory', path);
        },
      );
      storage = createStorage(fileSystem);

      await expectLater(
        storage.saveFile(
          downloadUrl: 'https://example.com/attendance.xlsx',
          deletionsCountBeforeRequest: storage.deletionsCount,
          onProgress: (_) {},
        ),
        throwsA(isA<SavedExportsDeletedException>()),
      );
    },
  );

  test('a full disk is not reported as a sign-out', () async {
    final storage = createStorage(
      MemoryFileSystem(
        opHandle: (path, operation) {
          if (path.contains('.unfinished')) {
            throw FileSystemException('No space left', path);
          }
        },
      ),
    );

    await expectLater(
      storage.saveFile(
        downloadUrl: 'https://example.com/attendance.xlsx',
        deletionsCountBeforeRequest: storage.deletionsCount,
        onProgress: (_) {},
      ),
      throwsA(isA<FileSystemException>()),
    );
  });

  for (final (description, createCause) in [
    (
      'breaks off',
      (Uri uri) => HttpException('Connection closed', uri: uri),
    ),
    ('fails without a cause', (Uri uri) => null),
  ]) {
    test('a download that $description reports no signed link', () async {
      when(
        () => dio.downloadUri(
          any(),
          any(),
          onReceiveProgress: any(named: 'onReceiveProgress'),
        ),
      ).thenAnswer((invocation) {
        final uri = invocation.positionalArguments.first as Uri;

        throw DioException(
          requestOptions: RequestOptions(path: '$uri'),
          error: createCause(uri),
        );
      });

      await expectLater(
        downloadAndSaveAttendanceExport(),
        throwsA(
          isA<DioException>()
              .having((error) => '$error', 'text', isNot(contains('secret')))
              .having(
                (error) => '${error.requestOptions.uri}',
                'address',
                'https://example.com/attendance.xlsx',
              ),
        ),
      );
    });
  }
}

final class _MockDio extends Mock implements Dio {}

final class _MockResponse extends Mock implements Response {}

final class _MockUserDataWiper extends Mock implements UserDataWiper {}

final class _FakePathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async => '/';
}
