import 'dart:async';

import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/standing_questions_changes.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/standing_questions_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/old_answers_notes.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/standing_question_card.dart';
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
