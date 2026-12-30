import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/ca_error_dialog.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/object_selection_dialog.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/object_selection_field.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../../fakes/fake_logging_service.dart';
import '../../../../../material_ui_test_app.dart';
import '../../../../../shown_texts.dart';
import '../../../../../utils.dart';

void main() {
  const newName = 'اسم جديد';
  const selectedValue = ValueKey(#selectedValue);

  late List<Person?> changes;

  late FakeLoggingService logging;

  setUp(() {
    logging = FakeLoggingService();
    changes = [];
    initGlobalProviderContainer([
      featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
      loggingServiceProvider.overrideWithValue(logging),
    ]);
  });

  tearDown(defaultTearDown);

  Future<void> createCustomNamed(
    WidgetTester tester,
    Future<Person> Function(String) onCreateCustom,
  ) async {
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: Scaffold(
          body: ObjectSelectionField<Person, Person?>(
            initialValue: null,
            dialogFieldLabel: 'مخدوم',
            listController: (search) => ViewableObjectListController(
              objectsPaginatableStream: PaginatableStream.simple(
                factory: (_) => Stream.value(
                  const PaginatableStreamResponse(data: <Person>[]),
                ),
              ),
              filterStream: search,
            ),
            builder: (context, state) => state.value == null
                ? null
                : Text(state.value!.name, key: selectedValue),
            onChanged: changes.add,
            onCreateCustom: onCreateCustom,
          ),
        ),
      ),
    );
    await tester.tap(find.byType(ObjectSelectionField<Person, Person?>));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), newName);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ObjectSelectionDialogKeys.addCustomButton));
    await tester.pumpAndSettle();
  }

  testWidgets('a failed creation of a custom object shows the error and is '
      'reported without the typed name', (tester) async {
    await createCustomNamed(tester, (_) => Future.error(Exception('offline')));

    expect(find.byType(CAErrorDialog), findsOneWidget);
    final report = logging.reportedErrors.single;
    expect(report.data, {'objectType': 'Person'});
    expect('${report.message} ${report.error}', isNot(contains(newName)));
  });

  testWidgets('a failed creation of a custom object leaves the value '
      'unchanged', (tester) async {
    await createCustomNamed(tester, (_) => Future.error(Exception('offline')));

    expect(changes, isEmpty);
  });

  testWidgets('a created custom object becomes the value', (tester) async {
    final created = Person(id: 'new', name: newName);

    await createCustomNamed(tester, (_) async => created);

    expect(changes, [created]);
    expect(tester.textIn(find.byKey(selectedValue)), newName);
  });
}
