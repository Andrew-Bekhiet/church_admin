import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/pump_spiritual_notebook.dart';

class MockSpiritualNotebookBootstrapCubit
    extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

/// A member's rule and level: the days they start from read left to right,
/// in a right-to-left line.
void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const person = ResolvedPersonInfo(
    personRef: 'person-1',
    displayName: 'ماركو مينا',
  );
  const effectiveDate = '2026-11-21';
  const upcomingDate = '2026-12-14';
  const levelSince = '2026-12-09';
  const rule = RuleView(
    source: RuleSource.personal,
    setByKind: 'servant',
    effectiveDate: effectiveDate,
    weekdays: [],
    offeredItems: [],
    upcoming: RuleView(
      source: RuleSource.personal,
      setByKind: 'servant',
      effectiveDate: upcomingDate,
      weekdays: [],
      offeredItems: [],
    ),
  );

  const classSource = ItemSource(
    kind: RuleSource.cohort,
    cohortId: 'cohort-1',
    cohortName: 'رابعة',
    ruleId: 'rule-1',
    setByName: 'بيشوي سمير',
  );
  const ownPrayer = RuleItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    core: true,
    source: ItemSource(kind: RuleSource.personal),
  );
  const classReading = RuleItem(
    key: 'r_0000abcd',
    type: CoreItemType.count,
    target: 1,
    core: false,
    reading: ReadingSpec(
      book: 'ACT',
      bookName: 'أعمال الرسل',
      fromChapter: 1,
      toChapter: 28,
    ),
    source: classSource,
  );
  // His own rule with a reading his class adds on top.
  const mixedRule = RuleView(
    source: RuleSource.personal,
    setByKind: 'account',
    effectiveDate: effectiveDate,
    fullRuleSource: ItemSource(kind: RuleSource.personal),
    offeredItems: [ownPrayer],
    weekdays: [
      RuleWeekday(weekday: 0, items: [ownPrayer, classReading]),
    ],
  );

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  tearDown(defaultTearDown);

  group('ServantMemberRuleView', () {
    testWidgets('the rule says from which day it applies, left to right', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberRuleView(
          state: ServantMemberRuleLoaded(rule: rule, canSetRule: false),
        ),
      );

      expect(
        textOf(tester, ServantMemberRuleScreenKeys.ruleSince),
        'من يوم: ${effectiveDate.leftToRightDate}',
      );
    });

    testWidgets('the next rule says from which day it starts, left to right', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberRuleView(
          state: ServantMemberRuleLoaded(rule: rule, canSetRule: false),
        ),
      );

      expect(
        textOf(tester, ServantMemberRuleScreenKeys.upcomingRuleStart),
        'قانون جديد يبدأ من ${upcomingDate.leftToRightDate}',
      );
    });
  });

  group('ServantMemberRuleView sources', () {
    testWidgets('an item his class adds says where it comes from and who set '
        'it', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberRuleView(
          state: ServantMemberRuleLoaded(rule: mixedRule, canSetRule: false),
          knownCohorts: [classCohort],
        ),
      );

      expect(
        textOf(tester, ServantRuleItemRowKeys.sourceFor(classReading.key)),
        classSource.inWords(known: const [classCohort]),
      );
    });

    testWidgets('an item of his own rule names no source of its own', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberRuleView(
          state: ServantMemberRuleLoaded(rule: mixedRule, canSetRule: false),
          knownCohorts: [classCohort],
        ),
      );

      expect(
        find.byKey(ServantRuleItemRowKeys.sourceFor(ownPrayer.key)),
        findsNothing,
      );
    });

    testWidgets('beside the editor, what his class adds shows apart with '
        'where it comes from', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberRuleView(
          state: ServantMemberRuleLoaded(rule: mixedRule, canSetRule: true),
          knownCohorts: [classCohort],
        ),
      );

      expect(
        tester
            .widget<Text>(
              find.descendant(
                of: find.byKey(ServantMemberRuleScreenKeys.groupItems),
                matching: find.byKey(
                  ServantRuleItemRowKeys.sourceFor(classReading.key),
                ),
              ),
            )
            .data,
        classSource.inWords(known: const [classCohort]),
      );
    });

    testWidgets('the rule says where his full rule comes from', (
      tester,
    ) async {
      const classRule = RuleView(
        source: RuleSource.program,
        setByKind: 'program',
        fullRuleSource: classSource,
        offeredItems: [],
        weekdays: [],
      );

      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberRuleView(
          state: ServantMemberRuleLoaded(rule: classRule, canSetRule: false),
          knownCohorts: [classCohort],
        ),
      );

      expect(
        textOf(tester, ServantMemberRuleScreenKeys.ruleSource),
        classSource.origin(known: const [classCohort]),
      );
    });
  });

  group('ServantMemberRuleView editor', () {
    List<String> keysOnOf(WidgetTester tester) => [
      for (final tile in tester.widgetList<ServantRuleItemTile>(
        find.byType(ServantRuleItemTile),
      ))
        if (tile.selected case final selected?) selected.key,
    ];

    Future<void> pumpView(WidgetTester tester, RuleView rule) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantMemberRuleView(
          state: ServantMemberRuleLoaded(rule: rule, canSetRule: true),
          knownCohorts: const [classCohort],
        ),
      );
    }

    const classRule = RuleView(
      source: RuleSource.program,
      setByKind: 'program',
      fullRuleSource: classSource,
      offeredItems: [ownPrayer],
      weekdays: [
        RuleWeekday(weekday: 0, items: [classReading]),
      ],
    );
    const programRule = RuleView(
      source: RuleSource.program,
      setByKind: 'program',
      fullRuleSource: ItemSource(kind: RuleSource.program),
      offeredItems: [ownPrayer],
      weekdays: [
        RuleWeekday(weekday: 0, items: [ownPrayer]),
      ],
    );

    testWidgets("with his class's full rule, his editor starts from the "
        "program's items", (tester) async {
      await pumpView(tester, classRule);

      expect(keysOnOf(tester), [ownPrayer.key]);
    });

    testWidgets("with his class's full rule, the editor says his own rule "
        'would take over', (tester) async {
      await pumpView(tester, classRule);

      expect(
        textOf(tester, ServantMemberRuleScreenKeys.ownRuleTakesOver),
        classRule.ownRuleTakesOverInWords(known: const [classCohort]),
      );
    });

    testWidgets("with the default rule, his editor starts from the program's "
        'items', (tester) async {
      await pumpView(tester, programRule);

      expect(keysOnOf(tester), [ownPrayer.key]);
    });

    testWidgets('with the default rule, the editor warns of nothing', (
      tester,
    ) async {
      await pumpView(tester, programRule);

      expect(
        find.byKey(ServantMemberRuleScreenKeys.ownRuleTakesOver),
        findsNothing,
      );
    });
  });

  group('ServantMemberRuleScreen', () {
    testWidgets('a saved level says from which day it starts, left to right', (
      tester,
    ) async {
      final server = FakeCoreServer()
        ..reply('/v1/people/${person.personRef}/rule', [
          const FakeCoreReply(200, {
            'source': 'personal',
            'effective_date': effectiveDate,
          }),
        ])
        ..reply('/v1/people/${person.personRef}/level', [
          const FakeCoreReply(200, {
            'level': 1,
            'part': 1,
            'level_since': levelSince,
          }),
        ]);
      final authBloc = MockAuthBloc();
      when(() => authBloc.currentUserData).thenReturn(
        User(
          uid: 'servant-1',
          name: 'خادم',
          person: Person(id: 'servant-person-1', name: 'مينا عادل'),
          permissions: const PermissionsSet.fromSet({
            UserPermission.approved,
            UserPermission.readAllData,
            UserPermission.writeAllData,
          }),
        ),
      );
      final bootstrap = MockSpiritualNotebookBootstrapCubit();
      whenListen(
        bootstrap,
        const Stream<SpiritualNotebookBootstrapState>.empty(),
        initialState: const SpiritualNotebookBootstrapLoaded(
          cohorts: [classCohort],
          selectedCohort: classCohort,
        ),
      );
      initGlobalProviderContainer([
        coreSupervisionApiProvider.overrideWithValue(
          CoreSupervisionApi(
            http: CoreHttpClient(
              dio: Dio()..httpClientAdapter = server,
              config: CoreApiConfig(baseUri: FakeCoreServer.baseUri),
            ),
          ),
        ),
        authBlocProvider.overrideWithValue(authBloc),
        spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
        featureFlagsRepoProvider.overrideWithValue(
          FakeFeatureFlagsRepo(enableSpiritualNotebookSupervision: true),
        ),
      ]);

      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberRuleScreen(
          person: person,
          cohort: classCohort,
          level: 1,
          part: 1,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ServantMemberRuleScreenKeys.levelButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ServantLevelDialogKeys.saveButton));
      await tester.pumpAndSettle();

      expect(
        textOf(tester, ServantMemberRuleScreenKeys.outcome),
        'تم تحديث المستوى ويبدأ من ${levelSince.leftToRightDate}',
      );
    });

    testWidgets('saving his rule keeps out what his class adds on top', (
      tester,
    ) async {
      final server = FakeCoreServer()
        ..reply('/v1/people/${person.personRef}/rule', [
          FakeCoreReply(200, {
            'source': 'personal',
            'effective_date': effectiveDate,
            'full_rule_source': {'kind': 'personal'},
            'offered_items': [
              {'key': ownPrayer.key, 'type': 'check', 'target': 1},
            ],
            'weekdays': [
              {
                'weekday': 0,
                'items': [
                  {
                    'key': ownPrayer.key,
                    'type': 'check',
                    'target': 1,
                    'source': {'kind': 'personal'},
                  },
                  {
                    'key': classReading.key,
                    'type': 'count',
                    'target': 1,
                    'reading': {
                      'book': 'ACT',
                      'from_chapter': 1,
                      'to_chapter': 28,
                      'start_date': effectiveDate,
                    },
                    'source': {
                      'kind': 'cohort',
                      'cohort_id': classCohort.id,
                      'cohort_name': 'رابعة',
                      'rule_id': 'rule-1',
                    },
                  },
                ],
              },
            ],
          }),
        ]);
      final authBloc = MockAuthBloc();
      when(() => authBloc.currentUserData).thenReturn(
        User(
          uid: 'servant-1',
          name: 'خادم',
          person: Person(id: 'servant-person-1', name: 'مينا عادل'),
          permissions: const PermissionsSet.fromSet({
            UserPermission.approved,
            UserPermission.readAllData,
            UserPermission.writeAllData,
          }),
        ),
      );
      final bootstrap = MockSpiritualNotebookBootstrapCubit();
      whenListen(
        bootstrap,
        const Stream<SpiritualNotebookBootstrapState>.empty(),
        initialState: const SpiritualNotebookBootstrapLoaded(
          cohorts: [classCohort],
          selectedCohort: classCohort,
        ),
      );
      initGlobalProviderContainer([
        coreSupervisionApiProvider.overrideWithValue(
          CoreSupervisionApi(
            http: CoreHttpClient(
              dio: Dio()..httpClientAdapter = server,
              config: CoreApiConfig(baseUri: FakeCoreServer.baseUri),
            ),
          ),
        ),
        authBlocProvider.overrideWithValue(authBloc),
        spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
        featureFlagsRepoProvider.overrideWithValue(
          FakeFeatureFlagsRepo(enableSpiritualNotebookSupervision: true),
        ),
      ]);
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberRuleScreen(person: person, cohort: classCohort),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(ServantRuleEditorKeys.saveButton));
      await tester.tap(find.byKey(ServantRuleEditorKeys.saveButton));
      await tester.pumpAndSettle();

      final sent = server
          .requestsTo('/v1/people/${person.personRef}/rule')
          .where((request) => request.method == 'PUT')
          .single
          .data;
      expect(
        [
          if (sent case {'weekdays': final List<Object?> days})
            for (final day in days)
              if (day case {'items': final List<Object?> items})
                for (final item in items)
                  if (item case {'key': final Object key}) key,
        ],
        [ownPrayer.key],
      );
    });
  });
  group('ServantMemberRuleScreen «+ بند»', () {
    final rulePath = '/v1/people/${person.personRef}/rule';
    late FakeCoreServer server;

    Future<void> pumpScreen(
      WidgetTester tester, {
      required bool groupRulesOn,
    }) async {
      final authBloc = MockAuthBloc();
      when(() => authBloc.currentUserData).thenReturn(
        User(
          uid: 'servant-1',
          name: 'خادم',
          person: Person(id: 'servant-person-1', name: 'مينا عادل'),
          permissions: const PermissionsSet.fromSet({
            UserPermission.approved,
            UserPermission.readAllData,
            UserPermission.writeAllData,
          }),
        ),
      );
      final bootstrap = MockSpiritualNotebookBootstrapCubit();
      whenListen(
        bootstrap,
        const Stream<SpiritualNotebookBootstrapState>.empty(),
        initialState: const SpiritualNotebookBootstrapLoaded(
          cohorts: [classCohort],
          selectedCohort: classCohort,
        ),
      );
      initGlobalProviderContainer([
        coreSupervisionApiProvider.overrideWithValue(
          CoreSupervisionApi(
            http: CoreHttpClient(
              dio: Dio()..httpClientAdapter = server,
              config: CoreApiConfig(baseUri: FakeCoreServer.baseUri),
            ),
          ),
        ),
        authBlocProvider.overrideWithValue(authBloc),
        spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
        featureFlagsRepoProvider.overrideWithValue(
          FakeFeatureFlagsRepo(
            enableSpiritualNotebookSupervision: true,
            enableSpiritualNotebookGroupRules: groupRulesOn,
          ),
        ),
      ]);
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberRuleScreen(person: person, cohort: classCohort),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tapKey(WidgetTester tester, Key key) async {
      await tester.ensureVisible(find.byKey(key));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
    }

    setUp(() {
      server = FakeCoreServer()
        ..reply(rulePath, [
          FakeCoreReply(200, {
            'source': 'personal',
            'effective_date': effectiveDate,
            'full_rule_source': {'kind': 'personal'},
            'offered_items': [
              {'key': ownPrayer.key, 'type': 'check', 'target': 1},
            ],
            'weekdays': [
              for (int day = 0; day < 7; day++)
                {
                  'weekday': day,
                  'items': [
                    {'key': ownPrayer.key, 'type': 'check', 'target': 1},
                  ],
                },
            ],
          }),
        ]);
    });

    testWidgets('a free item added with «+ بند» is sent on every day of his '
        'rule', (tester) async {
      const title = 'زيارة';
      await pumpScreen(tester, groupRulesOn: true);
      await tapKey(tester, ServantRuleEditorKeys.addItem);
      await tapKey(
        tester,
        AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.custom),
      );
      await tester.enterText(find.byKey(CustomItemFormKeys.title), title);
      await tapKey(tester, CustomItemFormKeys.submit);
      await tapKey(tester, ServantRuleEditorKeys.saveButton);

      final sent = server
          .requestsTo(rulePath)
          .where((request) => request.method == 'PUT')
          .single
          .data;
      expect(
        [
          if (sent case {'weekdays': final List<Object?> days})
            for (final day in days)
              if (day case {'items': final List<Object?> items})
                for (final item in items)
                  if (item case {'custom': {'title': final Object title}})
                    title,
        ],
        List.filled(7, title),
      );
    });

    testWidgets('with group rules off his editor offers no «+ بند»', (
      tester,
    ) async {
      await pumpScreen(tester, groupRulesOn: false);

      expect(find.byKey(ServantRuleEditorKeys.addItem), findsNothing);
    });
  });
}
