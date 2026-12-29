import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../core/services/router/support/app_routing_harness.dart';
import '../../support/fake_core_server.dart';
import '../../support/tap_key.dart';

void main() {
  testWidgets('«تمام» closes it with what was changed, without asking', (
    tester,
  ) async {
    final server = FakeCoreServer()
      ..reply('/v1/rule-questions', const [
        FakeCoreReply(200, {
          'items': [
            {'key': 'q_00000001', 'text': 'أكتر آية عجبتك'},
          ],
          'suggestions': <Object>[],
        }),
      ]);
    final harness = AppRoutingHarness()
      ..extraOverrides = [
        coreQuestionsApiProvider.overrideWithValue(
          CoreQuestionsApi(http: server.httpClient),
        ),
      ]
      ..signIn(AppRoutingHarness.approvedUser());
    await harness.pump(tester);
    final week = RuleWeek.of(const []);
    StandingQuestionsChanges? changes;
    unawaited(
      harness.router.router
          .pushForResult<StandingQuestionsChanges>(
            StandingQuestionsRoute(
              saved: week,
              week: week,
              oldAnswers: OldAnswersNotes(
                weekBeforeChange: week,
                from: const CairoDay(year: 2026, month: 12, day: 10),
                today: const CairoDay(year: 2026, month: 12, day: 10),
              ),
            ),
          )
          .then((closedWith) => changes = closedWith),
    );
    await harness.settle(tester);

    await tester.tapKey(StandingQuestionCardKeys.toggleFor('q_00000001'));
    await tester.tapKey(StandingQuestionsScreenKeys.done);
    await harness.settle(tester);

    expect(changes?.edits, hasLength(1));
    expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsNothing);
    expect(find.byKey(StandingQuestionsScreenKeys.done), findsNothing);
  });
}
