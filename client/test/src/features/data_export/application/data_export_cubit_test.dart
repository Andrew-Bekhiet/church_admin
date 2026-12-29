import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/areas_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/classes_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/groups_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/services_dao.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/services/functions_service.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/data_export/application/data_export_cubit.dart';
import 'package:church_admin/src/features/data_export/application/data_export_state.dart';
import 'package:church_admin/src/features/data_export/application/export_operations_storage.dart';
import 'package:church_admin/src/features/data_export/domain/models/data_export_file.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/recording_analytics_provider.dart';
import '../../../utils.dart';

late ProviderContainer container;

void main() {
  group('DataExportCubit', () {
    late _DataExportCubitFixture fixture;
    const downloadUrl = 'https://example.com/export.xlsx';
    const area = Area(id: 'area-id', name: 'Area');
    const searchQuery = 'Mary';
    final searchSettleDuration = DataExportCubit.searchTrackingDebounce * 1.5;
    final exportedFile = DataExportFile(
      path: '/exports/export.xlsx',
      lastModified: DateTime.utc(2026, 12, 7),
    );

    setUp(() {
      fixture = _DataExportCubitFixture();
      container = initGlobalProviderContainer([
        loggingServiceProvider.overrideWithValue(FakeLoggingService()),
      ]);
    });

    tearDown(defaultTearDown);

    blocTest<DataExportCubit, DataExportState>(
      'shows saved files sorted by last modified date when exports already exist',
      setUp: () {
        fixture.savedFiles = [
          DataExportFile(
            path: 'newer.xlsx',
            lastModified: DateTime(2024, 4, 2),
          ),
          DataExportFile(path: 'older.xlsx', lastModified: DateTime(2024)),
        ];
      },
      build: () => fixture.createCubit(),
      expect: () => [
        isA<DataExportListSavedFiles>().having(
          (state) => state.files,
          'files',
          fixture.savedFiles.sortedBy((file) => file.lastModified),
        ),
      ],
    );

    blocTest<DataExportCubit, DataExportState>(
      'starts a new export when there are no saved files',
      build: () => fixture.createCubit(),
      expect: () => [
        isA<DataExportSelectingObjects>(),
      ],
    );

    blocTest<DataExportCubit, DataExportState>(
      'asks the user to select something before exporting',
      build: () => fixture.createCubit(),
      act: (cubit) async {
        await cubit.stream.whereType<DataExportSelectingObjects>().first;

        await cubit.startExport();
      },
      expect: () => [
        isA<DataExportSelectingObjects>(),
        isA<DataExportMessage>(),
        isA<DataExportSelectingObjects>(),
      ],
      verify: (_) {
        verifyNever(
          () => fixture.functionsService.exportData(
            areasIds: any(named: 'areasIds'),
            servicesIds: any(named: 'servicesIds'),
            classesIds: any(named: 'classesIds'),
            groupsIds: any(named: 'groupsIds'),
          ),
        );
      },
    );

    blocTest<DataExportCubit, DataExportState>(
      'exports selected objects and saves the downloaded file',
      setUp: () {
        when(
          () => fixture.functionsService.exportData(
            areasIds: [area.id],
            servicesIds: any(named: 'servicesIds'),
            classesIds: any(named: 'classesIds'),
            groupsIds: any(named: 'groupsIds'),
          ),
        ).thenAnswer((_) async => downloadUrl);

        when(
          () => fixture.exportOperationsStorage.saveFile(
            downloadUrl: downloadUrl,
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer((invocation) async {
          final onProgress =
              invocation.namedArguments[#onProgress] as void Function(double);
          onProgress(0.3);
          onProgress(0.5);
          onProgress(1);

          return exportedFile;
        });
      },
      build: () => fixture.createCubit(),
      act: (cubit) async {
        await cubit.stream.whereType<DataExportSelectingObjects>().first;

        await cubit.startExport(areasIds: [area.id]);
      },
      expect: () => [
        isA<DataExportSelectingObjects>(),
        const DataExportInProgress(),
        const DataExportInProgress(progress: 0.3),
        const DataExportInProgress(progress: 0.5),
        const DataExportInProgress(progress: 1),
        isA<DataExportCompleted>().having(
          (state) => state.file,
          'file',
          exportedFile,
        ),
      ],
      verify: (_) {
        verify(
          () => fixture.functionsService.exportData(
            areasIds: [area.id],
            servicesIds: captureAny(named: 'servicesIds'),
            classesIds: captureAny(named: 'classesIds'),
            groupsIds: captureAny(named: 'groupsIds'),
          ),
        );
      },
    );

    blocTest<DataExportCubit, DataExportState>(
      'starting an export is tracked by how many of each type were selected',
      setUp: () => when(
        () => fixture.functionsService.exportData(
          areasIds: any(named: 'areasIds'),
          servicesIds: any(named: 'servicesIds'),
          classesIds: any(named: 'classesIds'),
          groupsIds: any(named: 'groupsIds'),
        ),
      ).thenAnswer((_) => Completer<String>().future),
      build: () => fixture.createCubit(),
      act: (cubit) async {
        await cubit.stream.whereType<DataExportSelectingObjects>().first;

        unawaited(cubit.startExport(areasIds: [area.id]));
      },
      verify: (_) => expect(
        fixture.analytics.trackedEventsOf<ExportStart>().single,
        isA<ExportStart>()
            .having((event) => event.areaCount, 'areaCount', 1)
            .having((event) => event.serviceCount, 'serviceCount', 0)
            .having((event) => event.classCount, 'classCount', 0)
            .having((event) => event.groupCount, 'groupCount', 0),
      ),
    );

    blocTest<DataExportCubit, DataExportState>(
      'a failed export is tracked as finishing unsuccessfully',
      setUp: () => when(
        () => fixture.functionsService.exportData(
          areasIds: any(named: 'areasIds'),
          servicesIds: any(named: 'servicesIds'),
          classesIds: any(named: 'classesIds'),
          groupsIds: any(named: 'groupsIds'),
        ),
      ).thenThrow(Exception('offline')),
      build: () => fixture.createCubit(),
      act: (cubit) async {
        await cubit.stream.whereType<DataExportSelectingObjects>().first;

        await cubit.startExport(areasIds: [area.id]);
      },
      verify: (_) => expect(
        fixture.analytics.trackedEventsOf<ExportFinish>().single,
        isA<ExportFinish>().having(
          (event) => event.isSuccess,
          'isSuccess',
          false,
        ),
      ),
    );

    blocTest<DataExportCubit, DataExportState>(
      'searching the same query again after clearing the field is tracked again',
      build: () => fixture.createCubit(),
      act: (cubit) async {
        await cubit.stream.whereType<DataExportSelectingObjects>().first;

        for (final query in [searchQuery, '', searchQuery]) {
          cubit.searchController.add(query);
          await Future<void>.delayed(searchSettleDuration);
        }
      },
      verify: (_) => expect(
        fixture.analytics.trackedEventsOf<ExportSelectionSearchRun>(),
        [
          isA<ExportSelectionSearchRun>().having(
            (event) => event.queryLength,
            'queryLength',
            searchQuery.length,
          ),
          isA<ExportSelectionSearchRun>().having(
            (event) => event.queryLength,
            'queryLength',
            searchQuery.length,
          ),
        ],
      ),
    );

    blocTest<DataExportCubit, DataExportState>(
      'Switches between selecting objects and saved files',
      build: () => fixture.createCubit(),
      act: (cubit) async {
        await cubit.stream.whereType<DataExportSelectingObjects>().first;
        await cubit.switchToSavedFiles();
        cubit.startNewExport();
      },
      expect: () => [
        isA<DataExportSelectingObjects>(),
        isA<DataExportListSavedFiles>(),
        isA<DataExportSelectingObjects>(),
      ],
    );
  });
}

final class _DataExportCubitFixture {
  final authBloc = MockAuthBloc();
  final functionsService = MockFunctionsService();
  final exportOperationsStorage = MockExportOperationsStorage();
  final databaseService = MockDatabaseService();
  final areasDao = MockAreasDAO();
  final servicesDao = MockServicesDAO();
  final classesDao = MockClassesDAO();
  final groupsDao = MockGroupsDAO();
  final analytics = RecordingAnalyticsProvider();

  List<DataExportFile> savedFiles = const [];

  _DataExportCubitFixture() {
    when(() => authBloc.currentUserData).thenReturn(
      User(
        uid: 'uid',
        name: 'User',
        person: Person(id: 'person-id', name: 'Person'),
        permissions: const PermissionsSet.fromSet({
          UserPermission.exportAllData,
        }),
        photoUpdatedAt: DateTime.utc(2026, 12, 7),
        lastEdit: LastRecordedByInfo(
          time: DateTime.utc(2026, 12, 7),
          recordedBy: 'recordedBy',
        ),
      ),
    );
    when(
      exportOperationsStorage.listSavedFiles,
    ).thenAnswer((_) async => savedFiles);

    when(() => databaseService.areas).thenReturn(areasDao);
    when(() => databaseService.services).thenReturn(servicesDao);
    when(() => databaseService.classes).thenReturn(classesDao);
    when(() => databaseService.groups).thenReturn(groupsDao);

    _stubStreamAll(areasDao.streamAll, _emptyPaginatableStream<Area>);
    _stubStreamAll(servicesDao.streamAll, _emptyPaginatableStream<Service>);
    _stubStreamAll(classesDao.streamAll, _emptyPaginatableStream<Class>);
    _stubStreamAll(groupsDao.streamAll, _emptyPaginatableStream<Group>);
  }

  PaginatableStreamBase<T> _emptyPaginatableStream<T>() =>
      PaginatableStream<T, Object?>.simple(
        factory: (_) => Stream.value(
          const PaginatableStreamResponse(data: []),
        ),
      );

  DataExportCubit createCubit() {
    return DataExportCubit(
      authBloc: authBloc,
      functionsService: functionsService,
      exportOperationsStorage: exportOperationsStorage,
      databaseService: databaseService,
      analyticsService: AnalyticsService([analytics], FakeLoggingService()),
      loggingService: container.read(loggingServiceProvider),
    );
  }
}

void _stubStreamAll<T extends ViewableWithID>(
  PaginatableStreamBase<T> Function({
    Stream<List<Filter>>? where,
    Stream<List<OrderBy>>? orderBy,
    Stream<String?>? searchQuery,
  })
  streamAll,
  PaginatableStreamBase<T> Function() streamFactory,
) {
  when(
    () => streamAll(
      searchQuery: any(named: 'searchQuery'),
      where: any(named: 'where'),
      orderBy: any(named: 'orderBy'),
    ),
  ).thenAnswer((_) => streamFactory());
}

final class MockAuthBloc extends Mock implements AuthBloc {}

final class MockFunctionsService extends Mock implements FunctionsService {}

final class MockExportOperationsStorage extends Mock
    implements ExportOperationsStorage {}

final class MockDatabaseService extends Mock implements DatabaseService {}

final class MockAreasDAO extends Mock implements AreasDAO {}

final class MockServicesDAO extends Mock implements ServicesDAO {}

final class MockClassesDAO extends Mock implements ClassesDAO {}

final class MockGroupsDAO extends Mock implements GroupsDAO {}
