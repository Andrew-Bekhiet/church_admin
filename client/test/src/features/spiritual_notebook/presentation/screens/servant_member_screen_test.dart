import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

class MockSpiritualNotebookBootstrapCubit
    extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

/// A cohort member's page, «الكراسة», read from the Core.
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
  const markedDay = '2026-11-25';
  // His full rule is his class's, with one reading added by the service.
  final ruleJson = {
    'source': 'program',
    'full_rule_source': {
      'kind': 'cohort',
      'cohort_id': classCohort.id,
      'cohort_name': 'رابعة',
      'rule_id': 'rule-1',
    },
    'weekdays': [
      {
        'weekday': 0,
        'items': [
          {
            'key': 'r_0000abcd',
            'type': 'count',
            'target': 1,
            'reading': {
              'book': 'ACT',
              'book_name': 'أعمال الرسل',
              'from_chapter': 1,
              'to_chapter': 28,
            },
            'source': {
              'kind': 'cohort',
              'cohort_id': 'service-1',
              'cohort_name': 'ثانوي',
              'rule_id': 'rule-2',
            },
          },
        ],
      },
    ],
  };
  late FakeCoreServer server;
  late MockAuthBloc authBloc;
  late MockSpiritualNotebookBootstrapCubit bootstrap;
  final rulePath = '/v1/people/${person.personRef}/rule';

  void useFlags({required bool groupRulesOn, bool followUpOn = true}) =>
      initGlobalProviderContainer([
        coreSupervisionApiProvider.overrideWithValue(
          CoreSupervisionApi(http: server.httpClient),
        ),
        coreGroupRulesApiProvider.overrideWithValue(
          CoreGroupRulesApi(http: server.httpClient),
        ),
        spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
        authBlocProvider.overrideWithValue(authBloc),
        featureFlagsRepoProvider.overrideWithValue(
          FakeFeatureFlagsRepo(
            enableSpiritualNotebookSupervision: followUpOn,
            enableSpiritualNotebookGroupRules: groupRulesOn,
          ),
        ),
      ]);

  Future<void> pumpPage(WidgetTester tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      const ServantMemberScreen(cohort: classCohort, person: person),
      disableAnimations: true,
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    server = FakeCoreServer()
      ..reply('/v1/people/${person.personRef}/summary', [
        FakeCoreReply(200, {'person_ref': person.personRef, 'linked': true}),
      ])
      ..reply('/v1/people/${person.personRef}/days', [
        const FakeCoreReply(200, {
          'items': [
            {'day': markedDay, 'complete': true, 'marked': true},
          ],
        }),
      ])
      ..reply('/v1/people/${person.personRef}/medals', [
        const FakeCoreReply(200, {}),
      ])
      ..reply('/v1/people/${person.personRef}/days/$markedDay', [
        const FakeCoreReply(200, {'day': markedDay, 'items': []}),
      ])
      ..reply(rulePath, [FakeCoreReply(200, ruleJson)]);
    authBloc = MockAuthBloc();
    when(() => authBloc.currentUserData).thenReturn(
      User(
        uid: 'servant-1',
        name: 'خادم',
        person: Person(id: 'servant-person-1', name: 'مينا عادل'),
        permissions: const PermissionsSet.fromSet({UserPermission.approved}),
      ),
    );
    bootstrap = MockSpiritualNotebookBootstrapCubit();
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapLoaded(
        cohorts: [classCohort],
        selectedCohort: classCohort,
      ),
    );
    useFlags(groupRulesOn: true);
  });
  tearDown(defaultTearDown);

  testWidgets('his page holds its place while it is read', (tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      const ServantMemberScreen(cohort: classCohort, person: person),
      disableAnimations: true,
    );

    expect(find.byKey(ServantMemberScreenKeys.loading), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets("a day's marks are titled with its date, left to right", (
    tester,
  ) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      const ServantMemberScreen(cohort: classCohort, person: person),
      disableAnimations: true,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ServantWeekStripDayKeys.numberFor(markedDay)));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(ServantMemberScreenKeys.dayMarksTitle))
          .data,
      'علامات يوم ${markedDay.leftToRightDate}',
    );
  });

  group("a day's marks", () {
    const freeItem = {
      'key': 'c_0a1b2c3d',
      'type': 'check',
      'target': 1,
      'value': 1,
      'title': 'زيارة مريض',
    };
    const reading = {
      'key': 'r_0000abcd',
      'type': 'count',
      'target': 1,
      'value': 0,
      'reading': {
        'book': 'ACT',
        'book_name': 'أعمال الرسل',
        'from_chapter': 3,
        'to_chapter': 3,
      },
    };
    final raised = {
      'key': 'bible',
      'type': 'count',
      'target': 9,
      'value': 4,
      'core': true,
      'own_target': 3,
      'raised_by': {
        'kind': 'cohort',
        'cohort_id': classCohort.id,
        'cohort_name': 'رابعة',
        'rule_id': 'rule-1',
      },
    };

    Future<void> openMarkedDay(WidgetTester tester) async {
      server.reply('/v1/people/${person.personRef}/days/$markedDay', [
        FakeCoreReply(200, {
          'day': markedDay,
          'items': [freeItem, reading, raised],
        }),
      ]);
      await pumpPage(tester);
      await tester.tap(
        find.byKey(ServantWeekStripDayKeys.numberFor(markedDay)),
      );
      await tester.pumpAndSettle();
    }

    String? textOf(WidgetTester tester, Key key) =>
        tester.widget<Text>(find.byKey(key)).data;

    testWidgets('a free item shows its title, not its key', (tester) async {
      await openMarkedDay(tester);

      expect(
        textOf(tester, ServantMemberScreenKeys.dayItemNameFor('c_0a1b2c3d')),
        DayItem.fromJson(freeItem).title,
      );
    });

    testWidgets("a reading shows its book and the day's chapters", (
      tester,
    ) async {
      await openMarkedDay(tester);

      expect(
        textOf(tester, ServantMemberScreenKeys.dayItemNameFor('r_0000abcd')),
        DayItem.fromJson(reading).reading?.dayInWords,
      );
    });

    testWidgets('a raised item says which rule raised it and to what', (
      tester,
    ) async {
      await openMarkedDay(tester);

      expect(
        textOf(tester, ServantMemberScreenKeys.dayItemRaisedFor('bible')),
        DayItem.fromJson(raised).raisedInWords(known: const [classCohort]),
      );
    });
  });

  testWidgets('«قانونه الروحي» says where his rule comes from, as the Core '
      'says it', (tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      const ServantMemberScreen(cohort: classCohort, person: person),
      disableAnimations: true,
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(ServantMemberRuleCardKeys.summary)).data,
      RuleView.fromJson(ruleJson).summaryInWords(known: const [classCohort]),
    );
  });

  testWidgets('«قانونه الروحي» opens his rule', (tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      const ServantMemberScreen(cohort: classCohort, person: person),
      disableAnimations: true,
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(ServantMemberRuleCardKeys.self));
    await tester.tap(find.byKey(ServantMemberRuleCardKeys.self));
    await tester.pumpAndSettle();

    expect(find.byType(ServantMemberRuleScreen), findsOneWidget);
  });

  group('with group rules off', () {
    setUp(() => useFlags(groupRulesOn: false));

    testWidgets('his page does not read his rule', (tester) async {
      await pumpPage(tester);

      expect(server.requestsTo(rulePath), isEmpty);
    });

    testWidgets('his «قانونه الروحي» does not say where his rule '
        'comes from', (tester) async {
      await pumpPage(tester);

      expect(find.byKey(ServantMemberRuleCardKeys.summary), findsNothing);
    });

    testWidgets('«قانونه الروحي» opens his rule without reading it first', (
      tester,
    ) async {
      await pumpPage(tester);
      await tester.tapKey(ServantMemberRuleCardKeys.self);

      expect(find.byType(ServantMemberRuleScreen), findsOneWidget);
    });
  });

  testWidgets('with group rules on, his page has no rule button in the app '
      'bar', (tester) async {
    await pumpPage(tester);

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(IconButton),
      ),
      findsNothing,
    );
  });

  testWidgets('with group rules on, the page of someone who has not '
      'activated the app still opens his rule', (tester) async {
    server.reply('/v1/people/${person.personRef}/summary', [
      FakeCoreReply(200, {'person_ref': person.personRef, 'linked': false}),
    ]);
    await pumpPage(tester);
    await tester.tapKey(ServantMemberRuleCardKeys.self);

    expect(find.byType(ServantMemberRuleScreen), findsOneWidget);
  });

  testWidgets('with group rules on, a page that failed to load still opens '
      'his rule', (tester) async {
    server.reply('/v1/people/${person.personRef}/summary', [
      const FakeCoreReply(500, {'error': 'internal'}),
    ]);
    await pumpPage(tester);
    await tester.tapKey(ServantMemberRuleCardKeys.self);

    expect(find.byType(ServantMemberRuleScreen), findsOneWidget);
  });
}
