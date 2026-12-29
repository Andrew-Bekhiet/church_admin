import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/users_dao.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_with_id_and_image.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/user_management/application/manage_users_cubit.dart';
import 'package:church_admin/src/features/user_management/application/manage_users_state.dart';
import 'package:church_admin/src/features/user_management/application/manage_users_view.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:church_admin/src/features/user_management/domain/user_admin_group.dart';
import 'package:church_admin/src/features/user_management/domain/user_admin_group_kind.dart';
import 'package:church_admin/src/features/user_management/domain/user_admin_subgroup.dart';
import 'package:collection/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';

class _MockUsersDAO extends Mock implements UsersDAO {}

class MockStreamAllConfig<T extends ViewableWithID> extends Mock
    implements StreamAllConfig<T> {}

void main() {
  group('ManageUsersCubit', () {
    const pageSize = 2;

    const service = Service(id: 's1', name: 'خدمة ابتدائي');

    User user(
      String name, {
      List<ViewableWithID> adminOn = const [],
      StudyYear? studyYear,
      Set<UserPermission> permissions = const {},
    }) => User(
      uid: name,
      name: name,
      permissions: PermissionsSet.fromSet(permissions),
      adminOn: [
        for (final scope in adminOn)
          AdminOnData(
            permissionId: '${name}_${scope.id}',
            area: scope is Area ? scope : null,
            service: scope is Service ? scope : null,
            serviceStudyYearData: scope is Service ? studyYear : null,
            group: scope is Group ? scope : null,
          ),
      ],
    );

    late _MockUsersDAO dao;

    void stubUsers(List<User> users, {int pageSize = pageSize}) {
      when(() => dao.baseStreamAllConfig).thenReturn(MockStreamAllConfig());
      when(
        () => dao.streamAllWithConfig(
          streamAllConfig: any(named: 'streamAllConfig'),
          searchQuery: any(named: 'searchQuery'),
          where: any(named: 'where'),
          overrideTotalLimit: any(named: 'overrideTotalLimit'),
        ),
      ).thenAnswer((invocation) {
        final searchQuery =
            invocation.namedArguments[#searchQuery] as Stream<String?>? ??
            Stream.value(null);

        return PaginatableStream<User, String?>(
          parametersStream: searchQuery,
          pageSize: pageSize,
          factory: (request) {
            final matching = users
                .sortedBy((u) => u.name)
                .where(
                  (u) =>
                      request.param == null || u.name.contains(request.param!),
                )
                .where(
                  (u) =>
                      request.cursor == null ||
                      u.name.compareTo(request.cursor!.name) > 0,
                )
                .take(pageSize + 1)
                .toList();

            return Stream.value(
              PaginatableStreamResponse(
                data: matching.take(pageSize).toList(),
                cursor: matching.elementAtOrNull(pageSize),
              ),
            );
          },
        );
      });
    }

    setUpAll(() => registerFallbackValue(MockStreamAllConfig<User>()));
    setUp(() {
      dao = _MockUsersDAO();
    });

    Matcher subgroup(List<String> userNames, {String? title}) =>
        isA<UserAdminSubgroup>()
            .having((s) => s.title, 'title', title)
            .having((s) => s.users.map((u) => u.name), 'users', userNames);

    Matcher allStudyYears(List<String> userNames) =>
        subgroup(userNames, title: 'كل السنوات الدراسية');

    Matcher groupOf(
      UserAdminGroupKind kind,
      List<Matcher> subgroups, {
      ViewableWithIDAndImage? scope,
    }) => isA<UserAdminGroup>()
        .having((g) => g.kind, 'kind', kind)
        .having((g) => g.scope, 'scope', scope)
        .having((g) => g.subgroups, 'subgroups', subgroups);

    Matcher serviceGroup(Service service, List<Matcher> subgroups) =>
        groupOf(UserAdminGroupKind.service, scope: service, subgroups);

    blocTest<ManageUsersCubit, ManageUsersState>(
      'searching a name switches to a flat list of the matching users only',
      setUp: () => stubUsers([
        user('مينا', adminOn: [service]),
        user('مريم', adminOn: [service]),
        user('مارك'),
      ]),
      build: () => ManageUsersCubit(
        usersDao: dao,
        analyticsService: AnalyticsService(const [], FakeLoggingService()),
        loggingService: FakeLoggingService(),
      ),
      act: (cubit) => cubit.search('مار'),
      wait: Duration.zero,
      verify: (cubit) {
        expect(cubit.state.view, ManageUsersView.flat);
        expect(cubit.state.users.map((u) => u.name), ['مارك']);
      },
    );

    blocTest<ManageUsersCubit, ManageUsersState>(
      'clearing the search returns to the grouped view it started from',
      setUp: () => stubUsers([
        user('مينا', adminOn: [service]),
      ]),
      build: () => ManageUsersCubit(
        usersDao: dao,
        analyticsService: AnalyticsService(const [], FakeLoggingService()),
        loggingService: FakeLoggingService(),
      ),
      act: (cubit) => cubit
        ..search('مي')
        ..search(''),
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.view, ManageUsersView.grouped),
    );

    blocTest<ManageUsersCubit, ManageUsersState>(
      'clearing the search stays flat when the user had chosen the flat view',
      setUp: () => stubUsers([
        user('مينا', adminOn: [service]),
      ]),
      build: () => ManageUsersCubit(
        usersDao: dao,
        analyticsService: AnalyticsService(const [], FakeLoggingService()),
        loggingService: FakeLoggingService(),
      ),
      act: (cubit) => cubit
        ..showFlat()
        ..search('مي')
        ..search(''),
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.view, ManageUsersView.flat),
    );

    blocTest<ManageUsersCubit, ManageUsersState>(
      'after a search is cleared the grouped view finishes loading '
      'with every user once',
      setUp: () => stubUsers([
        user('مينا', adminOn: [service]),
        user('مريم', adminOn: [service]),
        user('يوسف', adminOn: [service]),
        user('بيتر', adminOn: [service]),
        user('ماري', adminOn: [service]),
      ]),
      build: () => ManageUsersCubit(
        usersDao: dao,
        analyticsService: AnalyticsService(const [], FakeLoggingService()),
        loggingService: FakeLoggingService(),
      ),
      act: (cubit) async {
        cubit.search('مي');
        await Future<void>.delayed(Duration.zero);
        cubit.search('');
      },
      wait: const Duration(milliseconds: 50),
      verify: (cubit) {
        expect(cubit.state.isLoading, isFalse);
        expect(cubit.state.groups, [
          serviceGroup(service, [
            allStudyYears(['بيتر', 'ماري', 'مريم', 'مينا', 'يوسف']),
          ]),
        ]);
      },
    );
  });
}
