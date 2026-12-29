import 'dart:async';

import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_rule_item_choice.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_editor_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/add_rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../core/services/router/support/app_routing_harness.dart';
import '../../support/fake_core_server.dart';
import '../../support/tap_key.dart';

void main() {
  const rulesPath = '/v1/cohorts/cohort-1/rules';
  const booksPath = '/v1/bible/books';
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
    canSetRule: true,
  );
  const prime = RuleItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    core: true,
  );
  const savedRule = <String, Object?>{
    'id': 'rule-1',
    'cohort_id': 'cohort-1',
    'cohort_name': 'فصل رابعة',
    'audiences': ['members'],
    'mode': 'add',
    'starts_on': '2026-12-10',
    'ends_on': null,
    'can_edit': true,
    'reaches': 28,
    'current': {'effective_date': '2026-12-10', 'weekdays': <Object>[]},
    'next': null,
  };

  late FakeCoreServer server;
  late AppRoutingHarness harness;
  late Completer<FakeCoreReply> saveAnswer;
  late Completer<FakeCoreReply> booksAnswer;

  setUp(() {
    server = FakeCoreServer();
    harness = AppRoutingHarness()
      ..extraOverrides = [
        coreGroupRulesApiProvider.overrideWithValue(
          CoreGroupRulesApi(http: server.httpClient),
        ),
      ];
  });

  /// The editor over «قانون الفصل», with a save sent and not yet answered,
  /// and the books asked for and not yet here.
  Future<void> sendSave(WidgetTester tester) async {
    // Made here: a future made in setUp answers outside the test's clock.
    saveAnswer = Completer();
    booksAnswer = Completer();
    server
      ..reply(rulesPath, [saveAnswer.future])
      ..reply(booksPath, [booksAnswer.future]);
    harness.signIn(AppRoutingHarness.approvedUser());
    await harness.pump(tester);
    await harness.open(tester, const CohortRulesRoute(cohort: classCohort));
    await harness.open(
      tester,
      const GroupRuleEditorRoute(cohort: classCohort, offered: [prime]),
    );
    await tester.tapKey(GroupRuleEditorViewKeys.addItem);
    await tester.tap(
      find.byKey(AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.reading)),
    );
    await harness.settle(tester);
    await harness.pressSystemBack(tester);
    await tester.tapKey(RuleEntryTileKeys.tileFor(prime.key));
    await tester.tapKey(RuleItemSheetKeys.done);
    await tester.tapKey(RuleSaveBarKeys.save);
    await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
    await harness.settle(tester);
    expect(server.requestsTo(rulesPath).map((r) => r.method), ['POST']);
    expect(server.requestsTo(booksPath), hasLength(1));
  }

  testWidgets('books that arrive just after a save leave the list open', (
    tester,
  ) async {
    await sendSave(tester);

    saveAnswer.complete(const FakeCoreReply(200, savedRule));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    booksAnswer.complete(const FakeCoreReply(200, {'items': <Object>[]}));
    await harness.settle(tester);

    expect(
      harness.router.router.stack.last,
      const CohortRulesRoute(cohort: classCohort),
    );
  });

  testWidgets('a save answered while he leaves the editor leaves the list '
      'open', (tester) async {
    await sendSave(tester);

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    saveAnswer.complete(const FakeCoreReply(200, savedRule));
    await harness.settle(tester);

    expect(
      harness.router.router.stack.last,
      const CohortRulesRoute(cohort: classCohort),
    );
  });
}
