import 'dart:async';

import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/followed_answer_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/member_day_answers_status.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/member_day_question_row.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/member_day_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_week_strip_day.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/member_screen_harness.dart';
import '../../support/tap_key.dart';

/// A day's sheet on a member's page, with what he answered.
void main() {
  const markedDay = '2026-11-25';
  const asked = 'q_0a1b2c3d';

  late MemberScreenHarness harness;

  String dayPath() =>
      '/v1/people/${MemberScreenHarness.person.personRef}'
      '/days/$markedDay';

  FakeCoreReply answers(
    String day, {
    String words = 'طمنتني',
    String? next,
    List<String> keys = const [asked],
  }) => FakeCoreReply(200, {
    'items': [
      for (final key in keys)
        {
          'day': day,
          'item_key': key,
          'question_text': 'اتعلمت إيه؟',
          'shared': true,
          'text': words,
        },
    ],
    'next_cursor': ?next,
  });

  Map<String, Object> question(String key, int value) => {
    'key': key,
    'type': 'check',
    'target': 1,
    'value': value,
    'question': {
      'text': 'اتعلمت إيه؟',
      'answer_kind': 'text',
      'visibility': 'shared',
      'counts_in_points': false,
    },
  };

  FakeCoreReply dayWith(int value) => FakeCoreReply(200, {
    'day': markedDay,
    'items': [question(asked, value)],
  });

  int reads() => harness.server.requestsTo(harness.answersPath).length;

  Finder title() => find.byKey(MemberDaySheetKeys.title);

  Future<void> tapDay(WidgetTester tester) => tester.tap(
    find.byKey(ServantWeekStripDayKeys.numberFor(markedDay)),
    warnIfMissed: false,
  );

  setUpAll(() => initializeDateFormatting('ar_EG'));

  setUp(() {
    harness = MemberScreenHarness()..setUp({});
    harness.server
      ..reply('/v1/people/${MemberScreenHarness.person.personRef}/days', [
        const FakeCoreReply(200, {
          'items': [
            {'day': markedDay, 'complete': true, 'marked': true},
          ],
        }),
      ])
      ..reply(dayPath(), [dayWith(1)])
      // The card's own read, when the page opens, then the day's.
      ..reply(harness.answersPath, [
        answers('2026-11-30', words: 'من يوم تاني', next: 'two'),
      ]);
  });

  tearDown(defaultTearDown);

  Finder wordsUnder(String itemKey) => find.descendant(
    of: find.byKey(MemberDaySheetKeys.questionFor(itemKey)),
    matching: find.byKey(FollowedAnswerTextKeys.words),
  );

  Future<void> pushAnotherPage(WidgetTester tester) async {
    Navigator.of(
      tester.element(find.byKey(ServantMemberScreenKeys.content)),
    ).push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
    await tester.pumpAndSettle();
  }

  Future<void> openPage(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await harness.pumpPage(tester);
  }

  group("A day's sheet on a member's page", () {
    testWidgets('opens with the marks while the answers are still on their '
        'way, then shows them', (tester) async {
      final later = Completer<FakeCoreReply>();
      harness
        ..useQuestions()
        ..server.reply(harness.answersPath, [
          answers('2026-11-30', words: 'من يوم تاني', next: 'two'),
          later.future,
        ]);
      await openPage(tester);

      await tapDay(tester);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(
        find.byKey(MemberDayQuestionRowKeys.nameFor(asked)),
        findsOneWidget,
      );
      expect(find.byKey(MemberDayAnswersStatusKeys.reading), findsOneWidget);

      later.complete(answers(markedDay));
      await tester.pumpAndSettle();
      await tester.tapKey(MemberDayQuestionRowKeys.nameFor(asked));

      expect(tester.widget<Text>(wordsUnder(asked)).data, 'طمنتني');
      expect(reads(), 2);
    });

    testWidgets('keeps the words read earlier of a question he has since '
        'cleared to itself', (tester) async {
      const cleared = 'q_0a1b2c3e';
      harness.useQuestions();
      harness.server
        ..reply(dayPath(), [
          FakeCoreReply(200, {
            'day': markedDay,
            'items': [question(asked, 1), question(cleared, 0)],
          }),
        ])
        ..reply(harness.answersPath, [
          answers(markedDay, keys: [asked, cleared]),
        ]);
      await openPage(tester);

      await tapDay(tester);
      await tester.pumpAndSettle();
      await tester.tapKey(MemberDayQuestionRowKeys.nameFor(cleared));

      expect(
        tester
            .widget<Text>(
              find.byKey(MemberDayQuestionRowKeys.answeredFor(cleared)),
            )
            .data,
        'لسه',
      );
      expect(
        find.byKey(MemberDayQuestionRowKeys.opensFor(cleared)),
        findsNothing,
      );
      expect(wordsUnder(cleared), findsNothing);
    });

    for (final (outcome, reply) in [
      ('arrives', null),
      ('fails', const FakeCoreReply.offline()),
    ]) {
      testWidgets('says nothing over another page when its day $outcome '
          'late', (tester) async {
        final later = Completer<FakeCoreReply>();
        harness.useQuestions();
        harness.server.reply(dayPath(), [later.future]);
        await openPage(tester);
        await tapDay(tester);
        await tester.pump();
        await pushAnotherPage(tester);

        later.complete(reply ?? dayWith(1));
        await tester.pumpAndSettle();

        expect(title(), findsNothing);
        expect(find.byType(SnackBar), findsNothing);
      });
    }

    testWidgets('reads nothing for a day with no answered question', (
      tester,
    ) async {
      harness.useQuestions();
      harness.server.reply(dayPath(), [dayWith(0)]);
      await openPage(tester);

      await tapDay(tester);
      await tester.pumpAndSettle();

      expect(title(), findsOneWidget);
      expect(reads(), 1);
    });

    testWidgets('without questions lists the marks and asks for no answer', (
      tester,
    ) async {
      await openPage(tester);

      await tapDay(tester);
      await tester.pumpAndSettle();

      expect(title(), findsOneWidget);
      expect(
        find.byKey(MemberDaySheetKeys.sectionFor(RuleItemSection.questions)),
        findsNothing,
      );
      expect(reads(), 0);
    });

    testWidgets('once questions are turned off under the open page lists the '
        'marks and asks for no answer', (tester) async {
      harness.useQuestions();
      await openPage(tester);
      harness.turnQuestionsOff();

      await tapDay(tester);
      await tester.pumpAndSettle();

      expect(title(), findsOneWidget);
      expect(
        find.byKey(MemberDaySheetKeys.sectionFor(RuleItemSection.questions)),
        findsNothing,
      );
      expect(reads(), 1);
    });

    testWidgets('does not open its late day over the page that says he may '
        'no longer see him', (tester) async {
      final later = Completer<FakeCoreReply>();
      harness.useQuestions();
      harness.server.reply(dayPath(), [later.future]);
      await openPage(tester);
      await tapDay(tester);
      await tester.pump();
      harness.server.reply(harness.summaryPath, [
        FakeCoreReply.error(403, 'forbidden'),
      ]);
      await tester.fling(
        find.byKey(ServantMemberContentKeys.tree),
        const Offset(0, 1200),
        1000,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(ServantMemberScreenKeys.loadFailed), findsOneWidget);

      later.complete(dayWith(1));
      await tester.pumpAndSettle();

      expect(title(), findsNothing);
    });

    testWidgets('is one sheet for a second tap', (tester) async {
      harness.useQuestions();
      harness.server.reply(harness.answersPath, [answers(markedDay)]);
      await openPage(tester);

      await tapDay(tester);
      await tapDay(tester);
      await tester.pumpAndSettle();

      expect(title(), findsOneWidget);
    });

    testWidgets('closed while a page is on its way asks for no further one', (
      tester,
    ) async {
      final later = Completer<FakeCoreReply>();
      harness
        ..useQuestions()
        ..server.reply(harness.answersPath, [
          answers('2026-11-30', next: 'two'),
          later.future,
          answers(markedDay),
        ]);
      await openPage(tester);
      await tapDay(tester);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      Navigator.of(tester.element(title())).pop();
      await tester.pump(const Duration(seconds: 1));
      later.complete(answers('2026-11-29', next: 'three'));
      await tester.pumpAndSettle();

      expect(title(), findsNothing);
      expect(reads(), 2);
      expect(tester.takeException(), isNull);
    });
  });
}
