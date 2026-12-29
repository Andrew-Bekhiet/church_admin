import 'dart:async';

import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_level_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_level_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_content.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../utils.dart';
import '../../support/choose_first_level.dart';
import '../../support/fake_core_server.dart';
import '../../support/member_screen_harness.dart';
import '../../support/tap_key.dart';

void main() {
  const person = MemberScreenHarness.person;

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

  group('his level', () {
    const levelSince = '2026-12-09';
    const savedLevel = FakeCoreReply(200, {
      'level': 1,
      'part': 1,
      'level_since': levelSince,
    });

    final programWithNamedLevels = ProgramCatalog.fromJson(const {
      'levels': {
        'count': 8,
        'parts_per_level': 3,
        'names': ['البداية'],
      },
    });

    Future<void> openDialog(WidgetTester tester) async {
      await harness.pumpPage(tester);
      await tester.tapKey(ServantLevelCardKeys.edit);
    }

    String? snackBarText(WidgetTester tester) =>
        tester.widget<Text>(find.byKey(ServantMemberScreenKeys.outcome)).data;

    testWidgets('a saved level says from which day it starts, left to right', (
      tester,
    ) async {
      harness.server.reply(harness.levelPath, [savedLevel]);
      await openDialog(tester);
      await tester.tapKey(ServantLevelDialogKeys.saveButton);

      expect(
        snackBarText(tester),
        'تم تحديث المستوى ويبدأ من ${levelSince.leftToRightDate}',
      );
    });

    testWidgets('a refused level says why', (
      tester,
    ) async {
      harness.server.reply(harness.levelPath, [
        FakeCoreReply.error(403, 'forbidden'),
      ]);
      await openDialog(tester);
      await tester.tapKey(ServantLevelDialogKeys.saveButton);

      expect(
        snackBarText(tester),
        'ليست لديك صلاحية تعديل القانون والمستوى',
      );
    });

    testWidgets('a second activation of «تعديل» opens no second dialog', (
      tester,
    ) async {
      await harness.pumpPage(tester);
      await tester.ensureVisible(find.byKey(ServantLevelCardKeys.edit));
      final edit = tester
          .widget<ButtonStyleButton>(find.byKey(ServantLevelCardKeys.edit))
          .onPressed;

      edit?.call();
      edit?.call();
      await tester.pumpAndSettle();

      expect(find.byKey(ServantLevelDialogKeys.saveButton), findsOneWidget);
    });

    testWidgets('a dialog answered after his page is gone saves nothing', (
      tester,
    ) async {
      await openDialog(tester);
      final dialog = tester.element(
        find.byKey(ServantLevelDialogKeys.saveButton),
      );
      Navigator.of(dialog).removeRouteBelow(ModalRoute.of(dialog)!);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(ServantLevelDialogKeys.saveButton));
      await tester.pumpAndSettle();

      expect(harness.server.requestsTo(harness.levelPath), isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('while it is saved the card says so and «تعديل» is off', (
      tester,
    ) async {
      final answer = Completer<FakeCoreReply>();
      harness.server.reply(harness.levelPath, [answer.future]);
      await openDialog(tester);
      await tester.tap(find.byKey(ServantLevelDialogKeys.saveButton));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(ServantLevelCardKeys.edit));
      await tester.pumpAndSettle();

      expect(find.byKey(ServantLevelCardKeys.saving), findsOneWidget);
      expect(find.byKey(ServantLevelDialogKeys.saveButton), findsNothing);
      answer.complete(savedLevel);
      await tester.pumpAndSettle();
    });

    testWidgets('a servant who may not set it is offered no «تعديل»', (
      tester,
    ) async {
      harness.signIn(const {});

      await harness.pumpPage(tester);

      expect(find.byKey(ServantLevelCardKeys.self), findsOneWidget);
      expect(find.byKey(ServantLevelCardKeys.edit), findsNothing);
    });

    void useUnlinked() => harness.server.reply(harness.summaryPath, [
      FakeCoreReply(200, {'person_ref': person.personRef, 'linked': false}),
    ]);

    Future<void> openUnlinkedDialog(WidgetTester tester) async {
      useUnlinked();
      await openDialog(tester);
    }

    testWidgets('one not activated has «تعديل» on his page, with no level '
        'known', (tester) async {
      useUnlinked();

      await harness.pumpPage(tester);

      expect(find.byKey(ServantLevelCardKeys.edit), findsOneWidget);
      expect(find.byKey(ServantLevelCardKeys.value), findsNothing);
    });

    testWidgets('one not activated is offered no «تعديل» without the '
        'permission', (tester) async {
      harness.signIn(const {});
      useUnlinked();

      await harness.pumpPage(tester);

      expect(find.byKey(ServantLevelCardKeys.self), findsOneWidget);
      expect(find.byKey(ServantLevelCardKeys.edit), findsNothing);
    });

    testWidgets('a person whose level is not known gets a level dialog with '
        'nothing chosen', (tester) async {
      await openUnlinkedDialog(tester);

      expect(
        tester
            .widget<ButtonStyleButton>(
              find.byKey(ServantLevelDialogKeys.saveButton),
            )
            .onPressed,
        isNull,
      );
    });

    testWidgets('while the level of one not activated is saved the card says '
        'so', (tester) async {
      final answer = Completer<FakeCoreReply>();
      harness.server.reply(harness.levelPath, [answer.future]);
      await openUnlinkedDialog(tester);
      await tester.chooseFirstLevel();

      await tester.tap(find.byKey(ServantLevelDialogKeys.saveButton));
      await tester.pumpAndSettle();

      expect(find.byKey(ServantLevelCardKeys.saving), findsOneWidget);
      answer.complete(const FakeCoreReply.offline());
      await tester.pumpAndSettle();
    });

    testWidgets('the level saved for one not activated shows and says from '
        'which day it starts', (tester) async {
      harness.server.reply(harness.levelPath, [savedLevel]);
      await openUnlinkedDialog(tester);
      await tester.chooseFirstLevel();

      await tester.tapKey(ServantLevelDialogKeys.saveButton);

      expect(find.byKey(ServantLevelCardKeys.value), findsOneWidget);
      expect(
        snackBarText(tester),
        'تم تحديث المستوى ويبدأ من ${levelSince.leftToRightDate}',
      );
    });

    testWidgets('a refused level of one not activated says why', (
      tester,
    ) async {
      harness.server.reply(harness.levelPath, [
        FakeCoreReply.error(403, 'forbidden'),
      ]);
      await openUnlinkedDialog(tester);
      await tester.chooseFirstLevel();

      await tester.tapKey(ServantLevelDialogKeys.saveButton);

      expect(
        snackBarText(tester),
        'ليست لديك صلاحية تعديل القانون والمستوى',
      );
      expect(find.byKey(ServantLevelCardKeys.edit), findsNothing);
    });

    testWidgets('after the Core forbids it the card offers no «تعديل»', (
      tester,
    ) async {
      harness.server.reply(harness.levelPath, [
        FakeCoreReply.error(403, 'forbidden'),
      ]);
      await openDialog(tester);
      await tester.tapKey(ServantLevelDialogKeys.saveButton);

      expect(find.byKey(ServantLevelCardKeys.edit), findsNothing);
    });

    testWidgets('a level the Core forbids reads his classes again', (
      tester,
    ) async {
      SpiritualNotebookBootstrapState bootstrapState = harness.bootstrap.state;
      when(() => harness.bootstrap.state).thenAnswer((_) => bootstrapState);
      when(() => harness.bootstrap.load(force: true)).thenAnswer((_) async {
        bootstrapState = SpiritualNotebookBootstrapLoaded(
          cohorts: const [MemberScreenHarness.classCohort],
          program: programWithNamedLevels,
        );
      });
      harness.server.reply(harness.levelPath, [
        FakeCoreReply.error(403, 'forbidden'),
      ]);
      await openDialog(tester);
      await tester.tapKey(ServantLevelDialogKeys.saveButton);
      await tester.pumpWidget(const SizedBox.shrink());
      await harness.pumpPage(tester);

      expect(
        tester.widget<Text>(find.byKey(ServantLevelCardKeys.value)).data,
        'البداية، الجزء ١',
      );
    });

    testWidgets('the dialog opens on his level and part', (tester) async {
      harness.server
        ..reply(harness.summaryPath, [
          FakeCoreReply(200, {
            'person_ref': person.personRef,
            'linked': true,
            'level': 2,
            'part': 3,
          }),
        ])
        ..reply(harness.levelPath, [savedLevel]);
      await openDialog(tester);
      await tester.tapKey(ServantLevelDialogKeys.saveButton);

      expect(
        harness.server.requestsTo(harness.levelPath).single.data,
        allOf(containsPair('level', 2), containsPair('part', 3)),
      );
    });

    testWidgets("the card reads the program's name for his level", (
      tester,
    ) async {
      harness.useProgram(programWithNamedLevels);

      await harness.pumpPage(tester);

      expect(
        tester.widget<Text>(find.byKey(ServantLevelCardKeys.value)).data,
        'البداية، الجزء ١',
      );
    });

    testWidgets('a refresh that fails keeps his page and says so', (
      tester,
    ) async {
      await harness.pumpPage(tester);
      harness.server.reply(harness.summaryPath, [
        const FakeCoreReply.offline(),
      ]);

      unawaited(
        tester
            .widget<ServantMemberContent>(find.byType(ServantMemberContent))
            .onRefresh(),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(ServantLevelCardKeys.self), findsOneWidget);
      expect(snackBarText(tester), 'تعذر تحميل بيانات المخدوم');
    });

    testWidgets('a level refused after a refresh replaced the page is said', (
      tester,
    ) async {
      final answer = Completer<FakeCoreReply>();
      harness.server.reply(harness.levelPath, [answer.future]);
      await openDialog(tester);
      await tester.tap(find.byKey(ServantLevelDialogKeys.saveButton));
      await tester.pumpAndSettle();
      harness.server.reply(harness.summaryPath, [
        FakeCoreReply(200, {'person_ref': person.personRef, 'linked': false}),
      ]);
      unawaited(
        tester
            .widget<ServantMemberContent>(find.byType(ServantMemberContent))
            .onRefresh(),
      );
      await tester.pumpAndSettle();

      answer.complete(FakeCoreReply.error(403, 'forbidden'));
      await tester.pumpAndSettle();

      expect(find.byKey(ServantMemberScreenKeys.unlinked), findsOneWidget);
      expect(snackBarText(tester), 'ليست لديك صلاحية تعديل القانون والمستوى');
    });
  });
}
