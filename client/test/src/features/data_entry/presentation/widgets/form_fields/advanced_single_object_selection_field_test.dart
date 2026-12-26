import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../../fakes/fake_logging_service.dart';
import '../../../../../material_ui_test_app.dart';
import '../../../../../utils.dart';

void main() {
  const newName = 'اسم جديد';

  late AdvancedFieldController<Person?, String> field;

  setUp(() {
    field = AdvancedFieldController<Person?, String>(initialValue: null);
    initGlobalProviderContainer([
      featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
      loggingServiceProvider.overrideWithValue(FakeLoggingService()),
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
    await tester.tap(find.byKey(ObjectSelectionDialogKeys.createFromSearch));
    await tester.pumpAndSettle();
  }

  testWidgets('a failed creation of a custom object shows the error', (
    tester,
  ) async {
    await createCustomNamed(
      tester,
      newName,
      (_) => Future.error(Exception('offline')),
    );

    expect(find.byType(CAErrorDialog), findsOneWidget);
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
          ObjectSelectionDialogKeys.createFromSearch,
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
