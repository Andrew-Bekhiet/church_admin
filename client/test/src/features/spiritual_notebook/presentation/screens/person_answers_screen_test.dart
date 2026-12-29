import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/person_answers_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/followed_answer_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/followed_answer_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/person_answers_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_core_server.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  const path = '/v1/people/person-1/answers';
  const person = ResolvedPersonInfo(
    personRef: 'person-1',
    displayName: 'ماركو سمير',
  );

  const cohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );

  late FakeCoreServer server;
  late PersonAnswersCubit answers;

  FakeCoreReply page(List<String> days, {String? next}) => FakeCoreReply(200, {
    'items': [
      for (final day in days)
        {
          'day': day,
          'question_text': 'اتعلمت إيه؟',
          'shared': true,
          'text': 'إجابة $day',
        },
    ],
    'next_cursor': ?next,
  });

  Finder answerOf(String day) =>
      find.byKey(PersonAnswersScreenKeys.answerFor(day, ''));

  setUpAll(() => initializeDateFormatting('ar_EG'));

  setUp(() {
    server = FakeCoreServer();
    answers = PersonAnswersCubit(
      personRef: 'person-1',
      questionsApi: CoreQuestionsApi(http: server.httpClient),
    );
  });

  tearDown(() => answers.close());

  Future<void> open(WidgetTester tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      PersonAnswersScreen(person: person, answers: answers),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pull(WidgetTester tester) async {
    await tester.fling(
      find.byKey(PersonAnswersScreenKeys.refresh),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
  }

  group('PersonAnswersScreen', () {
    testWidgets('shows each answer with its day, its question and its words', (
      tester,
    ) async {
      server.reply(path, [
        page(['2026-12-21']),
      ]);

      await open(tester);

      for (final (key, words) in [
        (FollowedAnswerCardKeys.day, '٢١ ديسمبر'),
        (FollowedAnswerCardKeys.question, 'اتعلمت إيه؟'),
        (FollowedAnswerTextKeys.words, 'إجابة 2026-12-21'),
      ]) {
        expect(
          tester
              .widget<Text>(
                find.descendant(
                  of: answerOf('2026-12-21'),
                  matching: find.byKey(key),
                ),
              )
              .data,
          words,
        );
      }
    });

    testWidgets('shows what the page before read, and what it reads shows '
        'there, asking for no page twice', (tester) async {
      server.reply(path, [
        page(['2026-12-21'], next: 'two'),
        page(['2026-12-14']),
      ]);
      unawaited(answers.load());
      final router = KaiselRouterConfig<AppRoute>(
        initial: const SettingsRoute(),
        builder: (context, route) =>
            route is SettingsRoute ? const Scaffold() : route.build(context),
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      final route = PersonAnswersRoute(
        cohort: cohort,
        person: person,
        answers: answers,
      );
      unawaited(router.router.push(route));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(PersonAnswersScreenKeys.more));
      await tester.pumpAndSettle();

      router.navigator?.pop();
      await tester.pumpAndSettle();
      unawaited(router.router.push(route));
      await tester.pumpAndSettle();

      expect(answerOf('2026-12-14'), findsOneWidget);
      expect(server.requestsTo(path), hasLength(2));
    });

    testWidgets('a reader refused on the list leaves the page nothing of what '
        'he read', (tester) async {
      server.reply(path, [
        page(['2026-12-21'], next: 'two'),
        FakeCoreReply.error(403, 'forbidden'),
      ]);
      await open(tester);

      await tester.tap(find.byKey(PersonAnswersScreenKeys.more));
      await tester.pumpAndSettle();
      await SpiritualNotebookTestApp.pump(
        tester,
        BlocBuilder<PersonAnswersCubit, PersonAnswersState>(
          bloc: answers,
          builder: (context, state) => PersonAnswersCard(
            state: state,
            onRetry: () {},
            onOpenAll: () {},
          ),
        ),
      );

      expect(
        find.byKey(PersonAnswersCardKeys.answerFor('2026-12-21', '')),
        findsNothing,
      );
      expect(find.byKey(PersonAnswersCardKeys.note), findsOneWidget);
    });

    testWidgets('keeps «إعادة المحاولة» while it tries, and asks once for two '
        'taps', (tester) async {
      final held = Completer<FakeCoreReply>();
      server.reply(path, [const FakeCoreReply.offline(), held.future]);
      await open(tester);

      await tester.tap(find.byKey(CoreStatusViewKeys.action));
      await tester.pump();
      await tester.tap(find.byKey(CoreStatusViewKeys.action));
      await tester.pump();
      held.complete(page(['2026-12-21']));
      await tester.pumpAndSettle();

      expect(server.requestsTo(path), hasLength(2));
    });

    testWidgets('«المزيد» adds the next page, and goes when there is no more', (
      tester,
    ) async {
      server.reply(path, [
        page(['2026-12-21'], next: 'two'),
        page(['2026-12-14']),
      ]);
      await open(tester);

      await tester.tap(find.byKey(PersonAnswersScreenKeys.more));
      await tester.pumpAndSettle();

      expect(answerOf('2026-12-14'), findsOneWidget);
      expect(find.byKey(PersonAnswersScreenKeys.more), findsNothing);
    });

    testWidgets('says beside «المزيد» why the next page did not come', (
      tester,
    ) async {
      server.reply(path, [
        page(['2026-12-21'], next: 'two'),
        const FakeCoreReply.offline(),
      ]);
      await open(tester);

      await tester.tap(find.byKey(PersonAnswersScreenKeys.more));
      await tester.pumpAndSettle();

      expect(
        tester.widget<Text>(find.byKey(PersonAnswersScreenKeys.moreError)).data,
        'مفيش اتصال بالإنترنت، جرّب تاني بعد شوية.',
      );
      expect(answerOf('2026-12-21'), findsOneWidget);
    });

    testWidgets('a pull that fails keeps the answers and says so', (
      tester,
    ) async {
      server.reply(path, [
        page(['2026-12-21']),
        const FakeCoreReply.offline(),
      ]);
      await open(tester);

      await pull(tester);

      expect(find.byKey(PersonAnswersScreenKeys.reloadError), findsOneWidget);
      expect(answerOf('2026-12-21'), findsOneWidget);
    });

    testWidgets('a pull on no answers reads again', (tester) async {
      server.reply(path, [
        page([]),
        page(['2026-12-21']),
      ]);
      await open(tester);
      expect(find.byKey(PersonAnswersScreenKeys.empty), findsOneWidget);

      await pull(tester);

      expect(answerOf('2026-12-21'), findsOneWidget);
    });

    testWidgets('says questions are off, not that there are no answers', (
      tester,
    ) async {
      server.reply(path, [FakeCoreReply.error(403, 'feature_disabled')]);

      await open(tester);

      expect(find.byKey(PersonAnswersScreenKeys.off), findsOneWidget);
      expect(find.byKey(PersonAnswersScreenKeys.empty), findsNothing);
    });

    testWidgets('offers to try again after a failure', (tester) async {
      server.reply(path, [
        const FakeCoreReply.offline(),
        page(['2026-12-21']),
      ]);
      await open(tester);

      await tester.tap(find.byKey(CoreStatusViewKeys.action));
      await tester.pumpAndSettle();

      expect(answerOf('2026-12-21'), findsOneWidget);
    });

    for (final brightness in Brightness.values) {
      testWidgets('fits a 320 wide phone with text twice the size, readable '
          'in ${brightness.name}', (tester) async {
        tester.view
          ..physicalSize = const Size(320, 420)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(
          tester.platformDispatcher.clearTextScaleFactorTestValue,
        );
        server.reply(path, [FakeCoreReply.error(403, 'feature_disabled')]);

        await SpiritualNotebookTestApp.pump(
          tester,
          PersonAnswersScreen(person: person, answers: answers),
          brightness: brightness,
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      });
    }
  });
}
