import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/pump_spiritual_notebook.dart';

class MockBootstrapCubit extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

/// «قانون جديد» / «تعديل القانون» against a fake Core: the kind, «لمين؟»,
/// «+ بند», and saving after «هيوصل لـ …». The clock is fixed on 10
/// December 2026 in Cairo.
void main() {
  final noon = Clock.fixed(DateTime.utc(2026, 12, 10, 10));
  const today = CairoDay(year: 2026, month: 12, day: 10);
  const rulesPath = '/v1/cohorts/cohort-1/rules';
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
    canSetRule: true,
  );
  const service = CoreCohort(
    id: 'service-1',
    ref: 'svc:service-1',
    name: 'ابتدائي',
    kind: CoreCohortKind.service,
    deleted: false,
    canSetRule: true,
    canSetServantsRule: true,
  );
  final program = ProgramCatalog.fromJson(const {
    'items': [
      {'key': 'bible', 'type': 'count', 'target': 2, 'core': true},
      {'key': 'prayer_prime', 'type': 'check', 'target': 1, 'core': true},
    ],
  });
  final ruleJson = <String, Object?>{
    'id': 'rule-1',
    'cohort_id': 'cohort-1',
    'cohort_name': 'فصل رابعة',
    'audiences': ['members'],
    'mode': 'add',
    'starts_on': '2026-12-01',
    'ends_on': null,
    'can_edit': true,
    'reaches': 28,
    'current': {
      'effective_date': '2026-12-01',
      'weekdays': [
        {
          'weekday': 4,
          'items': [
            {'key': 'bible', 'type': 'count', 'target': 3, 'core': true},
          ],
        },
      ],
    },
    'next': null,
  };

  late FakeCoreServer server;
  late MockBootstrapCubit bootstrap;
  late List<GroupRule> saved;

  Future<void> pumpEditor(
    WidgetTester tester, {
    CoreCohort cohort = classCohort,
    GroupRule? rule,
  }) async {
    initGlobalProviderContainer([
      coreGroupRulesApiProvider.overrideWithValue(
        CoreGroupRulesApi(http: server.httpClient),
      ),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
    ]);
    await SpiritualNotebookTestApp.pump(
      tester,
      GroupRuleEditorScreen(cohort: cohort, rule: rule, onSaved: saved.add),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
  }

  Future<void> addFreeItem(WidgetTester tester, String title) async {
    await tapKey(tester, GroupRuleEditorViewKeys.addItem);
    await tapKey(
      tester,
      AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.custom),
    );
    await tester.enterText(find.byKey(CustomItemFormKeys.title), title);
    await tapKey(tester, CustomItemFormKeys.submit);
  }

  Future<void> saveAndConfirm(WidgetTester tester) async {
    await tapKey(tester, GroupRuleEditorViewKeys.save);
    await tapKey(tester, ConfirmationDialogKeys.confirmButton);
  }

  String? confirmationTitle(WidgetTester tester) =>
      tester.widget<ConfirmationDialog>(find.byType(ConfirmationDialog)).title;

  List<RuleItem> listedItems(WidgetTester tester) => [
    for (final tile in tester.widgetList<ServantRuleItemTile>(
      find.byType(ServantRuleItemTile),
    ))
      tile.offered,
  ];

  setUp(() {
    server = FakeCoreServer();
    saved = [];
    bootstrap = MockBootstrapCubit();
    when(() => bootstrap.state).thenReturn(
      SpiritualNotebookBootstrapLoaded(cohorts: const [], program: program),
    );
  });
  tearDown(defaultTearDown);

  testWidgets('«قانون كامل» lists the stage program items, on for the day', (
    tester,
  ) async {
    await withClock(noon, () => pumpEditor(tester));
    await tapKey(
      tester,
      GroupRuleEditorViewKeys.modeFor(GroupRuleMode.replace),
    );

    expect(
      tester
          .widget<SwitchListTile>(
            find.byKey(ServantRuleItemTileKeys.toggleFor('bible')),
          )
          .value,
      isTrue,
    );
  });

  testWidgets('a free item added through «+ بند» is listed by its title', (
    tester,
  ) async {
    await withClock(noon, () => pumpEditor(tester));
    await addFreeItem(tester, 'صلاة للفصل');

    expect(listedItems(tester).map((item) => item.name), ['صلاة للفصل']);
  });

  testWidgets('«لمين؟» is asked on a service', (tester) async {
    await withClock(noon, () => pumpEditor(tester, cohort: service));

    expect(
      find.byKey(GroupRuleEditorViewKeys.audienceFor(GroupAudience.servants)),
      findsOneWidget,
    );
  });

  testWidgets('«لمين؟» is not asked on a class', (tester) async {
    await withClock(noon, () => pumpEditor(tester));

    expect(
      find.byKey(GroupRuleEditorViewKeys.audienceFor(GroupAudience.servants)),
      findsNothing,
    );
  });

  testWidgets('saving with no item says so and asks nothing', (tester) async {
    await withClock(noon, () => pumpEditor(tester));
    await tapKey(tester, GroupRuleEditorViewKeys.save);

    expect(
      tester.widget<Text>(find.byKey(GroupRuleEditorScreenKeys.outcome)).data,
      GroupRuleDraftProblem.noItems.message,
    );
    expect(find.byType(ConfirmationDialog), findsNothing);
  });

  testWidgets('a new rule asks to reach the whole class before it is sent', (
    tester,
  ) async {
    await withClock(noon, () => pumpEditor(tester));
    await addFreeItem(tester, 'صلاة للفصل');
    await tapKey(tester, GroupRuleEditorViewKeys.save);

    expect(confirmationTitle(tester), 'هيوصل للفصل كله');
    expect(server.requestsTo(rulesPath), isEmpty);
  });

  testWidgets('a confirmed new rule is posted and handed back', (
    tester,
  ) async {
    server.reply(rulesPath, [FakeCoreReply(200, ruleJson)]);
    await withClock(noon, () async {
      await pumpEditor(tester);
      await addFreeItem(tester, 'صلاة للفصل');
      await saveAndConfirm(tester);
    });

    final body = server.requestsTo(rulesPath).single.data as Map;
    expect((body['mode'], body['starts_on']), ('add', today.wire));
    expect(saved.single.id, ruleJson['id']);
  });

  testWidgets('editing a rule tells how many members it reaches', (
    tester,
  ) async {
    await withClock(
      noon,
      () => pumpEditor(tester, rule: GroupRule.fromJson(ruleJson)),
    );
    await tapKey(tester, GroupRuleEditorViewKeys.save);

    expect(confirmationTitle(tester), 'هيوصل لـ ٢٨ مخدوم');
  });

  testWidgets('a confirmed edit puts a new version of the same rule', (
    tester,
  ) async {
    server.reply('$rulesPath/rule-1', [FakeCoreReply(200, ruleJson)]);
    await withClock(noon, () async {
      await pumpEditor(tester, rule: GroupRule.fromJson(ruleJson));
      await saveAndConfirm(tester);
    });

    expect(server.requestsTo('$rulesPath/rule-1').single.method, 'PUT');
  });

  testWidgets('a refused save says the feature is not there yet', (
    tester,
  ) async {
    server.reply(rulesPath, [FakeCoreReply.error(403, 'feature_disabled')]);
    await withClock(noon, () async {
      await pumpEditor(tester);
      await addFreeItem(tester, 'صلاة للفصل');
      await saveAndConfirm(tester);
    });

    expect(
      tester.widget<Text>(find.byKey(GroupRuleEditorScreenKeys.outcome)).data,
      CohortRulesScreen.featureOffMessage,
    );
    expect(saved, isEmpty);
  });

  testWidgets('saving again after a lost answer sends the same op_id', (
    tester,
  ) async {
    server.reply(rulesPath, [
      const FakeCoreReply.offline(),
      FakeCoreReply(200, ruleJson),
    ]);
    await withClock(noon, () async {
      await pumpEditor(tester);
      await addFreeItem(tester, 'صلاة للفصل');
      await saveAndConfirm(tester);
      // The lost answer's snackbar goes before «حفظ» is tapped again.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await saveAndConfirm(tester);
    });

    expect(
      server.requestsTo(rulesPath).map((r) => (r.data as Map)['op_id']).toSet(),
      hasLength(1),
    );
  });
  testWidgets('an edit turned into «قانون كامل» says it becomes their whole '
      'rule', (tester) async {
    await withClock(
      noon,
      () => pumpEditor(tester, rule: GroupRule.fromJson(ruleJson)),
    );
    await tapKey(
      tester,
      GroupRuleEditorViewKeys.modeFor(GroupRuleMode.replace),
    );
    await tapKey(tester, GroupRuleEditorViewKeys.save);

    expect(
      tester
          .widget<ConfirmationDialog>(find.byType(ConfirmationDialog))
          .explanation,
      'ده هيبقى قانونهم كله.',
    );
  });

  testWidgets('an edit turned into «زوّد بنود» asks with no line of its own, '
      'as a new rule does', (tester) async {
    await withClock(
      noon,
      () => pumpEditor(
        tester,
        rule: GroupRule.fromJson({...ruleJson, 'mode': 'replace'}),
      ),
    );
    await tapKey(tester, GroupRuleEditorViewKeys.modeFor(GroupRuleMode.add));
    await tapKey(tester, GroupRuleEditorViewKeys.save);

    expect(
      tester
          .widget<ConfirmationDialog>(find.byType(ConfirmationDialog))
          .explanation,
      isNull,
    );
  });

  testWidgets('an edit picks its first day no earlier than the rule starts', (
    tester,
  ) async {
    await withClock(
      noon,
      () => pumpEditor(
        tester,
        rule: GroupRule.fromJson({
          ...ruleJson,
          'starts_on': '2026-12-20',
          'current': const {'effective_date': '2026-12-20', 'weekdays': []},
        }),
      ),
    );
    await tapKey(tester, GroupRuleEditorViewKeys.startOtherDay);

    expect(
      tester.widget<DatePickerDialog>(find.byType(DatePickerDialog)).firstDate,
      DateTime(2026, 12, 20),
    );
  });
}
