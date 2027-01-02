import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/ca_error_dialog.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_single_object_selection_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/object_selection_dialog.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/tappable_input_field.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../../fakes/fake_logging_service.dart';
import '../../../../../material_ui_test_app.dart';
import '../../../../../utils.dart';

void main() {
  const newName = 'اسم جديد';

  late AdvancedFieldController<Person?, String> field;

  late FakeLoggingService logging;

  setUp(() {
    logging = FakeLoggingService();
    field = AdvancedFieldController<Person?, String>(initialValue: null);
    initGlobalProviderContainer([
      featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
      loggingServiceProvider.overrideWithValue(logging),
    ]);
  });

  tearDown(() {
    field.dispose();
    defaultTearDown();
  });

  Future<void> searchPickerFor(
    WidgetTester tester,
    String query,
    Future<Person> Function(String) onCreateCustom,
  ) async {
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: Scaffold(
          body: AdvancedSingleObjectSelectionField<Person, String>(
            field: field,
            label: 'مخدوم',
            translateError: (error) => error,
            listController: (search) => ViewableObjectListController(
              objectsPaginatableStream: PaginatableStream.simple(
                factory: (_) => Stream.value(
                  const PaginatableStreamResponse(data: <Person>[]),
                ),
              ),
              filterStream: search,
            ),
            previewBuilder: (person) => Text(person.name),
            onCreateCustom: onCreateCustom,
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TappableInputField<Person?>));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), query);
    await tester.pumpAndSettle();
  }

  Future<void> createCustomNamed(
    WidgetTester tester,
    String name,
    Future<Person> Function(String) onCreateCustom,
  ) async {
    await searchPickerFor(tester, name, onCreateCustom);
    await tester.tap(find.byKey(ObjectSelectionDialogKeys.addCustomButton));
    await tester.pumpAndSettle();
  }

  testWidgets('a failed creation of a custom object shows the error and is '
      'reported without the typed name', (tester) async {
    await createCustomNamed(
      tester,
      newName,
      (_) => Future.error(Exception('offline')),
    );

    expect(find.byType(CAErrorDialog), findsOneWidget);
    final report = logging.reportedErrors.single;
    expect(report.data, {'objectType': 'Person'});
    expect('${report.message} ${report.error}', isNot(contains(newName)));
  });

  testWidgets('a failed creation of a custom object leaves the value '
      'unchanged', (tester) async {
    await createCustomNamed(
      tester,
      newName,
      (_) => Future.error(Exception('offline')),
    );

    expect(field.fieldValue, isNull);
  });

  testWidgets('a created custom object becomes the value', (tester) async {
    final created = Person(id: 'new', name: newName);

    await createCustomNamed(tester, newName, (_) async => created);

    expect(field.fieldValue, created);
  });

  testWidgets('a custom object is named without the spaces typed around it', (
    tester,
  ) async {
    await createCustomNamed(
      tester,
      '  $newName ',
      (name) async => Person(id: 'new', name: name),
    );

    expect(field.fieldValue?.name, newName);
  });

  for (final (description, blank) in [('empty', ''), ('blank', '   ')]) {
    testWidgets(
      'a search left $description offers no custom object to create',
      (
        tester,
      ) async {
        Future<Person> create(String name) async =>
            Person(id: 'new', name: name);
        final createButton = find.byKey(
          ObjectSelectionDialogKeys.addCustomButton,
        );
        await searchPickerFor(tester, newName, create);
        expect(createButton, findsOneWidget);

        await tester.enterText(find.byType(TextField), blank);
        await tester.pumpAndSettle();

        expect(createButton, findsNothing);
      },
    );
  }
}
