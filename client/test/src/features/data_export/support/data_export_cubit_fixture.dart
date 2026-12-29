import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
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
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/recording_analytics_provider.dart';

final class DataExportCubitFixture {
  final authBloc = MockAuthBloc();
  final functionsService = MockFunctionsService();
  final exportOperationsStorage = MockExportOperationsStorage();
  final databaseService = MockDatabaseService();
  final areasDao = MockAreasDAO();
  final servicesDao = MockServicesDAO();
  final classesDao = MockClassesDAO();
  final groupsDao = MockGroupsDAO();
  final analytics = RecordingAnalyticsProvider();
  final logging = FakeLoggingService();

  List<DataExportFile> savedFiles = const [];
  int savedFilesDeletionsCount = 0;

  DataExportCubitFixture() {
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
    when(
      () => exportOperationsStorage.deletionsCount,
    ).thenAnswer((_) => savedFilesDeletionsCount);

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
      analyticsService: AnalyticsService([analytics], logging),
      loggingService: logging,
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
