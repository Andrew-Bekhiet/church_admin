import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/cohort_rules_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/cohort_rules_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_editor_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_tags.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_question_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../test_provider_scope.dart';
import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/tap_key.dart';

void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    parentRef: 'svc:service-1',
    deleted: false,
    canSetRule: true,
  );
  const rulesPath = '/v1/cohorts/cohort-1/rules';
  const keys = [
    'c_0000aaaa',
    'r_0000abcd',
    'jesus_prayer',
    'prayer_prime',
    'prayer_terce',
    'prayer_vespers',
    'q_00000001',
  ];
  const items = [
    {
      'key': 'c_0000aaaa',
      'target': 1,
      'custom': {'title': 'صلاة قبل الأكل', 'type': 'check'},
      'title': 'صلاة قبل الأكل',
    },
    {
      'key': 'r_0000abcd',
      'target': 1,
      'type': 'count',
      'reading': {
        'book': 'ACT',
        'book_name': 'أعمال الرسل',
        'from_chapter': 1,
        'to_chapter': 28,
      },
    },
    {'key': 'jesus_prayer', 'target': 50, 'type': 'count'},
    {'key': 'prayer_prime', 'target': 1},
    {'key': 'prayer_terce', 'target': 1},
    {'key': 'q_00000001', 'target': 1, 'title': 'إيه أكتر آية عجبتك؟'},
  ];

  Map<String, Object?> ruleJson({
    required String id,
    String cohortId = 'cohort-1',
    String cohortName = 'فصل رابعة',
    String? endsOn,
    bool canEdit = true,
  }) => {
    'id': id,
    'cohort_id': cohortId,
    'cohort_name': cohortName,
    'audiences': ['members'],
    'mode': 'add',
    'starts_on': '2020-01-01',
    'ends_on': endsOn,
    'can_edit': canEdit,
    'reaches': 28,
    'current': {
      'effective_date': '2020-01-01',
      'weekdays': [
        {'weekday': 0, 'items': items},
        {
          'weekday': 3,
          'items': [
            items.last,
            {'key': 'prayer_vespers', 'target': 1},
          ],
        },
      ],
    },
    'next': null,
  };

  final ownRule = ruleJson(id: 'rule-own');
  final serviceRule = ruleJson(
    id: 'rule-service',
    cohortId: 'service-1',
    cohortName: 'ابتدائي',
    canEdit: false,
  );
  final endedRule = ruleJson(id: 'rule-ended', endsOn: '2021-01-01');

  late FakeCoreServer server;

  Future<void> pumpRules(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(400, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    initGlobalProviderContainer([
      coreGroupRulesApiProvider.overrideWithValue(
        CoreGroupRulesApi(http: server.httpClient),
      ),
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(enableSpiritualNotebookGroupRules: true),
      ),
    ]);
    final router = KaiselRouterConfig<AppRoute>(
      initial: const CohortRulesRoute(cohort: classCohort),
      builder: (context, route) => route.build(context),
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      TestProviderScope(
        child: TranslationProvider(
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            supportedLocales: const [Locale('ar', 'EG')],
            locale: const Locale('ar', 'EG'),
            theme: ThemeData(
              extensions: [
                SpiritualNotebookColors.forBrightness(Brightness.light),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    server = FakeCoreServer()
      ..reply(rulesPath, [
        FakeCoreReply(200, {
          'items': [ownRule, serviceRule],
        }),
        FakeCoreReply(200, {
          'items': [ownRule, serviceRule, endedRule],
        }),
      ]);
  });
  tearDown(defaultTearDown);

  Future<void> openServiceRule(WidgetTester tester) async {
    await pumpRules(tester);
    await tester.tapKey(GroupRuleCardKeys.titleFor('rule-service'));
  }

  void expectEveryItemShown() {
    for (final key in keys) {
      expect(
        find.byKey(
          key.startsWith('q_')
              ? RuleQuestionCardKeys.selfFor(key)
              : RuleEntryTileKeys.tileFor(key),
        ),
        findsOneWidget,
        reason: key,
      );
    }
  }

  testWidgets("a service's rule seen from a class opens with every item", (
    tester,
  ) async {
    await openServiceRule(tester);

    expectEveryItemShown();
  });

  testWidgets('an open rule says what a reading asks', (tester) async {
    await openServiceRule(tester);

    expect(
      tester
          .widget<Text>(
            find.byKey(RuleEntryTileKeys.readingFor('r_0000abcd')),
          )
          .data,
      'من إصحاح ١ لحد ٢٨، إصحاح في اليوم',
    );
  });

  testWidgets('an open rule offers nothing to change', (tester) async {
    final semantics = tester.ensureSemantics();
    await openServiceRule(tester);

    expect(find.byKey(GroupRuleCardKeys.menuFor('rule-service')), findsNothing);
    expect(find.byKey(RuleSaveBarKeys.save), findsNothing);
    expect(find.byKey(GroupRuleEditorViewKeys.addItem), findsNothing);
    expect(
      tester.getSemantics(
        find.byKey(RuleEntryTileKeys.tileFor('jesus_prayer')),
      ),
      isSemantics(hasTapAction: false),
    );
    semantics.dispose();
  });

  testWidgets('an open rule says which it is, as its card does', (
    tester,
  ) async {
    await openServiceRule(tester);

    expect(
      tester
          .widget<Text>(
            find.byKey(GroupRuleCardKeys.titleFor('rule-service')),
          )
          .data,
      'قانون ابتدائي',
    );
    expect(
      find.byKey(GroupRuleTagsKeys.inheritedFor('rule-service')),
      findsOneWidget,
    );
  });

  testWidgets('an ended rule opens with every item', (tester) async {
    await pumpRules(tester);
    await tester.tapKey(CohortRulesViewKeys.endedFold);

    await tester.tapKey(GroupRuleCardKeys.titleFor('rule-ended'));

    expectEveryItemShown();
  });

  testWidgets('an ended rule has no menu in the list', (tester) async {
    await pumpRules(tester);

    await tester.tapKey(CohortRulesViewKeys.endedFold);

    expect(find.byKey(GroupRuleCardKeys.selfFor('rule-ended')), findsOneWidget);
    expect(find.byKey(GroupRuleCardKeys.menuFor('rule-ended')), findsNothing);
  });

  testWidgets('a rule he can edit does not open', (tester) async {
    await pumpRules(tester);

    await tester.tapKey(GroupRuleCardKeys.titleFor('rule-own'));

    expect(find.byKey(GroupRuleScreenKeys.content), findsNothing);
  });

  testWidgets('a second tap opens the rule once', (tester) async {
    await pumpRules(tester);
    final card = find.byKey(GroupRuleCardKeys.titleFor('rule-service'));

    await tester.tap(card);
    await tester.tap(card, warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byKey(GroupRuleScreenKeys.content), findsNothing);
    expect(find.byKey(CohortRulesScreenKeys.content), findsOneWidget);
  });

  testWidgets('a rule opens again after it was closed', (tester) async {
    await openServiceRule(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tapKey(GroupRuleCardKeys.titleFor('rule-service'));

    expect(find.byKey(GroupRuleScreenKeys.content), findsOneWidget);
  });
}
