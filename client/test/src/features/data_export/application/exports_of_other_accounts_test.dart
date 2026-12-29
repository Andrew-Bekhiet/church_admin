import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/data_export/application/export_operations_storage.dart';
import 'package:dio/dio.dart';
import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:universal_io/universal_io.dart';

void main() {
  late MemoryFileSystem fileSystem;
  late _MockDio dio;
  late ExportOperationsStorage storage;
  late String? signedInAccountId;

  setUp(() {
    registerFallbackValue(Uri.base);
    PathProviderPlatform.instance = _FakePathProviderPlatform();
    fileSystem = MemoryFileSystem();
    dio = _MockDio();
    signedInAccountId = 'account-1';
    storage = ExportOperationsStorage(
      dioClient: dio,
      fileSystem: fileSystem,
      userDataWiper: _MockUserDataWiper(),
      readAccountId: () => signedInAccountId,
    );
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

  Future<DataExportFile> save() => storage.saveFile(
    downloadUrl: 'https://example.com/attendance.xlsx?signature=secret',
    deletionsCountBeforeRequest: storage.deletionsCount,
    onProgress: (_) {},
  );

  Future<List<String>> listSavedFileNames() async => [
    for (final file in await storage.listSavedFiles()) p.basename(file.path),
  ];

  test('a file is listed only for the account that saved it', () async {
    final file = await save();

    signedInAccountId = 'account-2';
    expect(await storage.listSavedFiles(), isEmpty);

    signedInAccountId = null;
    expect(await storage.listSavedFiles(), isEmpty);

    signedInAccountId = 'account-1';
    expect(await storage.listSavedFiles(), [file]);
  });

  test('deleting the saved files deletes those of every account', () async {
    await save();
    signedInAccountId = 'account-2';
    await save();

    await storage.deleteSavedFiles();

    final exportsDirectory = await storage.getExportsDirectory();
    expect(exportsDirectory.existsSync(), isFalse);
  });

  test('nothing is saved while nobody is signed in', () async {
    signedInAccountId = null;

    await expectLater(save(), throwsA(isA<SavedExportsDeletedException>()));
  });

  test('files saved before each account had a directory go to the account that '
      'is signed in', () async {
    final exportsDirectory = await storage.getExportsDirectory();
    exportsDirectory.childFile('old.xlsx').createSync(recursive: true);

    expect(await listSavedFileNames(), ['old.xlsx']);

    signedInAccountId = 'account-2';
    expect(await listSavedFileNames(), isEmpty);
  });

  test('a download that breaks off reports no signed link', () async {
    when(
      () => dio.downloadUri(
        any(),
        any(),
        onReceiveProgress: any(named: 'onReceiveProgress'),
      ),
    ).thenAnswer((invocation) {
      final uri = invocation.positionalArguments.first as Uri;

      throw DioException(
        requestOptions: RequestOptions(),
        error: HttpException('Connection closed', uri: uri),
      );
    });

    await expectLater(
      save(),
      throwsA(
        isA<DioException>().having(
          (error) => error.toString(),
          'what a log shows',
          allOf(
            contains('https://example.com/attendance.xlsx'),
            isNot(contains('secret')),
          ),
        ),
      ),
    );
  });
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
