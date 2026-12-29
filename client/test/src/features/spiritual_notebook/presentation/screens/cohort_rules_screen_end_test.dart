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
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/cohort_rules_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/end_group_rule_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_card.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/mock_spiritual_notebook_bootstrap_cubit.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

/// Ending a rule from the list: the day, then the question about it.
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
  const dayChanged = 'اليوم اتغيّر، راجع وأكّد تاني.';
  final beforeMidnight = DateTime.utc(2026, 12, 10, 21, 59);
  final afterMidnight = DateTime.utc(2026, 12, 10, 22, 1);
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

  Future<void> pickInCalendar(WidgetTester tester, DateTime day) async {
    await tester.tapKey(EndGroupRuleDialogKeys.otherDay);
    Navigator.of(tester.element(find.byType(DatePickerDialog))).pop(day);
    await tester.pumpAndSettle();
  }

  Future<void> confirm(WidgetTester tester) =>
      tester.tapKey(ConfirmationDialogKeys.confirmButton);

  String? question(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(ConfirmationDialogKeys.explanation)).data;

  List<Object?> sentDays() => [
    for (final request in server.requestsTo(endPath))
      (request.data as Map)['ends_on'],
  ];

  testAtClock('with the questions flag on, the question says the answers '
      'stay', (tester) async {
    await openEndDialog(tester, questionsOn: true);

    await tester.tapKey(EndGroupRuleDialogKeys.today);

    expect(
      question(tester),
      endsWith('الأيام اللي فاتت والإجابات بتفضل زي ما هي.'),
    );
  });

  testAtClock('with the questions feature off for him, the question says '
      'nothing of answers', (tester) async {
    await openEndDialog(
      tester,
      questionsOn: true,
      hasQuestionsFeature: false,
    );

    await tester.tapKey(EndGroupRuleDialogKeys.today);

    expect(question(tester), isNot(contains('والإجابات')));
  });

  testAtClock('ending a rule today asks first and says when it stops', (
    tester,
  ) async {
    await openEndDialog(tester);

    await tester.tapKey(EndGroupRuleDialogKeys.today);

    expect(
      question(tester),
      contains('\nالقانون هيخلص النهارده بالليل، ومش هيوصل لحد من بكرة.'),
    );
    expect(sentDays(), isEmpty);
  });

  testAtClock('ending a rule today sends today as its last day', (
    tester,
  ) async {
    now = DateTime.utc(2026, 12, 10, 10);
    await openEndDialog(tester);

    await tester.tapKey(EndGroupRuleDialogKeys.today);
    await confirm(tester);

    expect(
      server.requestsTo(endPath).single.data,
      containsPair('ends_on', '2026-12-10'),
    );
  });

  testAtClock('a day picked in the calendar is asked about, then sent', (
    tester,
  ) async {
    await openEndDialog(tester);
    await pickInCalendar(tester, DateTime(2026, 12, 15));
    final beforeConfirm = sentDays();

    await confirm(tester);

    expect(beforeConfirm, isEmpty);
    expect(sentDays(), ['2026-12-15']);
  });

  testAtClock('«إلغاء» on the question ends nothing', (tester) async {
    await openEndDialog(tester);
    await tester.tapKey(EndGroupRuleDialogKeys.today);

    await tester.tapKey(ConfirmationDialogKeys.cancelButton);

    expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsNothing);
    expect(sentDays(), isEmpty);
  });

  testAtClock('an end after midnight, from a list read before it, sends the '
      'new day', (tester) async {
    await openEndDialog(tester);
    now = afterMidnight;

    await tester.tapKey(EndGroupRuleDialogKeys.today);
    await confirm(tester);

    expect(sentDays(), ['2026-12-11']);
  });

  testAtClock('a confirm after midnight asks again, says why, then sends the '
      'new day', (tester) async {
    await openEndDialog(tester);
    await tester.tapKey(EndGroupRuleDialogKeys.today);
    final first = question(tester);
    now = afterMidnight;

    await confirm(tester);
    final beforeSecondConfirm = sentDays();
    final second = question(tester);
    await confirm(tester);

    expect(first, isNot(contains(dayChanged)));
    expect(second, contains(dayChanged));
    expect(beforeSecondConfirm, isEmpty);
    expect(sentDays(), ['2026-12-11']);
  });

  testAtClock('a picked day that midnight made today is said to be today', (
    tester,
  ) async {
    await openEndDialog(tester);
    await pickInCalendar(tester, DateTime(2026, 12, 11));
    now = afterMidnight;

    await confirm(tester);

    expect(
      question(tester),
      contains('$dayChanged\nالقانون هيخلص النهارده بالليل'),
    );
    expect(sentDays(), isEmpty);
  });

  testAtClock('a rule that midnight ended is not ended on a later day', (
    tester,
  ) async {
    server.reply(rulesPath, [
      FakeCoreReply(200, {
        'items': [
          {...activeRule, 'ends_on': '2026-12-10'},
        ],
      }),
    ]);
    await openEndDialog(tester);
    now = afterMidnight;

    await tester.tapKey(EndGroupRuleDialogKeys.today);

    expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsNothing);
    expect(find.byKey(CohortRulesScreenKeys.outcome), findsOneWidget);
    expect(sentDays(), isEmpty);
  });

  testAtClock('the question says whom the rule reaches and of what kind', (
    tester,
  ) async {
    await openEndDialog(tester);

    await tester.tapKey(EndGroupRuleDialogKeys.today);

    expect(
      question(tester),
      startsWith(
        '${GroupRuleMode.add.label}، ${GroupAudience.members.label}\n',
      ),
    );
  });

  testAtClock('an end the Core refuses as off says the feature is not there '
      'yet', (tester) async {
    server.reply(endPath, [FakeCoreReply.error(403, 'feature_disabled')]);
    await openEndDialog(tester);

    await tester.tapKey(EndGroupRuleDialogKeys.today);
    await confirm(tester);

    expect(
      tester.widget<Text>(find.byKey(CohortRulesScreenKeys.outcome)).data,
      CohortRulesScreen.featureOffMessage,
    );
  });

  testAtClock('a second activation of the confirmation sends one end', (
    tester,
  ) async {
    await openEndDialog(tester);
    await tester.tapKey(EndGroupRuleDialogKeys.today);
    final yes = tester
        .widget<FilledButton>(find.byKey(ConfirmationDialogKeys.confirmButton))
        .onPressed;

    yes?.call();
    yes?.call();
    await tester.pumpAndSettle();

    expect(sentDays(), ['2026-12-10']);
    expect(find.byKey(CohortRulesScreenKeys.content), findsOneWidget);
  });

  testAtClock('a second activation of «إنهاء» opens one dialog', (
    tester,
  ) async {
    await openEndDialog(tester);
    await tester.tapKey(EndGroupRuleDialogKeys.cancel);
    final end = tester
        .widget<GroupRuleCard>(
          find.ancestor(
            of: find.byKey(GroupRuleCardKeys.selfFor(activeId)),
            matching: find.byType(GroupRuleCard),
          ),
        )
        .onEnd;

    end?.call();
    end?.call();
    await tester.pumpAndSettle();

    expect(find.byKey(EndGroupRuleDialogKeys.otherDay), findsOneWidget);
  });

  testAtClock('the question scrolls on a narrow phone with large text', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 480)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openEndDialog(tester);
    await tester.tapKey(EndGroupRuleDialogKeys.today);

    await confirm(tester);

    expect(tester.takeException(), isNull);
    expect(sentDays(), ['2026-12-10']);
  });
}
