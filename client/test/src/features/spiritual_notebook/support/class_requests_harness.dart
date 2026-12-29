import 'dart:async';

import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_class_tab.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_class_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_class_tabs.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_join_requests_list.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../utils.dart';
import 'class_screen_fixtures.dart';
import 'fake_core_server.dart';
import 'pump_spiritual_notebook.dart';
import 'servant_requests_fixtures.dart'
    show MockCoreSupervisionApi, ServantRequestsFixtures;

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

/// «فصلي» over the real classes of a servant who may review two classes and
/// their service, and a mocked Core.
class ClassRequestsHarness {
  static const firstClass = ServantRequestsFixtures.firstClass;
  static const secondClass = ServantRequestsFixtures.secondClass;
  static const service = ServantRequestsFixtures.service;
  static const servants = CoreCohort(
    id: 'servants-1',
    ref: 'srv:servants-1',
    name: 'خدام إعدادي',
    kind: CoreCohortKind.servants,
    deleted: false,
  );

  final MockCoreSupervisionApi supervisionApi = MockCoreSupervisionApi();
  final MockCoreNotebookApi notebookApi = MockCoreNotebookApi();

  /// Answers the classes' questions of a servant who has them.
  final FakeCoreServer questionsServer = FakeCoreServer();
  late SpiritualNotebookBootstrapCubit bootstrap;

  ClassRequestsHarness() {
    when(
      () => supervisionApi.getCohortSummary(any()),
    ).thenAnswer((_) => Completer<CohortSummary>().future);
    for (final cohort in [firstClass, secondClass, service]) {
      stubRequestsIn(cohort);
    }
    when(
      () => supervisionApi.approveLinkRequest(
        requestId: any(named: 'requestId'),
        opId: any(named: 'opId'),
        personRef: any(named: 'personRef'),
      ),
    ).thenAnswer((_) async => ServantRequestsFixtures.joinedLink);
  }

  static void registerFallbacks() {
    registerFallbackValue(<String>[]);
    registerFallbackValue(Person(id: '', name: ''));
  }

  /// His own profile, with or without the Core's questions feature.
  void stubProfile({required bool hasCoreQuestions}) =>
      when(notebookApi.getProfiles).thenAnswer(
        (_) async => [
          CoreProfile(
            id: 'profile-1',
            displayName: 'مينا',
            role: CoreProfileRole.self,
            features: {if (hasCoreQuestions) CoreFeature.ruleQuestions},
            pinProtected: false,
          ),
        ],
      );

  Future<void> close() async {
    await bootstrap.close();
    defaultTearDown();
  }

  void stubRequestsIn(
    CoreCohort cohort, {
    List<LinkRequest> linkRequests = const [],
    List<EditRequest> editRequests = const [],
  }) => ServantRequestsFixtures.stubRequestsIn(
    supervisionApi,
    cohort,
    linkRequests: linkRequests,
    editRequests: editRequests,
  );

  /// One request waits in the first class and two in the second.
  void stubWaitingRequests() {
    stubRequestsIn(
      firstClass,
      linkRequests: [ServantRequestsFixtures.joinedLink],
    );
    stubRequestsIn(
      secondClass,
      linkRequests: [ServantRequestsFixtures.pendingLink],
      editRequests: [ServantRequestsFixtures.firstEdit],
    );
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    bool followUpOn = true,
    bool isQuestionsFlagOn = false,
    bool hasCoreQuestions = false,
    List<CoreCohort> cohorts = const [firstClass, secondClass],
    CoreUserRole role = const CoreUserRole(
      isPriest: false,
      churchWide: {CoreServantPermission.view},
      byCohortRef: {},
    ),
  }) async {
    stubProfile(hasCoreQuestions: hasCoreQuestions);
    when(supervisionApi.getCohorts).thenAnswer((_) async => cohorts);
    bootstrap = SpiritualNotebookBootstrapCubit(
      notebookApi: notebookApi,
      supervisionApi: supervisionApi,
      forbiddenResponses: const Stream.empty(),
      currentRole: () => role,
    );
    ClassScreenFixtures.overrideProviders(
      bootstrap: bootstrap,
      supervisionApi: supervisionApi,
      followUpOn: followUpOn,
      isQuestionsFlagOn: isQuestionsFlagOn,
      questionsApi: CoreQuestionsApi(http: questionsServer.httpClient),
    );
    await bootstrap.load();
    bootstrap.selectCohort(cohorts.first);
    clearInteractions(supervisionApi);
    await SpiritualNotebookTestApp.pump(
      tester,
      const ServantClassScreen(),
      disableAnimations: true,
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> settle(WidgetTester tester) async {
    for (int frame = 0; frame < 8; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tapByKey(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.tap(find.byKey(key));
    await settle(tester);
  }

  Future<void> openTab(WidgetTester tester, ServantClassTab tab) =>
      tapByKey(tester, ServantClassTabsKeys.tabFor(tab));

  Future<void> pick(WidgetTester tester, CoreCohort cohort) async {
    bootstrap.selectCohort(cohort);
    await settle(tester);
  }

  String? requestsTab(WidgetTester tester) => tester
      .widget<Text>(
        find.byKey(
          ServantClassTabsKeys.labelFor(ServantClassTab.requests),
        ),
      )
      .data;

  Finder requestCard(LinkRequest request) =>
      find.byKey(ServantJoinRequestsListKeys.requestFor(request.id));
}
