import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_rule_item_choice.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_editor_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/add_rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_question_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_sections_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/weekday_chips.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/group_rule_editor_screen_harness.dart';
import '../../support/tap_key.dart';

void main() {
  final noon = Clock.fixed(DateTime.utc(2026, 12, 10, 10));
  const rulesPath = '/v1/cohorts/cohort-1/rules';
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
  const ruleJson = <String, dynamic>{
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
          'weekday': 0,
          'items': [
            {
              'key': 'q_0a1b2c3d',
              'title': 'سؤال',
              'question': {'text': 'سؤال', 'visibility': 'private'},
            },
          ],
        },
      ],
    },
    'next': null,
  };
  final rule = GroupRule.fromJson(ruleJson);

  late GroupRuleEditorScreenHarness harness;
  late FakeCoreServer server;

  setUp(() {
    harness = GroupRuleEditorScreenHarness();
    server = harness.server
      ..reply('/v1/rule-questions', const [
        FakeCoreReply(200, {
          'items': [
            {'key': 'q_00000001', 'text': 'أكتر آية عجبتك'},
          ],
          'suggestions': ['حاجة تشكر ربنا عليها'],
        }),
      ]);
  });

  tearDown(defaultTearDown);

  Future<void> onTheDay(Future<void> Function() body) => withClock(noon, body);

  final card = find.byKey(RuleQuestionCardKeys.selfFor('q_0a1b2c3d'));
  final standing = find.byKey(RuleSectionsViewKeys.standingQuestions);
  final questionChoice = find.byKey(
    AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.question),
  );

  testWidgets('with questions off there is no link, no choice, no request and '
      'no editing of the one the rule holds', (tester) async {
    await onTheDay(() async {
      await harness.pumpEditor(
        tester,
        cohort: classCohort,
        offered: const [prime],
        rule: rule,
      );

      await tester.tapKey(RuleQuestionCardKeys.selfFor('q_0a1b2c3d'));
      expect(find.byKey(QuestionSheetKeys.self), findsNothing);
      expect(find.byKey(RuleItemSheetKeys.self), findsNothing);
      expect(card, findsOneWidget);
      expect(standing, findsNothing);
      await tester.tapKey(GroupRuleEditorViewKeys.addItem);

      expect(questionChoice, findsNothing);
      expect(server.requestsTo('/v1/rule-questions'), isEmpty);
    });
  });

  testWidgets('a question of the rule opens with its own sheet', (
    tester,
  ) async {
    await onTheDay(() async {
      await harness.pumpEditor(
        tester,
        cohort: classCohort,
        offered: const [prime],
        rule: rule,
        questionsOn: true,
      );

      await tester.tapKey(RuleQuestionCardKeys.selfFor('q_0a1b2c3d'));
      await tester.tapKey(
        QuestionSheetKeys.visibilityFor(AnswerVisibility.shared),
      );

      expect(find.byKey(QuestionSheetKeys.oldAnswers), findsOneWidget);
    });
  });

  testWidgets('a rule that has not started has no answers to speak of', (
    tester,
  ) async {
    await onTheDay(() async {
      await harness.pumpEditor(
        tester,
        cohort: classCohort,
        offered: const [prime],
        rule: GroupRule.fromJson({...ruleJson, 'starts_on': '2027-01-01'}),
        questionsOn: true,
      );

      await tester.tapKey(RuleQuestionCardKeys.selfFor('q_0a1b2c3d'));
      await tester.tapKey(
        QuestionSheetKeys.visibilityFor(AnswerVisibility.shared),
      );

      expect(find.byKey(QuestionSheetKeys.oldAnswers), findsNothing);
    });
  });

  testWidgets("with the app's flag on and no Core feature there is no link "
      'and no choice', (tester) async {
    await onTheDay(() async {
      await harness.pumpEditor(
        tester,
        cohort: classCohort,
        offered: const [prime],
        rule: rule,
        questionsOn: true,
        features: const {},
      );

      expect(standing, findsNothing);
      await tester.tapKey(GroupRuleEditorViewKeys.addItem);

      expect(questionChoice, findsNothing);
    });
  });

  testWidgets('a written question is saved for the class, and a refusal says '
      'questions may be off there', (tester) async {
    server.reply(rulesPath, [FakeCoreReply.error(422, 'validation_failed')]);
    await onTheDay(() async {
      await harness.pumpEditor(
        tester,
        cohort: classCohort,
        offered: const [prime],
        questionsOn: true,
      );
      await tester.tapKey(GroupRuleEditorViewKeys.addItem);
      await tester.tapKey(
        AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.question),
      );
      await tester.tapKey(QuestionSheetKeys.suggestionFor(0));
      await tester.tapKey(WeekdayChipsKeys.dayFor(CoreWeekday.sunday));
      await tester.tapKey(QuestionSheetKeys.submit);

      await tester.saveAndConfirm();
      await tester.pumpAndSettle();

      final sent = server.requestsTo(rulesPath).single.data as Json;
      final weekdays = (sent['weekdays']! as List).cast<Json>();
      expect(weekdays.first['items'], isEmpty);
      final item = (weekdays[1]['items']! as List).single as Json;
      expect(item['question'], {
        'text': 'حاجة تشكر ربنا عليها',
        'answer_kind': 'text',
        'visibility': 'private',
        'counts_in_points': false,
      });
      expect(
        harness.saved,
        isEmpty,
      );
      expect(
        tester.textOf(RuleSaveBarKeys.error),
        'القانون ما اتحفظش. ممكن الأسئلة تكون مقفولة في فصل رابعة. '
        'شيل السؤال الجديد وتقدر تحفظ الباقي.',
      );
    });
  });
}
