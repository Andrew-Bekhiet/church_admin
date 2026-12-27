import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/users_dao.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/group.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/study_year.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id_and_image.dart';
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

    const area = Area(id: 'a1', name: 'منطقة الزيتون');
    const service = Service(id: 's1', name: 'خدمة ابتدائي');
    const group = Group(id: 'g1', name: 'مجموعة الشباب');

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
    late FakeLoggingService logging;
    final usersFailure = StateError('users query failed');
    final usersFailureStack = StackTrace.current;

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
      logging = FakeLoggingService();
    });

    Matcher subgroup(List<String> userNames, {String? title}) =>
        isA<UserAdminSubgroup>()
            .having((s) => s.title, 'title', title)
            .having((s) => s.users.map((u) => u.name), 'users', userNames);

    Matcher allStudyYears(List<String> userNames) =>
        subgroup(userNames, title: 'كل السنوات الدراسية');

    Matcher studyYear(String name, List<String> userNames) =>
        subgroup(userNames, title: name);

    Matcher groupOf(
      UserAdminGroupKind kind,
      List<Matcher> subgroups, {
      ViewableWithIDAndImage? scope,
    }) => isA<UserAdminGroup>()
        .having((g) => g.kind, 'kind', kind)
        .having((g) => g.scope, 'scope', scope)
        .having((g) => g.subgroups, 'subgroups', subgroups);

    Matcher superAdmins(List<String> userNames) =>
        groupOf(UserAdminGroupKind.superAdmins, [subgroup(userNames)]);

    Matcher unscoped(List<String> userNames) =>
        groupOf(UserAdminGroupKind.unscoped, [subgroup(userNames)]);

    Matcher areaGroup(Area area, List<String> userNames) =>
        groupOf(UserAdminGroupKind.area, scope: area, [subgroup(userNames)]);

    Matcher serviceGroup(Service service, List<Matcher> subgroups) =>
        groupOf(UserAdminGroupKind.service, scope: service, subgroups);

    blocTest<ManageUsersCubit, ManageUsersState>(
      'users open grouped under the areas and services they administer',
      setUp: () => stubUsers([
        user('مينا', adminOn: [area, service]),
        user('مريم', adminOn: [service]),
      ]),
      build: () => ManageUsersCubit(usersDao: dao),
      wait: Duration.zero,
      verify: (cubit) {
        expect(cubit.state.view, ManageUsersView.grouped);
        expect(cubit.state.groups, [
          serviceGroup(service, [
            allStudyYears(['مريم', 'مينا']),
          ]),
          areaGroup(area, ['مينا']),
        ]);
      },
    );

    blocTest<ManageUsersCubit, ManageUsersState>(
      'super admins come first in their own group and still appear '
      'under their scopes',
      setUp: () => stubUsers([
        user('مينا', adminOn: [service]),
        user(
          'مريم',
          adminOn: [service],
          permissions: {UserPermission.writeAllData},
        ),
        user('يوسف', permissions: {UserPermission.manageAllUsers}),
      ]),
      build: () => ManageUsersCubit(usersDao: dao),
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.groups, [
        superAdmins(['مريم', 'يوسف']),
        serviceGroup(service, [
          allStudyYears(['مريم', 'مينا']),
        ]),
      ]),
    );

    blocTest<ManageUsersCubit, ManageUsersState>(
      'service admins are split by study year with all-years admins first',
      setUp: () => stubUsers([
        user(
          'مينا',
          adminOn: [service],
          studyYear: StudyYear(order: 2, name: 'ثانية'),
        ),
        user('مريم', adminOn: [service]),
        user(
          'يوسف',
          adminOn: [service],
          studyYear: StudyYear(order: 1, name: 'أولى'),
        ),
      ]),
      build: () => ManageUsersCubit(usersDao: dao),
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.groups, [
        serviceGroup(service, [
          allStudyYears(['مريم']),
          studyYear('أولى', ['يوسف']),
          studyYear('ثانية', ['مينا']),
        ]),
      ]),
    );

    blocTest<ManageUsersCubit, ManageUsersState>(
      'all-years admins stay on top even when study years have negative order',
      setUp: () => stubUsers([
        user(
          'مينا',
          adminOn: [service],
          studyYear: StudyYear(order: -3, name: 'حضانة 3'),
        ),
        user('مريم', adminOn: [service]),
        user(
          'يوسف',
          adminOn: [service],
          studyYear: StudyYear(order: -5, name: 'حضانة 1'),
        ),
      ]),
      build: () => ManageUsersCubit(usersDao: dao),
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.groups, [
        serviceGroup(service, [
          allStudyYears(['مريم']),
          studyYear('حضانة 1', ['يوسف']),
          studyYear('حضانة 3', ['مينا']),
        ]),
      ]),
    );

    blocTest<ManageUsersCubit, ManageUsersState>(
      'users who only administer a group are listed as having no scope',
      setUp: () => stubUsers([
        user('مينا', adminOn: [group]),
        user('مريم', adminOn: [service, group]),
      ]),
      build: () => ManageUsersCubit(usersDao: dao),
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.groups, [
        serviceGroup(service, [
          allStudyYears(['مريم']),
        ]),
        unscoped(['مينا']),
      ]),
    );

    blocTest<ManageUsersCubit, ManageUsersState>(
      'grouped view shows every user even when they span several pages',
      setUp: () => stubUsers([
        user('مينا', adminOn: [service]),
        user('مريم', adminOn: [service]),
        user('يوسف'),
        user('بيتر', adminOn: [area]),
        user('ماري'),
      ]),
      build: () => ManageUsersCubit(usersDao: dao),
      wait: Duration.zero,
      verify: (cubit) {
        expect(cubit.state.isLoading, isFalse);
        expect(cubit.state.groups, [
          serviceGroup(service, [
            allStudyYears(['مريم', 'مينا']),
          ]),
          areaGroup(area, ['بيتر']),
          unscoped(['ماري', 'يوسف']),
        ]);
      },
    );

    blocTest<ManageUsersCubit, ManageUsersState>(
      'searching a name switches to a flat list of the matching users only',
      setUp: () => stubUsers([
        user('مينا', adminOn: [service]),
        user('مريم', adminOn: [service]),
        user('مارك'),
      ]),
      build: () => ManageUsersCubit(usersDao: dao),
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
      build: () => ManageUsersCubit(usersDao: dao),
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
      build: () => ManageUsersCubit(usersDao: dao),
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
      build: () => ManageUsersCubit(usersDao: dao),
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

    blocTest<ManageUsersCubit, ManageUsersState>(
      'the flat view loads every page on its own',
      setUp: () => stubUsers([
        user('مينا'),
        user('مريم'),
        user('يوسف'),
        user('بيتر'),
        user('ماري'),
      ]),
      build: () => ManageUsersCubit(usersDao: dao),
      act: (cubit) => cubit.showFlat(),
      wait: Duration.zero,
      verify: (cubit) {
        expect(cubit.state.isLoading, isFalse);
        expect(cubit.state.users.map((u) => u.name), [
          'بيتر',
          'ماري',
          'مريم',
          'مينا',
          'يوسف',
        ]);
      },
    );

    blocTest<ManageUsersCubit, ManageUsersState>(
      'switching back to the grouped view completes the groups',
      setUp: () => stubUsers([
        user('مينا', adminOn: [service]),
        user('مريم', adminOn: [service]),
        user('يوسف', adminOn: [service]),
      ]),
      build: () => ManageUsersCubit(usersDao: dao),
      act: (cubit) async {
        cubit.showFlat();
        await Future<void>.delayed(Duration.zero);
        cubit.showGrouped();
      },
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.groups, [
        serviceGroup(service, [
          allStudyYears(['مريم', 'مينا', 'يوسف']),
        ]),
      ]),
    );
    blocTest<ManageUsersCubit, ManageUsersState>(
      'a users list that fails to load reports its error with the stack',
      setUp: () {
        when(() => dao.baseStreamAllConfig).thenReturn(MockStreamAllConfig());
        when(
          () => dao.streamAllWithConfig(
            streamAllConfig: any(named: 'streamAllConfig'),
            searchQuery: any(named: 'searchQuery'),
            where: any(named: 'where'),
            overrideTotalLimit: any(named: 'overrideTotalLimit'),
          ),
        ).thenAnswer(
          (_) => PaginatableStream<User, String?>(
            parametersStream: Stream.value(null),
            pageSize: pageSize,
            factory: (_) => Stream.error(usersFailure, usersFailureStack),
          ),
        );
      },
      build: () => ManageUsersCubit(usersDao: dao, loggingService: logging),
      wait: Duration.zero,
      verify: (_) => expect(
        logging.reportedExceptions.single,
        isA<LogRecord>()
            .having((r) => r.error, 'error', usersFailure)
            .having((r) => r.stackTrace, 'stackTrace', same(usersFailureStack)),
      ),
    );
  });
}
