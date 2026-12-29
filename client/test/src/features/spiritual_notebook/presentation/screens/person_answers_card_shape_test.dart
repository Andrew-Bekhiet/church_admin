import 'dart:async';

import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/person_answers_card.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/member_screen_harness.dart';

/// The shape of the answers card on a member's page while they are read.
void main() {
  late MemberScreenHarness harness;

  setUp(
    () => harness = MemberScreenHarness()
      ..setUp(const {
        UserPermission.readAllData,
        UserPermission.writeAllData,
        UserPermission.manageAllUsers,
      }),
  );
  tearDown(defaultTearDown);

  final shape = find.byKey(PersonAnswersCardKeys.loading);

  testWidgets('holds its place while the answers are read, then shows '
      'them', (tester) async {
    final answer = Completer<FakeCoreReply>();
    harness.useQuestions();
    harness.server.reply(harness.answersPath, [answer.future]);

    await harness.pumpPage(tester);
    await tester.scrollUntilVisible(
      shape,
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(shape, findsOneWidget);
    expect(find.byKey(PersonAnswersCardKeys.self), findsNothing);

    answer.complete(const FakeCoreReply(200, {'items': <Object>[]}));
    await tester.pumpAndSettle();

    expect(shape, findsNothing);
    expect(find.byKey(PersonAnswersCardKeys.self), findsOneWidget);
  });

  testWidgets('never shows while questions are off', (tester) async {
    await harness.pumpPage(tester);

    expect(shape, findsNothing);
  });

  testWidgets('leaves its place to the failure when they cannot be read', (
    tester,
  ) async {
    harness.useQuestions();
    harness.server.reply(harness.answersPath, [
      const FakeCoreReply.offline(),
    ]);

    await harness.pumpPage(tester);

    expect(shape, findsNothing);
  });
}
