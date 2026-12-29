import 'dart:async';

import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/encouragement_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/person_answers_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_level_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_level_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_week_strip.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_week_strip_day.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/member_screen_harness.dart';
import '../../support/tap_key.dart';

/// What a member's page shows while the Core has not answered.
void main() {
  const day = '2026-12-09';

  late MemberScreenHarness harness;

  setUp(() {
    harness = MemberScreenHarness()
      ..setUp(const {
        UserPermission.readAllData,
        UserPermission.writeAllData,
        UserPermission.manageAllUsers,
      });
    harness.server.reply('/v1/people/person-1/days', [
      const FakeCoreReply(200, {
        'items': [
          {'day': day, 'complete': true, 'marked': true},
        ],
      }),
    ]);
  });
  tearDown(defaultTearDown);

  Future<void> show(WidgetTester tester, Key key) async {
    await tester.scrollUntilVisible(
      find.byKey(key),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byKey(key));
    await tester.pump();
  }

  for (final succeeds in [true, false]) {
    final end = succeeds ? 'the Core answers' : 'the Core fails';

    testWidgets('the retry of the answers turns and asks once until $end', (
      tester,
    ) async {
      final answer = Completer<FakeCoreReply>();
      final second = Completer<FakeCoreReply>();
      harness.useQuestions();
      harness.server.reply(harness.answersPath, [answer.future, second.future]);
      await harness.pumpPage(tester);
      answer.complete(const FakeCoreReply.offline());
      await tester.pumpAndSettle();
      await show(tester, PersonAnswersCardKeys.retry);
      final spinner = find.byKey(PersonAnswersCardKeys.retryProgress);

      await tester.tap(find.byKey(PersonAnswersCardKeys.retry));
      await tester.pump();
      await tester.tap(
        find.byKey(PersonAnswersCardKeys.retry),
        warnIfMissed: false,
      );
      await tester.pump();

      expect(spinner, findsOneWidget);

      second.complete(
        succeeds
            ? const FakeCoreReply(200, {'items': <Object>[]})
            : const FakeCoreReply.offline(),
      );
      await tester.pumpAndSettle();

      expect(spinner, findsNothing);
      expect(harness.server.requestsTo(harness.answersPath), hasLength(2));
    });

    testWidgets('«ابعتله تشجيع» turns and sends once until $end', (
      tester,
    ) async {
      final answer = Completer<FakeCoreReply>();
      const path = '/v1/cohorts/cohort-1/encourage';
      harness.server.reply(path, [answer.future]);
      await harness.pumpPage(tester);
      await tester.tapKey(ServantMemberContentKeys.encourageButton);
      await tester.tap(find.byKey(EncouragementSheetKeys.presetFor(0)));
      await tester.tap(find.byKey(EncouragementSheetKeys.sendButton));
      await tester.pump(const Duration(seconds: 1));

      final spinner = find.byKey(ServantMemberContentKeys.encourageProgress);
      expect(spinner, findsOneWidget);
      await tester.tap(
        find.byKey(ServantMemberContentKeys.encourageButton),
        warnIfMissed: false,
      );
      await tester.pump(const Duration(seconds: 1));

      expect(find.byKey(EncouragementSheetKeys.sendButton), findsNothing);

      answer.complete(
        succeeds
            ? const FakeCoreReply(200, {
                'sent': ['person-1'],
                'skipped': <Object>[],
              })
            : const FakeCoreReply.offline(),
      );
      await tester.pumpAndSettle();

      expect(spinner, findsNothing);
      expect(harness.server.requestsTo(path), hasLength(1));
    });

    testWidgets('the level card turns and saves once until $end', (
      tester,
    ) async {
      final answer = Completer<FakeCoreReply>();
      harness.server.reply(harness.levelPath, [answer.future]);
      await harness.pumpPage(tester);
      await tester.tapKey(ServantLevelCardKeys.edit);
      await tester.tap(find.byKey(ServantLevelDialogKeys.saveButton));
      await tester.pump(const Duration(seconds: 1));

      final spinner = find.byKey(ServantLevelCardKeys.savingProgress);
      expect(spinner, findsOneWidget);
      expect(find.byKey(ServantLevelCardKeys.saving), findsOneWidget);
      await tester.tap(
        find.byKey(ServantLevelCardKeys.edit),
        warnIfMissed: false,
      );
      await tester.pump(const Duration(seconds: 1));

      expect(find.byKey(ServantLevelDialogKeys.saveButton), findsNothing);

      answer.complete(
        succeeds
            ? const FakeCoreReply(200, {
                'level': 1,
                'part': 1,
                'level_since': day,
              })
            : const FakeCoreReply.offline(),
      );
      await tester.pumpAndSettle();

      expect(spinner, findsNothing);
      expect(harness.server.requestsTo(harness.levelPath), hasLength(1));
    });

    testWidgets('a picked day of the week turns and is read once until $end', (
      tester,
    ) async {
      final answer = Completer<FakeCoreReply>();
      const path = '/v1/people/person-1/days/$day';
      harness.server.reply(path, [answer.future]);
      await harness.pumpPage(tester);
      final picked = ServantWeekStripKeys.dayFor(day);
      await show(tester, picked);
      final spinner = find.byKey(ServantWeekStripDayKeys.progressFor(day));
      final size = tester.getSize(find.byKey(picked));

      await tester.tap(find.byKey(picked));
      await tester.pump();
      await tester.tap(find.byKey(picked), warnIfMissed: false);
      await tester.pump();

      expect(spinner, findsOneWidget);
      expect(tester.getSize(find.byKey(picked)), size);

      answer.complete(
        succeeds
            ? const FakeCoreReply(200, {'day': day, 'items': <Object>[]})
            : const FakeCoreReply.offline(),
      );
      await tester.pumpAndSettle();

      expect(spinner, findsNothing);
      expect(harness.server.requestsTo(path), hasLength(1));
    });
  }
}
