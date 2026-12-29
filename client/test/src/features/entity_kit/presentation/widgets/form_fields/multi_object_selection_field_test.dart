import 'dart:async';

import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/multi_object_selection_field.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../../fakes/fake_logging_service.dart';
import '../../../../../material_ui_test_app.dart';
import '../../../../../shown_texts.dart';
import '../../../../../test_provider_scope.dart';
import '../../../../../utils.dart';

void main() {
  const newName = 'اسم جديد';
  const fieldLabel = 'مخدومين';

  setUp(() {
    initGlobalProviderContainer([
      featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
      loggingServiceProvider.overrideWithValue(FakeLoggingService()),
    ]);
  });

  tearDown(defaultTearDown);

  ViewableObjectListController<Person> emptyListFor(Stream<String?> search) =>
      ViewableObjectListController(
        objectsPaginatableStream: PaginatableStream.simple(
          factory: (_) => Stream.value(
            const PaginatableStreamResponse(data: <Person>[]),
          ),
        ),
        filterStream: search.map((query) => query ?? ''),
      );

  testWidgets('the picker still offers a new person when the phone turns after '
      'its field has left the page', (tester) async {
    addTearDown(tester.view.reset);
    final isFieldShown = ValueNotifier(true);
    addTearDown(isFieldShown.dispose);
    await tester.pumpWidget(
      MaterialUiTestApp(
        child: ValueListenableBuilder(
          valueListenable: isFieldShown,
          builder: (context, isShown, _) => isShown
              ? MultiObjectSelectionField<Person>(
                  labelText: fieldLabel,
                  initialValue: const {},
                  builder: (context, state) => null,
                  listController: emptyListFor,
                  onCreateCustom: (name) async => Person(id: 'new', name: name),
                )
              : const SizedBox(),
        ),
      ),
    );
    await tester.tap(find.byType(MultiObjectSelectionField<Person>));
    await tester.pumpAndSettle();

    isFieldShown.value = false;
    await tester.pumpAndSettle();
    tester.view.physicalSize = tester.view.physicalSize.flipped;
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), newName);
    await tester.pumpAndSettle();

    expect(find.byType(MultiObjectSelectionField<Person>), findsNothing);
    expect(
      tester.textIn(find.byKey(MultiObjectSelectionFieldKeys.addCustomButton)),
      'إضافة $newName',
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  });

  testWidgets('closing the picker while a custom object is being created '
      'raises nothing', (tester) async {
    final creation = Completer<Person>();
    await tester.pumpWidget(
      TestProviderScope(
        child: TranslationProvider(
          child: MaterialApp(
            home: Material(
              child: MultiObjectSelectionField<Person>(
                labelText: fieldLabel,
                initialValue: const {},
                builder: (context, state) => null,
                listController: emptyListFor,
                onCreateCustom: (_) => creation.future,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(MultiObjectSelectionField<Person>));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), newName);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(MultiObjectSelectionFieldKeys.addCustomButton));
    await tester.pump();
    await tester.tap(find.byKey(MultiObjectSelectionFieldKeys.doneButton));
    await tester.pumpAndSettle();

    creation.complete(Person(id: 'new', name: newName));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
