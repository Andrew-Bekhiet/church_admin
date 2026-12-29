import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_status.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/cohort_rules_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/cohort_rules_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_tags.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/spiritual_notebook_tag.dart';
import 'package:collection/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

/// «قانون <الفصل>»: a class's rules in «شغال دلوقتي», «جاي» and «خلص». Rule
/// dates sit years away from any test run.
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
  const activeId = 'rule-active';
  const upcomingId = 'rule-upcoming';
  const endedId = 'rule-ended';
  const serviceRuleId = 'rule-service';
  const serviceName = 'ابتدائي';
  const setByName = 'أستاذ مينا';

  Map<String, Object?> ruleJson({
    required String id,
    required String startsOn,
    String? endsOn,
    String cohortId = 'cohort-1',
    String cohortName = 'فصل رابعة',
    bool canEdit = true,
  }) => {
    'id': id,
    'cohort_id': cohortId,
    'cohort_name': cohortName,
    'audiences': ['members'],
    'mode': 'add',
    'starts_on': startsOn,
    'ends_on': endsOn,
    'can_edit': canEdit,
    'set_by_name': setByName,
    'reaches': 28,
    'current': {
      'effective_date': startsOn,
      'weekdays': [
        for (final weekday in [0, 3])
          {
            'weekday': weekday,
            'items': [
              {
                'key': 'r_0000abcd',
                'target': 1,
                'reading': {
                  'book': 'ACT',
                  'book_name': 'أعمال الرسل',
                  'from_chapter': 1,
                  'to_chapter': 28,
                  'start_date': startsOn,
                },
              },
            ],
          },
      ],
    },
    'next': null,
  };

  final activeRule = ruleJson(id: activeId, startsOn: '2020-01-01');
  final upcomingRule = ruleJson(id: upcomingId, startsOn: '2099-01-01');
  final endedRule = ruleJson(
    id: endedId,
    startsOn: '2020-01-01',
    endsOn: '2021-01-01',
  );
  final serviceRule = ruleJson(
    id: serviceRuleId,
    startsOn: '2020-01-01',
    cohortId: 'service-1',
    cohortName: serviceName,
    canEdit: false,
  );

  late FakeCoreServer server;

  Future<void> pumpRules(
    WidgetTester tester, {
    CoreCohort cohort = classCohort,
    Future<void> Function(List<RuleItem>? offered)? onCreate,
    Future<void> Function(GroupRule rule, List<RuleItem>? offered)? onEdit,
    bool disableAnimations = false,
  }) async {
    initGlobalProviderContainer([
      coreGroupRulesApiProvider.overrideWithValue(
        CoreGroupRulesApi(http: server.httpClient),
      ),
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(enableSpiritualNotebookGroupRules: true),
      ),
    ]);
    await SpiritualNotebookTestApp.pump(
      tester,
      CohortRulesScreen(cohort: cohort, onCreate: onCreate, onEdit: onEdit),
      disableAnimations: disableAnimations,
    );
    await tester.pumpAndSettle();
  }

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  String? tagOf(WidgetTester tester, Key key) => tester
      .widget<Text>(
        find.descendant(
          of: find.byKey(key),
          matching: find.byKey(SpiritualNotebookTagKeys.label),
        ),
      )
      .data;

  setUp(() {
    server = FakeCoreServer()
      ..reply(rulesPath, [
        FakeCoreReply(200, {
          'items': [activeRule, upcomingRule],
        }),
      ]);
  });
  tearDown(defaultTearDown);

  testWidgets('the rules hold their place while they are read', (
    tester,
  ) async {
    server.reply(rulesPath, [Completer<FakeCoreReply>().future]);

    await pumpRules(tester, disableAnimations: true);

    expect(
      find.descendant(
        of: find.byKey(CohortRulesScreenKeys.loading),
        matching: find.byKey(NotebookSkeletonKeys.blockFor(0, 0)),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a coming rule shows under «جاي», below the running ones', (
    tester,
  ) async {
    await pumpRules(tester);

    final tops = [
      for (final key in [
        CohortRulesViewKeys.sectionFor(GroupRuleStatus.active),
        GroupRuleCardKeys.selfFor(activeId),
        CohortRulesViewKeys.sectionFor(GroupRuleStatus.upcoming),
        GroupRuleCardKeys.selfFor(upcomingId),
      ])
        tester.getTopLeft(find.byKey(key)).dy,
    ];
    expect(tops, orderedEquals(tops.sorted((a, b) => a.compareTo(b))));
  });

  testWidgets('a card says who set the rule', (tester) async {
    await pumpRules(tester);

    expect(
      textOf(tester, GroupRuleCardKeys.setByFor(activeId)),
      'اللي حطّه $setByName',
    );
  });

  testWidgets('a rule of the service above says where it comes from', (
    tester,
  ) async {
    server.reply(rulesPath, [
      FakeCoreReply(200, {
        'items': [serviceRule],
      }),
    ]);
    await pumpRules(tester);

    expect(
      tagOf(tester, GroupRuleTagsKeys.inheritedFor(serviceRuleId)),
      'من خدمة $serviceName',
    );
  });

  testWidgets('a rule of a service the Core does not name says it comes '
      'from the service', (tester) async {
    server.reply(rulesPath, [
      FakeCoreReply(200, {
        'items': [
          {...serviceRule, 'cohort_name': ''},
        ],
      }),
    ]);
    await pumpRules(tester);

    expect(
      tagOf(tester, GroupRuleTagsKeys.inheritedFor(serviceRuleId)),
      'من الخدمة',
    );
  });

  testWidgets('a card names the kind in force today, not a later one', (
    tester,
  ) async {
    server.reply(rulesPath, [
      FakeCoreReply(200, {
        'items': [
          if (activeRule case {'current': final Map<String, Object?> current})
            {
              ...activeRule,
              'mode': 'add',
              'current': {...current, 'mode': 'replace'},
            },
        ],
      }),
    ]);
    await pumpRules(tester);

    expect(
      tagOf(tester, GroupRuleTagsKeys.modeFor(activeId)),
      GroupRuleMode.replace.label,
    );
  });

  testWidgets('a rule of the service above offers no menu', (tester) async {
    server.reply(rulesPath, [
      FakeCoreReply(200, {
        'items': [serviceRule],
      }),
    ]);
    await pumpRules(tester);

    expect(find.byKey(GroupRuleCardKeys.menuFor(serviceRuleId)), findsNothing);
  });

  testWidgets('«قانون جديد» shows for a servant who may set the rule', (
    tester,
  ) async {
    await pumpRules(tester, onCreate: (_) async {});

    expect(find.byKey(CohortRulesScreenKeys.newRule), findsOneWidget);
  });

  testWidgets('«قانون جديد» opens the editor with the items the cohort '
      'offers', (tester) async {
    const bible = {'key': 'bible', 'type': 'count', 'target': 2, 'core': true};
    server.reply(rulesPath, [
      FakeCoreReply(200, {
        'items': [activeRule],
        'offered': [bible],
      }),
    ]);
    List<RuleItem>? opened;
    await pumpRules(tester, onCreate: (offered) async => opened = offered);

    await tester.tap(find.byKey(CohortRulesScreenKeys.newRule));
    await tester.pumpAndSettle();

    expect(opened, [RuleItem.fromJson(bible)]);
  });

  testWidgets('a second activation of «قانون جديد» opens one editor', (
    tester,
  ) async {
    final editor = Completer<void>();
    var opened = 0;
    await pumpRules(
      tester,
      onCreate: (_) {
        opened++;

        return editor.future;
      },
    );
    final create = tester
        .widget<FloatingActionButton>(find.byKey(CohortRulesScreenKeys.newRule))
        .onPressed;

    create?.call();
    create?.call();
    await tester.pumpAndSettle();
    editor.complete();
    await tester.pumpAndSettle();

    expect(opened, 1);
    expect(server.requestsTo(rulesPath), hasLength(2));
  });

  testWidgets('«قانون جديد» is hidden from a servant who may not set it', (
    tester,
  ) async {
    const readOnlyCohort = CoreCohort(
      id: 'cohort-1',
      ref: 'cls:class-1',
      name: 'فصل رابعة',
      kind: CoreCohortKind.classCohort,
      deleted: false,
    );
    await pumpRules(tester, cohort: readOnlyCohort, onCreate: (_) async {});

    expect(find.byKey(CohortRulesScreenKeys.newRule), findsNothing);
  });

  testWidgets("«تعديل» opens the editor on the card's rule", (tester) async {
    GroupRule? edited;
    await pumpRules(tester, onEdit: (rule, _) async => edited = rule);

    await tester.tap(find.byKey(GroupRuleCardKeys.menuFor(activeId)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(GroupRuleCardKeys.edit));
    await tester.pumpAndSettle();

    expect(edited?.id, activeId);
  });

  testWidgets('«خلص» shows the ended rules once opened', (tester) async {
    server.reply(rulesPath, [
      FakeCoreReply(200, {
        'items': [activeRule, upcomingRule],
      }),
      FakeCoreReply(200, {
        'items': [activeRule, upcomingRule, endedRule],
      }),
    ]);
    await pumpRules(tester);

    await tester.ensureVisible(find.byKey(CohortRulesViewKeys.endedFold));
    await tester.tap(find.byKey(CohortRulesViewKeys.endedFold));
    await tester.pumpAndSettle();

    expect(find.byKey(GroupRuleCardKeys.selfFor(endedId)), findsOneWidget);
  });

  testWidgets('«خلص» counts the ended rules only once they are read', (
    tester,
  ) async {
    server.reply(rulesPath, [
      FakeCoreReply(200, {
        'items': [activeRule],
      }),
      FakeCoreReply(200, {
        'items': [activeRule, endedRule],
      }),
    ]);
    await pumpRules(tester);
    final unread = textOf(tester, CohortRulesViewKeys.endedTitle);

    await tester.tapKey(CohortRulesViewKeys.endedFold);

    expect(unread, 'خلص');
    expect(textOf(tester, CohortRulesViewKeys.endedTitle), 'خلص (١)');
  });

  testWidgets('rules the Core keeps off say the feature is not there yet', (
    tester,
  ) async {
    server.reply(rulesPath, [FakeCoreReply.error(403, 'feature_disabled')]);
    await pumpRules(tester);

    expect(find.byKey(CohortRulesScreenKeys.featureDisabled), findsOneWidget);
  });

  testWidgets('rules that cannot be read offer to retry', (tester) async {
    server.reply(rulesPath, [const FakeCoreReply.offline()]);
    await pumpRules(tester);

    expect(find.byKey(CohortRulesScreenKeys.loadFailed), findsOneWidget);
  });
}
