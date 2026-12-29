import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/cohort_rules_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/end_group_rule_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_card.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/mock_spiritual_notebook_bootstrap_cubit.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

/// The spinner in place of a rule's menu while it is ended.
void main() {
  const cohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
    canSetRule: true,
  );
  const rulesPath = '/v1/cohorts/cohort-1/rules';
  const activeId = 'rule-active';
  const endPath = '$rulesPath/$activeId/end';
  final beforeMidnight = DateTime.utc(2026, 12, 10, 21, 59);
  final activeRule = <String, Object?>{
    'id': activeId,
    'cohort_id': 'cohort-1',
    'cohort_name': 'فصل رابعة',
    'audiences': ['members'],
    'mode': 'add',
    'starts_on': '2026-12-01',
    'ends_on': null,
    'can_edit': true,
    'reaches': 28,
    'current': {'effective_date': '2026-12-01', 'weekdays': <Object?>[]},
    'next': null,
  };

  late FakeCoreServer server;
  late DateTime now;

  setUp(() {
    now = beforeMidnight;
    server = FakeCoreServer()
      ..reply(rulesPath, [
        FakeCoreReply(200, {
          'items': [activeRule],
        }),
      ])
      ..reply(endPath, [FakeCoreReply(200, activeRule)]);
  });
  tearDown(defaultTearDown);

  void testAtClock(String description, WidgetTesterCallback body) =>
      testWidgets(
        description,
        (tester) => withClock(Clock(() => now), () => body(tester)),
      );

  Future<void> openEndDialog(
    WidgetTester tester, {
    bool questionsOn = false,
    bool hasQuestionsFeature = true,
  }) async {
    final bootstrap = MockSpiritualNotebookBootstrapCubit();
    when(() => bootstrap.state).thenReturn(
      SpiritualNotebookBootstrapLoaded(
        cohorts: const [cohort],
        selectedCohort: cohort,
        profile: CoreProfile(
          id: 'profile-1',
          displayName: 'مينا',
          role: CoreProfileRole.self,
          features: {if (hasQuestionsFeature) CoreFeature.ruleQuestions},
          pinProtected: false,
        ),
      ),
    );
    initGlobalProviderContainer([
      coreGroupRulesApiProvider.overrideWithValue(
        CoreGroupRulesApi(http: server.httpClient),
      ),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(
          enableSpiritualNotebookGroupRules: true,
          enableSpiritualNotebookRuleQuestions: questionsOn,
        ),
      ),
    ]);
    await SpiritualNotebookTestApp.pump(
      tester,
      const CohortRulesScreen(cohort: cohort),
    );
    await tester.pumpAndSettle();
    await tester.tapKey(GroupRuleCardKeys.menuFor(activeId));
    await tester.tapKey(GroupRuleCardKeys.end);
  }

  for (final succeeds in [true, false]) {
    final end = succeeds ? 'the Core answers' : 'the Core fails';

    testAtClock("the ended rule's menu turns and sends once until $end", (
      tester,
    ) async {
      final answer = Completer<FakeCoreReply>();
      server.reply(endPath, [answer.future]);
      await openEndDialog(tester);
      await tester.tapKey(EndGroupRuleDialogKeys.today);
      final card = find.byKey(GroupRuleCardKeys.selfFor(activeId));
      final size = tester.getSize(card);

      await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
      await tester.pump(const Duration(seconds: 1));

      final spinner = find.byKey(GroupRuleCardKeys.endingProgressFor(activeId));
      expect(spinner, findsOneWidget);
      expect(find.byKey(GroupRuleCardKeys.menuFor(activeId)), findsNothing);
      expect(tester.getSize(card), size);

      answer.complete(
        succeeds
            ? FakeCoreReply(200, activeRule)
            : const FakeCoreReply.offline(),
      );
      await tester.pumpAndSettle();

      expect(spinner, findsNothing);
      expect(find.byKey(GroupRuleCardKeys.menuFor(activeId)), findsOneWidget);
      expect(server.requestsTo(endPath), hasLength(1));
    });
  }
}
