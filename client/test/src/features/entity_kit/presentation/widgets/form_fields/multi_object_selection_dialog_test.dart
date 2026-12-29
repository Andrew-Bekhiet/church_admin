import 'dart:async';

import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/ca_error_dialog.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/multi_object_selection_dialog.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../../fakes/fake_logging_service.dart';
import '../../../../../test_provider_scope.dart';
import '../../../../../utils.dart';

void main() {
  const newName = 'اسم جديد';
  const openButton = ValueKey(#openButton);

  late FakeLoggingService logging;

  setUp(() {
    logging = FakeLoggingService();
    initGlobalProviderContainer([
      featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
      loggingServiceProvider.overrideWithValue(logging),
    ]);
  });

  tearDown(defaultTearDown);

  Future<void> openDialogAndTypeNewName(
    WidgetTester tester,
    Future<Person> Function(String) onCreateCustom,
  ) async {
    await tester.pumpWidget(
      TestProviderScope(
        child: TranslationProvider(
          child: MaterialApp(
            home: Builder(
              builder: (context) => TextButton(
                key: openButton,
                onPressed: () => showDialog<Set<Person>>(
                  context: context,
                  builder: (context) => MultiObjectSelectionDialog<Person>(
                    fieldLabel: 'مخدوم',
                    selected: const {},
                    listController: (search) => ViewableObjectListController(
                      objectsPaginatableStream: PaginatableStream.simple(
                        factory: (_) => Stream.value(
                          const PaginatableStreamResponse(data: <Person>[]),
                        ),
                      ),
                      filterStream: search,
                    ),
                    onCreateCustom: onCreateCustom,
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(openButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), newName);
    await tester.pumpAndSettle();
  }

  testWidgets('closing the dialog while a custom object is being created '
      'raises nothing', (tester) async {
    final creation = Completer<Person>();
    await openDialogAndTypeNewName(tester, (_) => creation.future);
    await tester.tap(
      find.byKey(MultiObjectSelectionDialogKeys.addCustomButton),
    );
    await tester.pump();
    await tester.tap(find.byKey(MultiObjectSelectionDialogKeys.doneButton));
    await tester.pumpAndSettle();

    creation.complete(Person(id: 'new', name: newName));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('a failed creation of a custom object shows the error and is '
      'reported without the typed name', (tester) async {
    await openDialogAndTypeNewName(
      tester,
      (_) => Future.error(Exception('offline')),
    );

    await tester.tap(
      find.byKey(MultiObjectSelectionDialogKeys.addCustomButton),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CAErrorDialog), findsOneWidget);
    final report = logging.reportedErrors.single;
    expect(report.data, {'objectType': 'Person'});
    expect('${report.message} ${report.error}', isNot(contains(newName)));
  });
}
