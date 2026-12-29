import 'dart:async';

import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_rule_item_choice.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/painters/dashed_tile_border_painter.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_rule_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/add_rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_question_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_question_list.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_sections_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_start_chips.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tag.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tile.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/member_rule_screen_harness.dart';
import '../../support/tap_key.dart';

void main() {
  late MemberRuleScreenHarness harness;
  late FakeCoreServer server;

  setUp(() {
    harness = MemberRuleScreenHarness(
      person: const ResolvedPersonInfo(
        personRef: 'person-1',
        displayName: 'ماركو مينا',
      ),
      cohort: const CoreCohort(
        id: 'cohort-1',
        ref: 'cls:class-1',
        name: 'فصل رابعة',
        kind: CoreCohortKind.classCohort,
        deleted: false,
      ),
      permissions: const {
        UserPermission.approved,
        UserPermission.readAllData,
        UserPermission.writeAllData,
      },
    );
    server = harness.server
      ..reply(harness.rulePath, const [
        FakeCoreReply(200, {
          'source': 'personal',
          'weekdays': [
            {
              'weekday': 0,
              'items': [
                {
                  'key': 'q_0a1b2c3d',
                  'title': 'موقف حسّيت فيه بربنا؟',
                  'question': {
                    'text': 'موقف حسّيت فيه بربنا؟',
                    'visibility': 'private',
                  },
                  'source': {'kind': 'personal'},
                },
              ],
            },
          ],
        }),
      ])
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

  final questionChoice = find.byKey(
    AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.question),
  );

  Future<void> pumpAsking(WidgetTester tester) => harness.pumpScreen(
    tester,
    groupRulesOn: true,
    questionsOn: true,
    features: const {CoreFeature.ruleQuestions},
  );

  Finder inQuestionSheet(Key key) => find.descendant(
    of: find.byKey(QuestionSheetKeys.self),
    matching: find.byKey(key),
  );

  testWidgets('a question written from the add sheet joins the rule', (
    tester,
  ) async {
    await pumpAsking(tester);

    await tester.tapKey(ServantMemberRuleScreenKeys.addItem);
    await tester.tapKey(
      AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.question),
    );
    await tester.tapKey(QuestionSheetKeys.suggestionFor(0));
    await tester.tapKey(QuestionSheetKeys.submit);
    await tester.tapKey(RuleSaveBarKeys.save);

    final sent = server.requestsTo(harness.rulePath).last.data as Json;
    expect(
      [
        for (final day in (sent['weekdays']! as List).cast<Json>())
          (day['items']! as List).length,
      ],
      [2, 1, 1, 1, 1, 1, 1],
    );
    expect(server.requestsTo('/v1/rule-questions'), hasLength(1));
  });

  testWidgets('with questions off there is no choice, no tag, no request and '
      'no editing of the one the rule holds', (tester) async {
    await harness.pumpScreen(tester, groupRulesOn: true);

    await tester.tapKey(RuleQuestionCardKeys.selfFor('q_0a1b2c3d'));
    expect(find.byKey(QuestionSheetKeys.self), findsNothing);
    expect(find.byKey(RuleItemSheetKeys.self), findsNothing);
    expect(
      find.byKey(RuleQuestionCardKeys.answerReaderFor('q_0a1b2c3d')),
      findsNothing,
    );
    expect(
      find.byKey(RuleQuestionListKeys.daysFor('q_0a1b2c3d')),
      findsOneWidget,
    );
    await tester.tapKey(ServantMemberRuleScreenKeys.addItem);

    expect(questionChoice, findsNothing);
    expect(find.byKey(RuleSectionsViewKeys.standingQuestions), findsNothing);
    expect(server.requestsTo('/v1/rule-questions'), isEmpty);
  });

  testWidgets('a question of the rule opens with its own sheet', (
    tester,
  ) async {
    await pumpAsking(tester);

    await tester.tapKey(RuleQuestionCardKeys.selfFor('q_0a1b2c3d'));

    expect(find.byKey(QuestionSheetKeys.self), findsOneWidget);
  });

  testWidgets('a refused save of a new question says questions may be off '
      'for him', (tester) async {
    server.reply(harness.rulePath, [
      const FakeCoreReply(200, {'source': 'personal', 'weekdays': <Json>[]}),
      FakeCoreReply.error(422, 'validation_failed'),
    ]);
    await pumpAsking(tester);
    await tester.tapKey(ServantMemberRuleScreenKeys.addItem);
    await tester.tapKey(
      AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.question),
    );
    await tester.tapKey(QuestionSheetKeys.suggestionFor(0));
    await tester.tapKey(
      QuestionSheetKeys.visibilityFor(AnswerVisibility.shared),
    );
    await tester.tapKey(QuestionSheetKeys.submit);
    await tester.tapKey(RuleSaveBarKeys.save);

    expect(
      tester.widget<Text>(find.byKey(RuleSaveBarKeys.error)).data,
      'القانون ما اتحفظش. ممكن الأسئلة تكون مقفولة عند المخدوم ده. '
      'شيل السؤال الجديد وتقدر تحفظ الباقي.',
    );
  });

  testWidgets('a follower is told a shared answer reaches the servants', (
    tester,
  ) async {
    await pumpAsking(tester);
    await tester.tapKey(RuleQuestionCardKeys.selfFor('q_0a1b2c3d'));
    await tester.tapKey(
      QuestionSheetKeys.visibilityFor(AnswerVisibility.shared),
    );
    await tester.tapKey(QuestionSheetKeys.submit);

    expect(
      tester
          .widget<RuleTag>(
            find.byKey(RuleQuestionCardKeys.answerReaderFor('q_0a1b2c3d')),
          )
          .label,
      'توصل للخدام',
    );
  });

  testWidgets('a day the coming rule starts on says nothing of answers no '
      'one has written under it', (tester) async {
    Json rule(String visibility) => {
      'source': 'personal',
      'weekdays': [
        {
          'weekday': 0,
          'items': [
            {
              'key': 'q_0a1b2c3d',
              'title': 'سؤال',
              'question': {'text': 'سؤال', 'visibility': visibility},
              'source': {'kind': 'personal'},
            },
          ],
        },
      ],
    };
    server.reply(harness.rulePath, [
      FakeCoreReply(200, {
        ...rule('private'),
        'upcoming': {
          ...rule('shared'),
          'effective_date': CairoDay.today().plusDays(1).wire,
        },
      }),
    ]);
    await pumpAsking(tester);
    await tester.tapKey(RuleStartChipsKeys.tomorrow);
    await tester.tapKey(RuleQuestionCardKeys.selfFor('q_0a1b2c3d'));
    await tester.tapKey(
      QuestionSheetKeys.visibilityFor(AnswerVisibility.private),
    );

    expect(find.byKey(QuestionSheetKeys.oldAnswers), findsNothing);
  });

  testWidgets('the sheet has no first day of its own, the editor behind it '
      'has', (tester) async {
    await pumpAsking(tester);
    await tester.tapKey(RuleQuestionCardKeys.selfFor('q_0a1b2c3d'));

    expect(inQuestionSheet(RuleStartChipsKeys.tomorrow), findsNothing);
  });

  testWidgets('a removed question looks and reads as not in the rule', (
    tester,
  ) async {
    await pumpAsking(tester);
    await tester.tapKey(RuleQuestionCardKeys.selfFor('q_0a1b2c3d'));
    await tester.tapKey(QuestionSheetKeys.remove);

    expect(
      tester
          .widget<CustomPaint>(
            find.descendant(
              of: find.byKey(RuleQuestionCardKeys.selfFor('q_0a1b2c3d')),
              matching: find.byKey(RuleTileKeys.border),
            ),
          )
          .foregroundPainter,
      isA<DashedTileBorderPainter>(),
    );
    expect(
      tester
          .getSemantics(
            find.byKey(RuleQuestionCardKeys.textFor('q_0a1b2c3d')),
          )
          .value,
      'مش في القانون',
    );
  });

  testWidgets('suggestions read after the sheet opened show in it', (
    tester,
  ) async {
    final reply = Completer<FakeCoreReply>();
    server.reply('/v1/rule-questions', [reply.future]);
    await pumpAsking(tester);
    await tester.tapKey(ServantMemberRuleScreenKeys.addItem);
    await tester.tapKey(
      AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.question),
    );
    expect(find.byKey(QuestionSheetKeys.suggestionFor(0)), findsNothing);

    reply.complete(
      const FakeCoreReply(200, {
        'items': <Json>[],
        'suggestions': ['حاجة تشكر ربنا عليها'],
      }),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(QuestionSheetKeys.suggestionFor(0)), findsOneWidget);
  });

  testWidgets('suggestions that could not be read are asked for again when '
      'the sheet opens', (tester) async {
    server.reply('/v1/rule-questions', [
      FakeCoreReply.error(500, 'internal'),
      const FakeCoreReply(200, {
        'items': <Json>[],
        'suggestions': ['حاجة تشكر ربنا عليها'],
      }),
    ]);
    await pumpAsking(tester);
    await tester.tapKey(RuleQuestionCardKeys.selfFor('q_0a1b2c3d'));
    await tester.tapKey(QuestionSheetKeys.close);
    await tester.tapKey(ServantMemberRuleScreenKeys.addItem);
    await tester.tapKey(
      AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.question),
    );

    expect(find.byKey(QuestionSheetKeys.suggestionFor(0)), findsOneWidget);
  });

  testWidgets('with the flag on and no feature of the Core nothing is asked '
      'about questions', (tester) async {
    await harness.pumpScreen(tester, groupRulesOn: true, questionsOn: true);
    await tester.tapKey(ServantMemberRuleScreenKeys.addItem);

    expect(questionChoice, findsNothing);
    expect(server.requestsTo('/v1/rule-questions'), isEmpty);
  });

  testWidgets('«الأسئلة الثابتة» is offered with no question in the rule', (
    tester,
  ) async {
    server.reply(harness.rulePath, const [
      FakeCoreReply(200, {'source': 'personal', 'weekdays': <Object>[]}),
    ]);
    await pumpAsking(tester);

    expect(
      find.byKey(RuleSectionsViewKeys.standingQuestions),
      findsOneWidget,
    );
  });
}
