import 'dart:async';

import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/widgets/ca_error_dialog.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/object_delete_button.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/object_save_button.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/object_save_progress_message.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/discard_changes_dialog.dart';
import 'package:church_admin/src/features/places/domain/area_edit/area_edit_intent.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql/client.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shown_texts.dart';
import '../../../../../utils.dart';
import '../../../../entity_kit/presentation/screens/edit_object/edit_object_screen_harness.dart';

void main() {
  const storedArea = Area(id: 'shubra', name: 'شبرا');

  late EditObjectScreenHarness harness;

  setUp(() {
    harness = EditObjectScreenHarness()..install();
  });

  tearDown(defaultTearDown);

  testWidgets('opening the route without an intent edits a blank new area', (
    tester,
  ) async {
    await harness.open(tester, const EditAreaRoute());

    expect(find.byKey(ObjectSaveButtonKeys.saveButton), findsOneWidget);
    expect(find.byKey(ObjectDeleteButtonKeys.deleteButton), findsNothing);
  });

  testWidgets('saving a new area creates it and opens its details', (
    tester,
  ) async {
    await harness.open(tester, const EditAreaRoute());

    await tester.enterText(harness.nameField, 'المعادي');
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    final created = harness.areasDAO.createdObjects.single;
    expect(created.name, 'المعادي');
    expect(
      harness.routeStack.last,
      ViewAreaRoute(id: created.id, area: created),
    );
  });

  testWidgets('saving without a name shows why and saves nothing', (
    tester,
  ) async {
    await harness.open(tester, const EditAreaRoute());

    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(tester.errorIn(harness.nameField), 'برجاء إدخال الاسم');
    expect(harness.areasDAO.createdObjects, isEmpty);
  });

  testWidgets('saving an existing area goes back to the previous screen', (
    tester,
  ) async {
    await harness.open(
      tester,
      const EditAreaRoute(intent: UpdateArea(area: storedArea)),
    );

    await tester.enterText(harness.nameField, 'شبرا الخيمة');
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(harness.areasDAO.updates.single.editedObject.name, 'شبرا الخيمة');
    expect(harness.routeStack, [const HomeScreenRoute()]);
  });

  testWidgets('a failed save reports the names of the changed fields without '
      'their values, and stays on the editor', (tester) async {
    harness.areasDAO.saveError = Exception('offline');
    await harness.open(
      tester,
      const EditAreaRoute(intent: UpdateArea(area: storedArea)),
    );

    await tester.enterText(harness.nameField, 'شبرا الخيمة');
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(harness.logging.reportedErrors.single.data, {
      'objectType': 'Area',
      'objectId': storedArea.id,
      'changedFields': ['name'],
    });
    expect(find.byType(CAErrorDialog), findsOneWidget);
  });

  testWidgets('a save the server refused says so in Arabic with its code, and '
      'reports the error itself', (tester) async {
    final refusal = OperationException(
      graphqlErrors: const [
        GraphQLError(
          message: 'check constraint of an update permission has failed',
          extensions: {'code': 'permission-error'},
        ),
      ],
    );
    harness.areasDAO.saveError = refusal;
    await harness.open(
      tester,
      const EditAreaRoute(intent: UpdateArea(area: storedArea)),
    );

    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(CAErrorDialogKeys.message)).data,
      'تعذر حفظ التغيير، ربما حُذفت هذه البيانات أو لم تعد لديك صلاحية تعديلها\n'
      'كود الخطأ: permission-error',
    );
    expect(harness.logging.reportedErrors.single.error, refusal);
  });

  testWidgets('a save that failed without a refusal shows no code', (
    tester,
  ) async {
    harness.areasDAO.saveError = Exception('offline');
    await harness.open(
      tester,
      const EditAreaRoute(intent: UpdateArea(area: storedArea)),
    );

    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(CAErrorDialogKeys.message)).data,
      'Exception: offline',
    );
  });

  group('leaving', () {
    testWidgets('after an edit asks to discard it', (tester) async {
      await harness.open(
        tester,
        const EditAreaRoute(intent: UpdateArea(area: storedArea)),
      );

      await tester.enterText(harness.nameField, 'شبرا الخيمة');
      await harness.pressBack(tester);

      expect(find.byType(DiscardChangesDialog), findsOneWidget);
    });

    testWidgets('without edits goes straight back', (tester) async {
      await harness.open(
        tester,
        const EditAreaRoute(intent: UpdateArea(area: storedArea)),
      );

      await harness.pressBack(tester);

      expect(harness.routeStack, [const HomeScreenRoute()]);
    });

    testWidgets('without edits lets the back gesture preview the page below', (
      tester,
    ) async {
      await harness.open(
        tester,
        const EditAreaRoute(intent: UpdateArea(area: storedArea)),
      );

      expect(
        ModalRoute.of(tester.element(harness.nameField))?.popDisposition,
        RoutePopDisposition.pop,
      );
    });

    testWidgets(
      'after an edit holds the back gesture for the discard question',
      (
        tester,
      ) async {
        await harness.open(
          tester,
          const EditAreaRoute(intent: UpdateArea(area: storedArea)),
        );

        await tester.enterText(harness.nameField, 'شبرا الخيمة');
        await tester.pump();

        expect(
          ModalRoute.of(tester.element(harness.nameField))?.popDisposition,
          RoutePopDisposition.doNotPop,
        );
      },
    );
  });

  testWidgets('while deleting the message says so', (tester) async {
    final deleteGate = harness.areasDAO.deleteGate = Completer<void>();
    await harness.open(
      tester,
      const EditAreaRoute(intent: UpdateArea(area: storedArea)),
      withPageBelow: true,
    );

    await tester.tap(find.byKey(ObjectDeleteButtonKeys.deleteButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(
      tester.textIn(find.byKey(ObjectSaveProgressMessageKeys.message)),
      'جار الحذف ...',
    );
    deleteGate.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('confirming the deletion deletes the area and leaves its page', (
    tester,
  ) async {
    await harness.open(
      tester,
      const EditAreaRoute(intent: UpdateArea(area: storedArea)),
      withPageBelow: true,
    );

    await tester.tap(find.byKey(ObjectDeleteButtonKeys.deleteButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
    await tester.pumpAndSettle();

    expect(harness.areasDAO.deletedIds, [storedArea.id]);
    expect(harness.routeStack, [const HomeScreenRoute()]);
  });

  testWidgets('a failed deletion reports only the area type and ID', (
    tester,
  ) async {
    harness.areasDAO.deleteError = Exception('offline');
    await harness.open(
      tester,
      const EditAreaRoute(intent: UpdateArea(area: storedArea)),
    );

    await tester.tap(find.byKey(ObjectDeleteButtonKeys.deleteButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
    await tester.pumpAndSettle();

    expect(harness.logging.reportedErrors.single.data, {
      'objectType': 'Area',
      'objectId': storedArea.id,
    });
  });

  testWidgets("the area's color leaves the screen in the app's theme", (
    tester,
  ) async {
    await harness.open(
      tester,
      EditAreaRoute(
        intent: UpdateArea(area: storedArea.copyWith(color: Colors.purple)),
      ),
    );

    expect(
      Theme.of(tester.element(harness.nameField)).colorScheme.primary,
      ThemingService.getDefault(
        isDark: false,
        greatFeastTheme: false,
      ).colorScheme.primary,
    );
  });
}
