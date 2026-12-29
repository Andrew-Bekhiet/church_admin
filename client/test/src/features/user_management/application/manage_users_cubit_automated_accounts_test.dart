import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/users_dao.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/user_management/application/manage_users_cubit.dart';
import 'package:church_admin/src/features/user_management/application/manage_users_state.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:church_admin/src/features/user_management/data/models/user_type.dart';
import 'package:church_admin/src/features/user_management/domain/user_admin_group.dart';
import 'package:church_admin/src/features/user_management/domain/user_admin_group_kind.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';

class _MockUsersDAO extends Mock implements UsersDAO {}

class _MockStreamAllConfig extends Mock implements StreamAllConfig<User> {}

void main() {
  group('ManageUsersCubit with automated accounts', () {
    const service = Service(id: 's1', name: 'خدمة ابتدائي');
    const fingerprintBot = User(
      uid: 'fingerprint-bot',
      name: 'بصمة الحضور',
      userType: UserType.fingerprintBot,
    );
    const serviceAdmin = User(
      uid: 'service-admin',
      name: 'خادم الخدمة',
      adminOn: [
        AdminOnData(permissionId: 'service-admin_s1', service: service),
      ],
    );
    const servantWithoutScope = User(
      uid: 'servant-without-scope',
      name: 'خادم بدون مسؤولية',
    );

    late _MockUsersDAO dao;

    void stubUsers(List<User> users) {
      when(() => dao.baseStreamAllConfig).thenReturn(_MockStreamAllConfig());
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
          pageSize: users.length,
          factory: (_) => Stream.value(
            PaginatableStreamResponse(data: users),
          ),
        ),
      );
    }

    setUpAll(() => registerFallbackValue(_MockStreamAllConfig()));
    setUp(() => dao = _MockUsersDAO());

    List<List<Object>> kindsAndUsersOf(List<UserAdminGroup> groups) => [
      for (final group in groups)
        [
          group.kind,
          [for (final subgroup in group.subgroups) ...subgroup.users],
        ],
    ];

    blocTest<ManageUsersCubit, ManageUsersState>(
      'asks the server for the users the viewer can manage and for every '
      'automated account',
      setUp: () => stubUsers([]),
      build: () => ManageUsersCubit(
        usersDao: dao,
        analyticsService: AnalyticsService(const [], FakeLoggingService()),
        loggingService: FakeLoggingService(),
      ),
      wait: Duration.zero,
      verify: (_) async {
        final where =
            verify(
                  () => dao.streamAllWithConfig(
                    streamAllConfig: any(named: 'streamAllConfig'),
                    searchQuery: any(named: 'searchQuery'),
                    where: captureAny(named: 'where'),
                    overrideTotalLimit: any(named: 'overrideTotalLimit'),
                  ),
                ).captured.single
                as Stream<List<Filter>>;

        expect(
          (await where.first).map((filter) => filter.queryToJson()),
          [
            Input_AuthUsersDataBoolExp(
              $_or: [
                Input_AuthUsersDataBoolExp(
                  currentUserCanManageThisUser: Input_BooleanComparisonExp(
                    $_eq: true,
                  ),
                ),
                Input_AuthUsersDataBoolExp(
                  userType: Input_StringComparisonExp(
                    $_nin: [UserType.human.storedName],
                  ),
                ),
              ],
            ),
          ].map((where) => where.toJson()),
        );
      },
    );

    blocTest<ManageUsersCubit, ManageUsersState>(
      'an automated account stays in the flat list',
      setUp: () => stubUsers([fingerprintBot, serviceAdmin]),
      build: () => ManageUsersCubit(
        usersDao: dao,
        analyticsService: AnalyticsService(const [], FakeLoggingService()),
        loggingService: FakeLoggingService(),
      ),
      act: (cubit) => cubit.showFlat(),
      wait: Duration.zero,
      verify: (cubit) =>
          expect(cubit.state.users, [fingerprintBot, serviceAdmin]),
    );

    blocTest<ManageUsersCubit, ManageUsersState>(
      'automated accounts form their own group after every other group',
      setUp: () =>
          stubUsers([fingerprintBot, servantWithoutScope, serviceAdmin]),
      build: () => ManageUsersCubit(
        usersDao: dao,
        analyticsService: AnalyticsService(const [], FakeLoggingService()),
        loggingService: FakeLoggingService(),
      ),
      wait: Duration.zero,
      verify: (cubit) => expect(kindsAndUsersOf(cubit.state.groups), [
        [
          UserAdminGroupKind.service,
          [serviceAdmin],
        ],
        [
          UserAdminGroupKind.unscoped,
          [servantWithoutScope],
        ],
        [
          UserAdminGroupKind.automatedAccounts,
          [fingerprintBot],
        ],
      ]),
    );

    blocTest<ManageUsersCubit, ManageUsersState>(
      'an automated account that reads all data and serves a service is '
      'listed only among the automated accounts',
      setUp: () => stubUsers([
        const User(
          uid: 'maintenance-bot',
          name: 'صيانة التطبيق',
          userType: UserType.maintenanceBot,
          permissions: PermissionsSet.fromSet({
            UserPermission.approved,
            UserPermission.readAllData,
          }),
          adminOn: [
            AdminOnData(permissionId: 'maintenance-bot_s1', service: service),
          ],
        ),
      ]),
      build: () => ManageUsersCubit(
        usersDao: dao,
        analyticsService: AnalyticsService(const [], FakeLoggingService()),
        loggingService: FakeLoggingService(),
      ),
      wait: Duration.zero,
      verify: (cubit) => expect(
        cubit.state.groups.map((group) => group.kind),
        [UserAdminGroupKind.automatedAccounts],
      ),
    );

    blocTest<ManageUsersCubit, ManageUsersState>(
      'no automated accounts group is shown when there is no automated '
      'account',
      setUp: () => stubUsers([servantWithoutScope]),
      build: () => ManageUsersCubit(
        usersDao: dao,
        analyticsService: AnalyticsService(const [], FakeLoggingService()),
        loggingService: FakeLoggingService(),
      ),
      wait: Duration.zero,
      verify: (cubit) => expect(
        cubit.state.groups.map((group) => group.kind),
        [UserAdminGroupKind.unscoped],
      ),
    );
  });
}
