import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_rule_item_choice.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_editor_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/own_items_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/rule_verses_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_rule_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/add_rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/bible_book_picker.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/own_items_editor.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_start_chips.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/split_verses_fields.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/group_rule_editor_screen_harness.dart';
import '../../support/member_rule_screen_harness.dart';
import '../../support/own_rule_screen_harness.dart';
import '../../support/own_rule_server.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

void main() {
  final noon = Clock.fixed(DateTime.utc(2026, 12, 26, 10));
  const booksPath = '/v1/bible/books';
  const splitPath = '/v1/bible/split';
  const books = FakeCoreReply(200, {
    'items': [
      {'code': 'MAT', 'name': 'إنجيل متى', 'chapters': 28, 'testament': 'nt'},
    ],
  });
  const counted = FakeCoreReply(200, {
    'verse_count': 48,
    'last_day': '2027-01-06',
    'days': <Object>[],
  });
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
    canSetRule: true,
  );

  final comingRule = <String, Object?>{
    'id': 'rule-1',
    'cohort_id': 'cohort-1',
    'cohort_name': 'فصل رابعة',
    'audiences': ['members'],
    'mode': 'add',
    'starts_on': '2027-01-10',
    'ends_on': null,
    'can_edit': true,
    'reaches': 28,
    'current': {'effective_date': '2027-01-10', 'weekdays': <Object>[]},
    'next': null,
  };
  final choice = find.byKey(
    AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.verses),
  );

  void serve(FakeCoreServer server) => server
    ..reply(booksPath, [books])
    ..reply(splitPath, [counted]);

  Iterable<String> versesRequests(FakeCoreServer server) => server.requests
      .map((request) => request.uri.path)
      .where((path) => path == splitPath);

  /// Fills «قسّم إصحاح» from the open «ضيف بند» sheet and adds it.
  Future<void> addSplit(WidgetTester tester) async {
    await tester.tapKey(
      AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.verses),
    );
    await tester.tapKey(BibleBookPickerKeys.bookFor('MAT'));
    await tester.enterText(find.byKey(SplitVersesFieldsKeys.chapter), '5');
    await tester.enterText(find.byKey(SplitVersesFieldsKeys.perDay), '4');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await tester.tapKey(RuleVersesSheetKeys.submit);
  }

  Future<void> expectAskedToLeave(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsOneWidget);
  }

  group('a class rule', () {
    late GroupRuleEditorScreenHarness harness;

    setUp(() => harness = GroupRuleEditorScreenHarness());
    tearDown(defaultTearDown);

    Future<void> openAddSheet(
      WidgetTester tester, {
      required Set<CoreFeature> features,
      GroupRule? rule,
    }) async {
      serve(harness.server);
      await harness.pumpEditor(
        tester,
        cohort: classCohort,
        offered: const [],
        rule: rule,
        questionsOn: true,
        features: features,
      );
      await tester.tapKey(GroupRuleEditorViewKeys.addItem);
    }

    testWidgets('has no «آيات» without the feature, and asks nothing', (
      tester,
    ) async {
      await withClock(noon, () => openAddSheet(tester, features: const {}));

      expect(choice, findsNothing);
      expect(versesRequests(harness.server), isEmpty);
    });

    testWidgets('a split of a rule that starts later is counted from its '
        'first day, and leaving asks', (tester) async {
      await withClock(noon, () async {
        await openAddSheet(
          tester,
          features: const {CoreFeature.ruleVerses},
          rule: GroupRule.fromJson(comingRule),
        );
        await addSplit(tester);

        await expectAskedToLeave(tester);
      });

      expect(
        harness.server
            .requestsTo(splitPath)
            .single
            .uri
            .queryParameters['start_date'],
        '2027-01-10',
      );
    });

    testWidgets('a new rule saves the split from its first day', (
      tester,
    ) async {
      harness.server.reply('/v1/cohorts/cohort-1/rules', [
        FakeCoreReply(200, comingRule),
      ]);
      await withClock(noon, () async {
        await openAddSheet(tester, features: const {CoreFeature.ruleVerses});
        await addSplit(tester);
        await tester.saveAndConfirm();
      });

      final body =
          harness.server.requestsTo('/v1/cohorts/cohort-1/rules').single.data
              as Json;
      final sunday = (body['weekdays'] as List<Object?>).first! as Json;
      final item = (sunday['items'] as List<Object?>).single! as Json;
      expect(item['verses'], {
        'mode': 'split',
        'book': 'MAT',
        'chapter': 5,
        'per_day': 4,
        'start_date': '2026-12-26',
        'remind_at': null,
      });
    });
  });

  group('a member rule', () {
    late MemberRuleScreenHarness harness;

    setUp(() {
      harness = MemberRuleScreenHarness(
        person: const ResolvedPersonInfo(
          personRef: 'person-1',
          displayName: 'ماركو مينا',
        ),
        cohort: classCohort,
        permissions: const {
          UserPermission.approved,
          UserPermission.readAllData,
          UserPermission.writeAllData,
        },
      );
      serve(harness.server);
      harness.server.reply(harness.rulePath, [
        const FakeCoreReply(200, {
          'source': 'personal',
          'effective_date': '2026-11-21',
          'full_rule_source': {'kind': 'personal'},
          'offered_items': <Object>[],
          'weekdays': <Object>[],
        }),
      ]);
    });
    tearDown(defaultTearDown);

    Future<void> openScreen(
      WidgetTester tester, {
      required Set<CoreFeature> features,
    }) => harness.pumpScreen(
      tester,
      groupRulesOn: true,
      questionsOn: true,
      features: features,
    );

    testWidgets('has no «آيات» without the feature, and asks nothing', (
      tester,
    ) async {
      await withClock(noon, () async {
        await openScreen(tester, features: const {});
        await tester.tapKey(ServantMemberRuleScreenKeys.addItem);
      });

      expect(choice, findsNothing);
      expect(versesRequests(harness.server), isEmpty);
    });

    testWidgets('a split of a rule that starts tomorrow is counted from '
        'tomorrow, and leaving asks', (tester) async {
      await withClock(noon, () async {
        await openScreen(tester, features: const {CoreFeature.ruleVerses});
        await tester.tapKey(RuleStartChipsKeys.tomorrow);
        await tester.tapKey(ServantMemberRuleScreenKeys.addItem);
        await addSplit(tester);

        await expectAskedToLeave(tester);
      });

      expect(
        harness.server
            .requestsTo(splitPath)
            .single
            .uri
            .queryParameters['start_date'],
        '2026-12-27',
      );
    });
  });

  group('his own items', () {
    late OwnRuleScreenHarness harness;

    void install(Set<CoreFeature> features) {
      harness = OwnRuleScreenHarness()..install(features: features);
      harness.server
        ..reply(OwnRuleReplies.ownRulePath, [
          OwnRuleReplies.ownRule((_) => []),
        ])
        ..reply(OwnRuleReplies.rulePath, [OwnRuleReplies.rule()]);
      serve(harness.server);
    }

    tearDown(defaultTearDown);

    Future<void> openAddSheet(WidgetTester tester) async {
      useTallView(tester);
      await SpiritualNotebookTestApp.pump(
        tester,
        OwnItemsScreen(profileId: OwnRuleReplies.profileId, onSaved: (_) {}),
      );
      await tester.pumpAndSettle();
      await tester.tapKey(OwnItemsEditorKeys.addItem);
    }

    testWidgets('has no «آيات» without the feature, and asks nothing', (
      tester,
    ) async {
      install(const {CoreFeature.ownRule});
      await withClock(noon, () => openAddSheet(tester));

      expect(choice, findsNothing);
      expect(versesRequests(harness.server), isEmpty);
    });

    testWidgets('adds a split counted from today, with no message, and '
        'leaving asks', (tester) async {
      install(const {CoreFeature.ownRule, CoreFeature.ruleVerses});
      await withClock(noon, () async {
        await openAddSheet(tester);
        await tester.tapKey(
          AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.verses),
        );
        expect(find.byKey(SplitVersesFieldsKeys.message), findsNothing);
        await tester.tapKey(RuleVersesSheetKeys.close);
        await tester.tapKey(OwnItemsEditorKeys.addItem);
        await addSplit(tester);

        await expectAskedToLeave(tester);
      });

      expect(
        harness.server
            .requestsTo(splitPath)
            .single
            .uri
            .queryParameters['start_date'],
        '2026-12-26',
      );
    });
  });
}
