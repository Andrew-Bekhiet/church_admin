import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_rule_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/day_item_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/reading_spec_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_view_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/member_day_mark_row.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/member_day_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_rule_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_week_strip_day.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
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

  void useFlags({required bool groupRulesOn}) => initGlobalProviderContainer([
    coreSupervisionApiProvider.overrideWithValue(
      CoreSupervisionApi(http: server.httpClient),
    ),
    coreGroupRulesApiProvider.overrideWithValue(
      CoreGroupRulesApi(http: server.httpClient),
    ),
    coreQuestionsApiProvider.overrideWithValue(
      CoreQuestionsApi(http: server.httpClient),
    ),
    spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
    authBlocProvider.overrideWithValue(authBloc),
    featureFlagsRepoProvider.overrideWithValue(
      FakeFeatureFlagsRepo(
        enableSpiritualNotebookSupervision: true,
        enableSpiritualNotebookGroupRules: groupRulesOn,
      ),
    ),
  ]);

  Future<void> pumpPage(WidgetTester tester) async {
    await SpiritualNotebookTestApp.pumpRoute(
      tester,
      const ServantMemberRoute(cohort: classCohort, person: person),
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

    expect(
      find.descendant(
        of: find.byKey(ServantMemberScreenKeys.loading),
        matching: find.byKey(NotebookSkeletonKeys.blockFor(0, 0)),
      ),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
  });

  testWidgets("a day's marks are titled with its day name and month", (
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
      tester.widget<Text>(find.byKey(MemberDaySheetKeys.title)).data,
      'علامات يوم الأربعاء ٢٥ نوفمبر',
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
        textOf(tester, MemberDayMarkRowKeys.nameFor('c_0a1b2c3d')),
        DayItem.fromJson(freeItem).title,
      );
    });

    testWidgets("a reading shows its book and the day's chapters", (
      tester,
    ) async {
      await openMarkedDay(tester);

      expect(
        textOf(tester, MemberDayMarkRowKeys.nameFor('r_0000abcd')),
        DayItem.fromJson(reading).reading?.dayIn(t),
      );
    });

    testWidgets('a raised item says which rule raised it and to what', (
      tester,
    ) async {
      await openMarkedDay(tester);

      expect(
        textOf(tester, MemberDayMarkRowKeys.raisedFor('bible')),
        DayItem.fromJson(raised).raisedIn(t, known: const [classCohort]),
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
      RuleView.fromJson(ruleJson).summaryIn(t, known: const [classCohort]),
    );
  });

  testWidgets('«قانونه الروحي» opens his rule', (tester) async {
    await SpiritualNotebookTestApp.pumpRoute(
      tester,
      const ServantMemberRoute(cohort: classCohort, person: person),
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
