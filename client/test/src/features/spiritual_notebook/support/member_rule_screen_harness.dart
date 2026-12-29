import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_rule_screen.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import '../../../fakes/mock_auth_bloc.dart';
import 'fake_core_server.dart';
import 'mock_spiritual_notebook_bootstrap_cubit.dart';
import 'pump_spiritual_notebook.dart';

export 'mock_spiritual_notebook_bootstrap_cubit.dart';

/// A member's rule screen over a [FakeCoreServer].
class MemberRuleScreenHarness {
  final ResolvedPersonInfo person;
  final CoreCohort cohort;

  /// What the signed-in servant may do.
  final Set<UserPermission> permissions;

  final FakeCoreServer server = FakeCoreServer();

  MemberRuleScreenHarness({
    required this.person,
    required this.cohort,
    required this.permissions,
  });

  String get rulePath => '/v1/people/${person.personRef}/rule';

  String get levelPath => '/v1/people/${person.personRef}/level';

  Future<void> pumpScreen(
    WidgetTester tester, {
    bool groupRulesOn = false,
    bool questionsOn = false,
    Set<CoreFeature> features = const {},
    ThemeData? theme,
    bool disableAnimations = false,
  }) async {
    final authBloc = MockAuthBloc();
    when(() => authBloc.currentUserData).thenReturn(
      User(
        uid: 'servant-1',
        name: 'خادم',
        person: Person(id: 'servant-person-1', name: 'مينا عادل'),
        permissions: PermissionsSet.fromSet(permissions),
      ),
    );
    final bootstrap = MockSpiritualNotebookBootstrapCubit();
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: SpiritualNotebookBootstrapLoaded(
        cohorts: [cohort],
        selectedCohort: cohort,
        profile: CoreProfile(
          id: 'profile-1',
          displayName: 'مينا',
          role: CoreProfileRole.self,
          features: features,
          pinProtected: false,
        ),
      ),
    );
    when(() => bootstrap.load(force: true)).thenAnswer((_) async {});
    initGlobalProviderContainer([
      coreSupervisionApiProvider.overrideWithValue(
        CoreSupervisionApi(http: server.httpClient),
      ),
      coreGroupRulesApiProvider.overrideWithValue(
        CoreGroupRulesApi(http: server.httpClient),
      ),
      coreQuestionsApiProvider.overrideWithValue(
        CoreQuestionsApi(http: server.httpClient),
      ),
      authBlocProvider.overrideWithValue(authBloc),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(
          enableSpiritualNotebookSupervision: true,
          enableSpiritualNotebookGroupRules: groupRulesOn,
          enableSpiritualNotebookRuleQuestions: questionsOn,
        ),
      ),
    ]);
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await SpiritualNotebookTestApp.pump(
      tester,
      ServantMemberRuleScreen(
        person: person,
        cohort: cohort,
      ),
      theme: theme,
      disableAnimations: disableAnimations,
    );
    await tester.pumpAndSettle();
  }
}
