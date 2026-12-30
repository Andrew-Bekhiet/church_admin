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

void main() {
  setUp(() {
    registerFallbackValue(Uri.base);
    final mockPathProviderPlatform = MockPathProviderPlatform();
    when(
      mockPathProviderPlatform.getApplicationDocumentsPath,
    ).thenAnswer((_) async => '/');

    PathProviderPlatform.instance = mockPathProviderPlatform;
  });

  tearDown(() {
    reset(PathProviderPlatform.instance);
  });

  test('saveFile downloads the file', () async {
    final mockDio = MockDio();
    final mockFileSystem = MemoryFileSystem();
    final testProgress = List.generate(10, (i) => i);
    const downloadUrl = 'https://example.com/file.zip';

    when(
      () => mockDio.downloadUri(
        captureAny(),
        captureAny(),
        onReceiveProgress: captureAny(named: 'onReceiveProgress'),
      ),
    ).thenAnswer((i) async {
      final onReceiveProgress = i.namedArguments[#onReceiveProgress];
      for (final progress in testProgress) {
        await onReceiveProgress?.call(progress, testProgress.length);
      }

      final savePath = i.positionalArguments[1] as String;
      mockFileSystem.file(savePath).createSync();

      final mockResponse = MockResponse();
      when(() => mockResponse.statusCode).thenReturn(200);

      return mockResponse;
    });

    final unit = ExportOperationsStorage(
      dioClient: mockDio,
      fileSystem: mockFileSystem,
      userDataWiper: MockUserDataWiper(),
      readAccountId: () => 'account-1',
      loggingService: FakeLoggingService(),
    );

    int capturedProgressIndex = 0;
    final file = await unit.saveFile(
      downloadUrl: downloadUrl,
      deletionsCountBeforeRequest: unit.deletionsCount,
      onProgress: (progress) {
        expect(
          progress,
          closeTo(
            testProgress[capturedProgressIndex] / testProgress.length,
            0.001,
          ),
        );
        capturedProgressIndex++;
      },
    );

    expect(mockFileSystem.file(file.path).existsSync(), isTrue);
  });

  test('saving a file named like a saved one keeps both', () async {
    final mockDio = MockDio();
    final mockFileSystem = MemoryFileSystem();
    when(
      () => mockDio.downloadUri(
        any(),
        any(),
        onReceiveProgress: any(named: 'onReceiveProgress'),
      ),
    ).thenAnswer((invocation) async {
      mockFileSystem
          .file(invocation.positionalArguments[1] as String)
          .createSync();

      return MockResponse();
    });
    final unit = ExportOperationsStorage(
      dioClient: mockDio,
      fileSystem: mockFileSystem,
      userDataWiper: MockUserDataWiper(),
      readAccountId: () => 'account-1',
      loggingService: FakeLoggingService(),
    );

    for (final folder in ['a', 'b', 'c']) {
      await unit.saveFile(
        downloadUrl: Uri.https('example.com', '$folder/حضور.xlsx').toString(),
        deletionsCountBeforeRequest: unit.deletionsCount,
        onProgress: (_) {},
      );
    }

    final savedFiles = await unit.listSavedFiles();
    expect(
      savedFiles.map((file) => p.basename(file.path)),
      unorderedEquals(['حضور.xlsx', 'حضور (2).xlsx', 'حضور (3).xlsx']),
    );
  });

  test('two files of the same name that download together are both kept, and '
      'neither is listed before it is whole', () async {
    final mockDio = MockDio();
    final mockFileSystem = MemoryFileSystem();
    final unit = ExportOperationsStorage(
      dioClient: mockDio,
      fileSystem: mockFileSystem,
      userDataWiper: MockUserDataWiper(),
      readAccountId: () => 'account-1',
      loggingService: FakeLoggingService(),
    );
    final bothStarted = Completer<void>();
    final canFinish = Completer<void>();
    var startedCount = 0;
    when(
      () => mockDio.downloadUri(
        any(),
        any(),
        onReceiveProgress: any(named: 'onReceiveProgress'),
      ),
    ).thenAnswer((invocation) async {
      final [uri as Uri, path as String] = invocation.positionalArguments;
      final file = mockFileSystem.file(path)..writeAsStringSync('half');
      if (++startedCount == 2) bothStarted.complete();
      await canFinish.future;
      file.writeAsStringSync(uri.pathSegments.first);

      return MockResponse();
    });

    final saves = [
      for (final folder in ['a', 'b'])
        unit.saveFile(
          downloadUrl: Uri.https('example.com', '$folder/حضور.xlsx').toString(),
          deletionsCountBeforeRequest: unit.deletionsCount,
          onProgress: (_) {},
        ),
    ];
    await bothStarted.future;
    expect(await unit.listSavedFiles(), isEmpty);
    canFinish.complete();
    final [first, second] = await saves.wait;

    expect(mockFileSystem.file(first.path).readAsStringSync(), 'a');
    expect(mockFileSystem.file(second.path).readAsStringSync(), 'b');
    expect(await unit.listSavedFiles(), unorderedEquals([first, second]));
  });

  test(
    'a file requested before the saved files were deleted is not kept',
    () async {
      final mockDio = MockDio();
      final mockFileSystem = MemoryFileSystem();
      final unit = ExportOperationsStorage(
        dioClient: mockDio,
        fileSystem: mockFileSystem,
        userDataWiper: MockUserDataWiper(),
        readAccountId: () => 'account-1',
        loggingService: FakeLoggingService(),
      );
      when(
        () => mockDio.downloadUri(
          any(),
          any(),
          onReceiveProgress: any(named: 'onReceiveProgress'),
        ),
      ).thenAnswer((invocation) async {
        mockFileSystem
            .file(invocation.positionalArguments[1] as String)
            .createSync(recursive: true);

        return MockResponse();
      });
      final deletionsCountBeforeRequest = unit.deletionsCount;
      await unit.deleteSavedFiles();

      await expectLater(
        unit.saveFile(
          downloadUrl: 'https://example.com/attendance.xlsx',
          deletionsCountBeforeRequest: deletionsCountBeforeRequest,
          onProgress: (_) {},
        ),
        throwsA(isA<SavedExportsDeletedException>()),
      );

      expect(await unit.listSavedFiles(), isEmpty);
    },
  );

  test('a file whose download ends after the saved files were deleted is not '
      'kept', () async {
    final mockDio = MockDio();
    final mockFileSystem = MemoryFileSystem();
    final unit = ExportOperationsStorage(
      dioClient: mockDio,
      fileSystem: mockFileSystem,
      userDataWiper: MockUserDataWiper(),
      readAccountId: () => 'account-1',
      loggingService: FakeLoggingService(),
    );
    when(
      () => mockDio.downloadUri(
        any(),
        any(),
        onReceiveProgress: any(named: 'onReceiveProgress'),
      ),
    ).thenAnswer((invocation) async {
      await unit.deleteSavedFiles();
      mockFileSystem
          .file(invocation.positionalArguments[1] as String)
          .createSync(recursive: true);

      return MockResponse();
    });

    await expectLater(
      unit.saveFile(
        downloadUrl: 'https://example.com/attendance.xlsx',
        deletionsCountBeforeRequest: unit.deletionsCount,
        onProgress: (_) {},
      ),
      throwsA(isA<SavedExportsDeletedException>()),
    );

    expect(await unit.listSavedFiles(), isEmpty);
  });

  test('a file deleted while its download folder is being removed is not '
      'reported as saved', () async {
    final mockDio = MockDio();
    late final ExportOperationsStorage unit;
    final mockFileSystem = MemoryFileSystem(
      opHandle: (path, operation) {
        final isRemovingDownloadFolder =
            operation == FileSystemOp.delete && path.contains('.unfinished');
        if (isRemovingDownloadFolder) unawaited(unit.deleteSavedFiles());
      },
    );
    unit = ExportOperationsStorage(
      dioClient: mockDio,
      fileSystem: mockFileSystem,
      userDataWiper: MockUserDataWiper(),
      readAccountId: () => 'account-1',
      loggingService: FakeLoggingService(),
    );
    when(
      () => mockDio.downloadUri(
        any(),
        any(),
        onReceiveProgress: any(named: 'onReceiveProgress'),
      ),
    ).thenAnswer((invocation) async {
      mockFileSystem
          .file(invocation.positionalArguments[1] as String)
          .createSync();

      return MockResponse();
    });

    await expectLater(
      unit.saveFile(
        downloadUrl: 'https://example.com/attendance.xlsx',
        deletionsCountBeforeRequest: unit.deletionsCount,
        onProgress: (_) {},
      ),
      throwsA(isA<SavedExportsDeletedException>()),
    );
  });

  test(
    'a file is saved even when its download folder cannot be removed',
    () async {
      final mockDio = MockDio();
      final mockFileSystem = MemoryFileSystem(
        opHandle: (path, operation) {
          if (operation == FileSystemOp.delete) {
            throw FileSystemException('Cannot delete', path);
          }
        },
      );
      final unit = ExportOperationsStorage(
        dioClient: mockDio,
        fileSystem: mockFileSystem,
        userDataWiper: MockUserDataWiper(),
        readAccountId: () => 'account-1',
        loggingService: FakeLoggingService(),
      );
      when(
        () => mockDio.downloadUri(
          any(),
          any(),
          onReceiveProgress: any(named: 'onReceiveProgress'),
        ),
      ).thenAnswer((invocation) async {
        mockFileSystem
            .file(invocation.positionalArguments[1] as String)
            .createSync();

        return MockResponse();
      });

      final file = await unit.saveFile(
        downloadUrl: 'https://example.com/attendance.xlsx',
        deletionsCountBeforeRequest: unit.deletionsCount,
        onProgress: (_) {},
      );

      expect(await unit.listSavedFiles(), [file]);
    },
  );

  test('listSavedFiles returns the saved files', () async {
    final mockDio = MockDio();
    final mockFileSystem = MemoryFileSystem();

    final unit = ExportOperationsStorage(
      dioClient: mockDio,
      fileSystem: mockFileSystem,
      userDataWiper: MockUserDataWiper(),
      readAccountId: () => 'account-1',
      loggingService: FakeLoggingService(),
    );
    final exportsDirectory = await unit.getExportsDirectory();

    expect(await unit.listSavedFiles(), isEmpty);

    final testFilePaths = List.generate(
      10,
      (i) => p.join(exportsDirectory.path, 'account-1', 'file$i.xlsx'),
    );
    for (final filePath in testFilePaths) {
      mockFileSystem.file(filePath).createSync(recursive: true);
    }

    expect(
      await unit.listSavedFiles(),
      testFilePaths
          .map(
            (filePath) => isA<DataExportFile>().having(
              (file) => file.path,
              'path',
              filePath,
            ),
          )
          .toList(),
    );
  });
}

final class MockDio extends Mock implements Dio {}

final class MockResponse extends Mock implements Response {}

final class MockPathProviderPlatform extends Mock
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {}

final class MockUserDataWiper extends Mock implements UserDataWiper {}
