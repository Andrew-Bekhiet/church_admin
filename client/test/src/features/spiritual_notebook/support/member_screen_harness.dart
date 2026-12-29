import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import '../../../fakes/mock_auth_bloc.dart';
import 'fake_core_server.dart';
import 'mock_spiritual_notebook_bootstrap_cubit.dart';
import 'pump_spiritual_notebook.dart';

export 'mock_spiritual_notebook_bootstrap_cubit.dart';

/// A member's page over a [FakeCoreServer].
class MemberScreenHarness {
  static const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  static const person = ResolvedPersonInfo(
    personRef: 'person-1',
    displayName: 'ماركو مينا',
  );

  final FakeCoreServer server = FakeCoreServer();
  final MockAuthBloc authBloc = MockAuthBloc();
  final MockSpiritualNotebookBootstrapCubit bootstrap =
      MockSpiritualNotebookBootstrapCubit();

  bool _hasQuestions = false;
  ProgramCatalog? _program;
  bool _areGroupRulesOn = true;
  bool _isFollowUpOn = true;
  _SwitchableFlags _flags = _SwitchableFlags();

  String get answersPath => '/v1/people/${person.personRef}/answers';

  String get summaryPath => '/v1/people/${person.personRef}/summary';

  String get levelPath => '/v1/people/${person.personRef}/level';

  void signIn(Set<UserPermission> permissions) {
    when(() => authBloc.currentUserData).thenReturn(
      User(
        uid: 'servant-1',
        name: 'خادم',
        person: Person(id: 'servant-person-1', name: 'مينا عادل'),
        permissions: PermissionsSet.fromSet({
          UserPermission.approved,
          ...permissions,
        }),
      ),
    );
  }

  /// A linked person, and a servant signed in with [permissions].
  void setUp(Set<UserPermission> permissions) {
    server
      ..reply(summaryPath, [
        FakeCoreReply(200, {'person_ref': person.personRef, 'linked': true}),
      ])
      ..reply('/v1/people/${person.personRef}/days', [
        const FakeCoreReply(200, {'items': <Object>[]}),
      ])
      ..reply('/v1/people/${person.personRef}/medals', [
        const FakeCoreReply(200, {}),
      ])
      ..reply('/v1/people/${person.personRef}/rule', [
        const FakeCoreReply(200, {'source': 'program'}),
      ]);
    signIn(permissions);
    useProgram(null);
    when(() => bootstrap.load(force: true)).thenAnswer((_) async {});
    useFlags(groupRulesOn: true);
  }

  void useProgram(ProgramCatalog? program) {
    _program = program;
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: SpiritualNotebookBootstrapLoaded(
        cohorts: const [classCohort],
        selectedCohort: classCohort,
        program: program,
        profile: CoreProfile(
          id: 'profile-1',
          displayName: 'مينا',
          role: CoreProfileRole.self,
          features: {if (_hasQuestions) CoreFeature.ruleQuestions},
          pinProtected: false,
        ),
      ),
    );
  }

  void useQuestions() {
    _hasQuestions = true;
    useProgram(_program);
    useFlags(groupRulesOn: _areGroupRulesOn, followUpOn: _isFollowUpOn);
  }

  /// As Remote Config does under a page that is already open.
  void turnFollowUpOff() => _flags.isFollowUpTurnedOff = true;

  /// As Remote Config does under a page that is already open.
  void turnQuestionsOff() => _flags.areQuestionsTurnedOff = true;

  void useFlags({required bool groupRulesOn, bool followUpOn = true}) {
    _areGroupRulesOn = groupRulesOn;
    _isFollowUpOn = followUpOn;
    _flags = _SwitchableFlags(
      enableSpiritualNotebookSupervision: followUpOn,
      enableSpiritualNotebookGroupRules: groupRulesOn,
      enableSpiritualNotebookRuleQuestions: _hasQuestions,
    );
    initGlobalProviderContainer([
      coreQuestionsApiProvider.overrideWithValue(
        CoreQuestionsApi(http: server.httpClient),
      ),
      coreSupervisionApiProvider.overrideWithValue(
        CoreSupervisionApi(http: server.httpClient),
      ),
      coreGroupRulesApiProvider.overrideWithValue(
        CoreGroupRulesApi(http: server.httpClient),
      ),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      authBlocProvider.overrideWithValue(authBloc),
      featureFlagsRepoProvider.overrideWithValue(_flags),
    ]);
  }

  Future<KaiselRouter<AppRoute>> pumpPage(WidgetTester tester) async {
    final router = await SpiritualNotebookTestApp.pumpRoute(
      tester,
      const ServantMemberRoute(cohort: classCohort, person: person),
      disableAnimations: true,
    );
    await tester.pumpAndSettle();

    return router;
  }
}

class _SwitchableFlags extends FakeFeatureFlagsRepo {
  bool isFollowUpTurnedOff = false;
  bool areQuestionsTurnedOff = false;

  @override
  bool get enableSpiritualNotebookSupervision =>
      super.enableSpiritualNotebookSupervision && !isFollowUpTurnedOff;

  @override
  bool get enableSpiritualNotebookRuleQuestions =>
      super.enableSpiritualNotebookRuleQuestions && !areQuestionsTurnedOff;

  _SwitchableFlags({
    super.enableSpiritualNotebookSupervision,
    super.enableSpiritualNotebookGroupRules,
    super.enableSpiritualNotebookRuleQuestions,
  });
}
