import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/day_answers.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/followed_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_item_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/followed_answer_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/member_day_answers_status.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/member_day_mark_row.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/member_day_question_row.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/member_day_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

void main() {
  const shared = 'q_0a1b2c3d';
  const unanswered = 'q_0a1b2c3e';
  const withheld = 'q_0a1b2c3f';
  const prayer = 'prayer_prime';
  const secret = 'سر بينه وبين ربنا';

  Map<String, dynamic> question(String key, int value) => {
    'key': key,
    'type': 'check',
    'target': 1,
    'value': value,
    'title': 'سؤال $key',
    'question': {
      'text': 'سؤال $key',
      'answer_kind': 'text',
      'visibility': 'shared',
      'counts_in_points': false,
    },
  };
  final day = DayView.fromJson({
    'day': '2026-12-22',
    'editable': false,
    'items': [
      question(shared, 1),
      question(unanswered, 0),
      question(withheld, 1),
      const {'key': prayer, 'type': 'check', 'target': 1, 'value': 1},
    ],
  });
  final answers = [
    FollowedAnswer.fromJson(const {
      'day': '2026-12-22',
      'item_key': shared,
      'question_text': 'السؤال القديم',
      'shared': true,
      'text': 'في القداس',
    }),
    FollowedAnswer.fromJson(const {
      'day': '2026-12-22',
      'item_key': withheld,
      'question_text': 'سؤال $withheld',
      'shared': false,
      'text': secret,
    }),
  ];

  setUpAll(() => initializeDateFormatting('ar_EG'));

  Future<void> pump(
    WidgetTester tester,
    DayAnswers? state, {
    DayView? shown,
    VoidCallback? onRetry,
    List<CoreCohort> knownCohorts = const [],
    Brightness brightness = Brightness.light,
  }) => SpiritualNotebookTestApp.pump(
    tester,
    MemberDaySheet(
      day: shown ?? day,
      answers: state,
      knownCohorts: knownCohorts,
      onRetry: onRetry,
    ),
    brightness: brightness,
  );

  String allShownWords(WidgetTester tester) => tester
      .widgetList<RichText>(find.byType(RichText))
      .map((shown) => shown.text.toPlainText())
      .join('\n');

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  String? wordsUnder(WidgetTester tester, String itemKey) => tester
      .widget<Text>(
        find.descendant(
          of: find.byKey(MemberDaySheetKeys.questionFor(itemKey)),
          matching: find.byKey(FollowedAnswerTextKeys.words),
        ),
      )
      .data;

  group("A member's day", () {
    testWidgets('is titled with its day name and month', (tester) async {
      await pump(tester, DayAnswersSettled(answers));

      expect(
        textOf(tester, MemberDaySheetKeys.title),
        'علامات يوم الثلاثاء ٢٢ ديسمبر',
      );
    });

    testWidgets('says of each question whether he answered', (tester) async {
      await pump(tester, DayAnswersSettled(answers));

      expect(
        textOf(tester, MemberDayQuestionRowKeys.answeredFor(shared)),
        'جاوب',
      );
      expect(
        textOf(tester, MemberDayQuestionRowKeys.answeredFor(unanswered)),
        'لسه',
      );
      expect(
        textOf(tester, MemberDayQuestionRowKeys.answeredFor(withheld)),
        'جاوب',
      );
    });

    testWidgets('puts the questions after the prayers', (tester) async {
      await pump(tester, DayAnswersSettled(answers));

      expect(
        tester
            .getTopLeft(find.byKey(MemberDayQuestionRowKeys.nameFor(shared)))
            .dy,
        greaterThan(
          tester
              .getTopLeft(find.byKey(MemberDayMarkRowKeys.nameFor(prayer)))
              .dy,
        ),
      );
    });

    testWidgets('shows no section that has nothing', (tester) async {
      await pump(tester, DayAnswersSettled(answers));

      expect(
        find.byKey(
          MemberDaySheetKeys.sectionFor(RuleItemSection.numbers),
        ),
        findsNothing,
      );
      expect(
        find.byKey(
          MemberDaySheetKeys.sectionFor(RuleItemSection.questions),
        ),
        findsOneWidget,
      );
    });

    testWidgets('opens a shared answer under the question as it was', (
      tester,
    ) async {
      await pump(tester, DayAnswersSettled(answers));

      await tester.tapKey(MemberDayQuestionRowKeys.nameFor(shared));

      expect(wordsUnder(tester, shared), 'في القداس');
      expect(
        textOf(tester, FollowedAnswerTextKeys.questionThen),
        'السؤال وقتها: السؤال القديم',
      );
    });

    testWidgets("leaves the tile's own arrow on the row that opens, and on "
        'no other', (tester) async {
      await pump(tester, DayAnswersSettled(answers));

      expect(
        tester
            .widget<ExpansionTile>(
              find.byKey(MemberDayQuestionRowKeys.opensFor(shared)),
            )
            .trailing,
        isNull,
      );
      expect(
        find.byKey(MemberDayQuestionRowKeys.opensFor(withheld)),
        findsNothing,
      );
    });

    testWidgets('with questions says what raised a target and shows the '
        "day's reading", (tester) async {
      const cohort = CoreCohort(
        id: 'cohort-1',
        ref: 'cls:class-1',
        name: 'فصل رابعة',
        kind: CoreCohortKind.classCohort,
        deleted: false,
      );
      final raised = {
        'key': 'bible',
        'type': 'count',
        'target': 9,
        'value': 4,
        'core': true,
        'own_target': 3,
        'raised_by': {
          'kind': 'cohort',
          'cohort_id': cohort.id,
          'cohort_name': 'رابعة',
          'rule_id': 'rule-1',
        },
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
      final sectioned = DayView.fromJson({
        'day': '2026-12-22',
        'items': [raised, reading, question(shared, 1)],
      });

      await pump(
        tester,
        const DayAnswersSettled([]),
        shown: sectioned,
        knownCohorts: const [cohort],
      );

      expect(
        textOf(tester, MemberDayMarkRowKeys.raisedFor('bible')),
        'زوّده قانون فصل رابعة لـ ٩',
      );
      expect(
        textOf(tester, MemberDayMarkRowKeys.nameFor('r_0000abcd')),
        'أعمال الرسل ٣',
      );
    });

    testWidgets("shows nothing of an answer's words that are not shared", (
      tester,
    ) async {
      await pump(tester, DayAnswersSettled(answers));

      await tester.tapKey(MemberDayQuestionRowKeys.nameFor(withheld));
      await tester.pumpAndSettle();

      expect(
        textOf(tester, MemberDayQuestionRowKeys.answeredFor(withheld)),
        'جاوب',
      );
      expect(wordsUnder(tester, withheld), 'كلام الإجابة مش ظاهر ليك');
      expect(allShownWords(tester), isNot(contains(secret)));
    });

    testWidgets('shows nothing of an answer a day wrongly carries', (
      tester,
    ) async {
      final carried = DayView.fromJson({
        'day': '2026-12-22',
        'items': [
          {
            ...question(withheld, 1),
            'answer': const {'text': secret, 'visibility': 'private'},
          },
        ],
      });

      await pump(tester, const DayAnswersSettled([]), shown: carried);
      await tester.tapKey(MemberDayQuestionRowKeys.nameFor(withheld));
      await tester.pumpAndSettle();

      expect(allShownWords(tester), isNot(contains(secret)));
    });

    testWidgets('holds the marks while the answers are read', (tester) async {
      await pump(tester, const DayAnswersReading([]));

      expect(find.byKey(MemberDayAnswersStatusKeys.reading), findsOneWidget);
      expect(
        find.byKey(MemberDayMarkRowKeys.nameFor(prayer)),
        findsOneWidget,
      );
    });

    testWidgets('says the answers failed and asks again when told', (
      tester,
    ) async {
      int retries = 0;
      await pump(
        tester,
        const DayAnswersFailed(canRetry: true),
        onRetry: () => retries++,
      );

      await tester.tapKey(MemberDayAnswersStatusKeys.retry);

      expect(find.byKey(MemberDayAnswersStatusKeys.failed), findsOneWidget);
      expect(retries, 1);
    });

    testWidgets('offers no second try after a refusal', (tester) async {
      await pump(tester, const DayAnswersFailed(canRetry: false));

      expect(find.byKey(MemberDayAnswersStatusKeys.failed), findsOneWidget);
      expect(find.byKey(MemberDayAnswersStatusKeys.retry), findsNothing);
    });

    testWidgets('says where an old day’s answers are', (tester) async {
      await pump(tester, const DayAnswersOutOfReach([]));

      expect(
        textOf(tester, MemberDayAnswersStatusKeys.outOfReach),
        'إجابات اليوم ده أقدم من اللي بيتجاب هنا، تلاقيها في «كل إجاباته».',
      );
    });

    testWidgets('without questions lists every mark under no section', (
      tester,
    ) async {
      await pump(tester, null);

      expect(
        textOf(tester, MemberDayMarkRowKeys.nameFor(prayer)),
        NotebookItemCatalog.labelFor(t, prayer),
      );
      expect(
        find.byKey(MemberDaySheetKeys.sectionFor(RuleItemSection.prayers)),
        findsNothing,
      );
      expect(
        find.byKey(MemberDayQuestionRowKeys.answeredFor(shared)),
        findsNothing,
      );
    });

    for (final brightness in Brightness.values) {
      testWidgets('is readable on a small phone with large text, in '
          '${brightness.name}', (tester) async {
        tester.view
          ..physicalSize = const Size(320, 640)
          ..devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await pump(tester, DayAnswersSettled(answers), brightness: brightness);
        await tester.tapKey(MemberDayQuestionRowKeys.nameFor(shared));

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      });
    }
  });
}
