import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/person_directory_resolver.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/cohort_answers_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/cohort_answers_day_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/followed_answer_text.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/pump_spiritual_notebook.dart';

class MockPersonDirectoryResolver extends Mock
    implements PersonDirectoryResolver {}

void main() {
  const path = '/v1/cohorts/cohort-1/answers';
  const cohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const question = CohortQuestion(
    key: 'q_00000001',
    question: RuleQuestion(
      text: 'إيه اللي اتعلمته النهارده؟',
      answerKind: AnswerKind.text,
      visibility: AnswerVisibility.shared,
      countsInPoints: true,
    ),
    weekdays: {CoreWeekday.sunday, CoreWeekday.tuesday},
    ruleId: 'rule-1',
    cohortName: 'رابعة',
  );
  final tuesdayNoon = Clock.fixed(DateTime.utc(2026, 12, 22, 10));

  late FakeCoreServer server;

  FakeCoreReply answers({
    int answered = 0,
    int shared = 0,
    int notYet = 0,
    List<Map<String, Object?>> items = const [],
  }) => FakeCoreReply(200, {
    'day': '2026-12-22',
    'counts': {'answered': answered, 'shared': shared, 'not_yet': notYet},
    'items': items,
  });

  setUpAll(() async {
    registerFallbackValue(<String>[]);
    await initializeDateFormatting('ar_EG');
  });

  setUp(() {
    server = FakeCoreServer();
    final resolver = MockPersonDirectoryResolver();
    when(() => resolver.resolveAll(any())).thenAnswer(
      (_) async => const {
        '5512': ResolvedPersonInfo(personRef: '5512', displayName: 'ماركو'),
      },
    );
    initGlobalProviderContainer([
      coreQuestionsApiProvider.overrideWithValue(
        CoreQuestionsApi(http: server.httpClient),
      ),
      personDirectoryResolverProvider.overrideWithValue(resolver),
    ]);
  });

  tearDown(defaultTearDown);

  Future<void> open(
    WidgetTester tester, {
    Brightness brightness = Brightness.light,
  }) => withClock(tuesdayNoon, () async {
    await SpiritualNotebookTestApp.pump(
      tester,
      const CohortAnswersScreen(cohort: cohort, question: question),
      brightness: brightness,
    );
    await tester.pumpAndSettle();
  });

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  Finder inRowOf(String personRef, Key key) => find.descendant(
    of: find.byKey(CohortAnswersScreenKeys.answerFor(personRef)),
    matching: find.byKey(key),
  );

  group('CohortAnswersScreen', () {
    for (final (answered, shared, notYet, words) in [
      (0, 0, 0, 'محدش جاوب، مفيش إجابة ظاهرة ليك، محدش فاضل'),
      (1, 1, 1, 'جاوب واحد، إجابة واحدة ظاهرة ليك، لسه واحد'),
      (2, 2, 2, 'جاوب اتنين، إجابتين ظاهرين ليك، لسه اتنين'),
      (5, 3, 10, 'جاوبوا ٥، ٣ إجابات ظاهرة ليك، لسه ١٠'),
      (14, 11, 25, 'جاوبوا ١٤، ١١ إجابة ظاهرة ليك، لسه ٢٥'),
    ]) {
      testWidgets('counts $answered, $shared and $notYet in words', (
        tester,
      ) async {
        server.reply(path, [
          answers(answered: answered, shared: shared, notYet: notYet),
        ]);

        await open(tester);

        expect(textOf(tester, CohortAnswersScreenKeys.counts), words);
      });
    }

    testWidgets('shows a shared answer with its verse under the name', (
      tester,
    ) async {
      server.reply(path, [
        answers(
          items: [
            {
              'person_ref': '5512',
              'question_text': 'إيه اللي اتعلمته النهارده؟',
              'shared': true,
              'text': 'طمنتني',
              'verse': {
                'book': 'ps',
                'book_name': 'مزامير',
                'chapter': 23,
                'verse': 4,
              },
            },
          ],
        ),
      ]);

      await open(tester);

      expect(
        tester.widget<Text>(inRowOf('5512', CohortAnswersScreenKeys.name)).data,
        'ماركو',
      );
      expect(
        tester.widget<Text>(inRowOf('5512', FollowedAnswerTextKeys.words)).data,
        'طمنتني',
      );
      expect(
        tester.widget<Text>(inRowOf('5512', FollowedAnswerTextKeys.verse)).data,
        'مزامير ٢٣: ٤',
      );
      expect(
        inRowOf('5512', FollowedAnswerTextKeys.questionThen),
        findsNothing,
      );
    });

    testWidgets('says of an answer without words only that they are not shown '
        'to this reader', (tester) async {
      server.reply(path, [
        answers(
          items: [
            {'person_ref': '5512', 'shared': false},
          ],
        ),
      ]);

      await open(tester);

      expect(
        tester.widget<Text>(inRowOf('5512', FollowedAnswerTextKeys.words)).data,
        'جاوب، وكلام الإجابة مش ظاهر ليك',
      );
    });

    testWidgets('puts an answer under the question as it was when it has been '
        'edited since', (tester) async {
      server.reply(path, [
        answers(
          items: [
            {
              'person_ref': '5512',
              'question_text': 'اتعلمت إيه؟',
              'shared': true,
              'text': 'الصبر',
            },
          ],
        ),
      ]);

      await open(tester);

      expect(
        tester
            .widget<Text>(
              inRowOf('5512', FollowedAnswerTextKeys.questionThen),
            )
            .data,
        'السؤال وقتها: اتعلمت إيه؟',
      );
    });

    for (final (personRef, name) in [
      ('core:9', 'انضم من الأبلكيشن'),
      ('7001', 'اسمه مش متاح'),
    ]) {
      testWidgets('calls $personRef without a name «$name»', (tester) async {
        server.reply(path, [
          answers(
            items: [
              {'person_ref': personRef},
            ],
          ),
        ]);

        await open(tester);

        expect(
          tester
              .widget<Text>(inRowOf(personRef, CohortAnswersScreenKeys.name))
              .data,
          name,
        );
      });
    }

    testWidgets('«يوم بعد» is off on today and on after «يوم قبل»', (
      tester,
    ) async {
      server.reply(path, [answers()]);
      await open(tester);

      TextButton after() => tester.widget(
        find.byKey(CohortAnswersDayBarKeys.dayAfter),
      );

      expect(after().enabled, isFalse);
      expect(textOf(tester, CohortAnswersDayBarKeys.day), 'النهارده');

      await withClock(tuesdayNoon, () async {
        await tester.tap(find.byKey(CohortAnswersDayBarKeys.dayBefore));
        await tester.pumpAndSettle();
      });

      expect(after().enabled, isTrue);
      expect(textOf(tester, CohortAnswersDayBarKeys.day), 'يوم الأحد');
    });

    for (final (status, code, words) in [
      (
        404,
        'not_found',
        'السؤال ده مبقاش في قانون شغال، فإجاباته مش بتظهر.',
      ),
      (403, 'forbidden', 'ليست لديك صلاحية لتنفيذ العملية دي.'),
      (403, 'feature_disabled', 'الميزة دي مش مفعّلة حالياً.'),
    ]) {
      testWidgets('says why on $code, without offering to try again', (
        tester,
      ) async {
        server.reply(path, [FakeCoreReply.error(status, code)]);

        await open(tester);

        expect(
          tester
              .widget<CoreStatusView>(
                find.byKey(CohortAnswersScreenKeys.loadFailed),
              )
              .subtitle,
          words,
        );
        expect(find.byKey(CoreStatusViewKeys.action), findsNothing);
      });
    }

    testWidgets('offers to try again after a failure, and then shows the '
        'answers', (tester) async {
      server.reply(path, [
        const FakeCoreReply.offline(),
        answers(notYet: 3),
      ]);
      await open(tester);

      await tester.tap(find.byKey(CoreStatusViewKeys.action));
      await tester.pumpAndSettle();

      expect(find.byKey(CohortAnswersScreenKeys.counts), findsOneWidget);
    });

    testWidgets('a pull reads the day again', (tester) async {
      server.reply(path, [answers(notYet: 3), answers(notYet: 4)]);
      await open(tester);

      await tester.fling(
        find.byKey(CohortAnswersScreenKeys.list),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();

      expect(
        textOf(tester, CohortAnswersScreenKeys.counts),
        'محدش جاوب، مفيش إجابة ظاهرة ليك، لسه ٤',
      );
    });

    for (final brightness in Brightness.values) {
      testWidgets('fits a 320 wide phone with text twice the size, readable '
          'in ${brightness.name}', (tester) async {
        tester.view
          ..physicalSize = const Size(320, 700)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(
          tester.platformDispatcher.clearTextScaleFactorTestValue,
        );
        server.reply(path, [
          answers(
            answered: 14,
            shared: 11,
            notYet: 25,
            items: [
              {
                'person_ref': '5512',
                'question_text': 'سؤال قديم طويل جدا ${'كلمة ' * 30}',
                'shared': true,
                'text': 'إجابة طويلة ${'كلمة ' * 60}',
              },
            ],
          ),
        ]);

        await open(tester, brightness: brightness);

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      });
    }
  });
}
