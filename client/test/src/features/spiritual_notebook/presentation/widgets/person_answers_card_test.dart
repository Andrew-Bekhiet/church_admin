import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/followed_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/person_answers_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  setUpAll(() => initializeDateFormatting('ar_EG'));

  FollowedAnswer answer(int day, {String? text = 'طمنتني'}) => FollowedAnswer(
    personRef: '',
    day: '2026-12-$day',
    itemKey: 'q_00000001',
    questionText: 'اتعلمت إيه؟',
    isShared: text != null,
    text: text,
  );

  Future<void> pump(
    WidgetTester tester,
    PersonAnswersState state, {
    VoidCallback? onRetry,
    VoidCallback? onOpenAll,
    Brightness brightness = Brightness.light,
  }) => SpiritualNotebookTestApp.pump(
    tester,
    SingleChildScrollView(
      child: PersonAnswersCard(
        state: state,
        onRetry: onRetry ?? () {},
        onOpenAll: onOpenAll ?? () {},
      ),
    ),
    brightness: brightness,
  );

  String? noteOf(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(PersonAnswersCardKeys.note)).data;

  group('PersonAnswersCard', () {
    testWidgets('shows the last three answers that have words', (
      tester,
    ) async {
      await pump(
        tester,
        PersonAnswersLoaded(
          answers: [
            answer(22, text: null),
            answer(21),
            answer(20),
            answer(19),
            answer(18),
          ],
        ),
      );

      expect(
        [
          for (final day in [22, 21, 20, 19, 18])
            if (find
                .byKey(
                  PersonAnswersCardKeys.answerFor('2026-12-$day', 'q_00000001'),
                )
                .evaluate()
                .isNotEmpty)
              day,
        ],
        [21, 20, 19],
      );
    });

    for (final (what, answers, next, words) in [
      ('he never answered', 0, null, 'لسه مجاوبش على أسئلة.'),
      (
        'no answer read has words for this reader',
        1,
        null,
        'مفيش كلام إجابات ظاهر ليك هنا.',
      ),
      (
        'there are answers not read yet',
        0,
        'two',
        'مفيش كلام إجابات ظاهر ليك هنا.',
      ),
    ]) {
      testWidgets('says «$words» when $what', (tester) async {
        await pump(
          tester,
          PersonAnswersLoaded(
            answers: [for (var i = 0; i < answers; i++) answer(21, text: null)],
            nextCursor: next,
          ),
        );

        expect(noteOf(tester), words);
      });
    }

    testWidgets('opens all his answers', (tester) async {
      int opened = 0;
      await pump(
        tester,
        PersonAnswersLoaded(answers: [answer(21)]),
        onOpenAll: () => opened++,
      );

      await tester.tap(find.byKey(PersonAnswersCardKeys.all));

      expect(opened, 1);
    });

    for (final (what, state) in [
      ('loading', const PersonAnswersLoading()),
      ('hidden', const PersonAnswersHidden()),
    ]) {
      testWidgets('takes no room while $what', (tester) async {
        await pump(tester, state);

        expect(find.byKey(PersonAnswersCardKeys.self), findsNothing);
      });
    }

    testWidgets('offers to try again when the read failed', (tester) async {
      int retried = 0;
      await pump(
        tester,
        const PersonAnswersLoadFailed(CoreNetworkException(message: 'off')),
        onRetry: () => retried++,
      );

      await tester.tap(find.byKey(PersonAnswersCardKeys.retry));

      expect(retried, 1);
    });

    testWidgets('keeps the line, its button off, while trying again', (
      tester,
    ) async {
      int retried = 0;
      await pump(
        tester,
        const PersonAnswersRetrying(CoreNetworkException(message: 'off')),
        onRetry: () => retried++,
      );

      await tester.tap(find.byKey(PersonAnswersCardKeys.retry));

      expect(retried, 0);
    });

    testWidgets('offers no second try to a reader who may not follow him', (
      tester,
    ) async {
      await pump(
        tester,
        const PersonAnswersLoadFailed(CoreForbiddenException(message: 'no')),
      );

      expect(find.byKey(PersonAnswersCardKeys.retry), findsNothing);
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

        await pump(
          tester,
          PersonAnswersLoaded(answers: [answer(21, text: 'كلمة ' * 40)]),
          brightness: brightness,
        );

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      });
    }
  });
}
