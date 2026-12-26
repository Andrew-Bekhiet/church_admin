import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../../fakes/fake_logging_service.dart';
import '../../../../../fakes/mock_viewable_object_service.dart';
import '../../../../../material_ui_test_app.dart';
import '../../../../../utils.dart';

void main() {
  const bachelor = Qualification(id: 'bachelor', name: 'بكالوريوس');
  const commerce = College(id: 'commerce', name: 'تجارة');
  const ofBachelor = Discipline(
    id: 'of-bachelor',
    name: 'محاسبة',
    qualification: bachelor,
  );
  const ofCommerce = Discipline(
    id: 'of-commerce',
    name: 'محاسبة',
    college: commerce,
  );

  setUp(() {
    final viewableObjects = MockViewableObjectService();
    when(
      () => viewableObjects.getDefaultIconFor<IImage>(any()),
    ).thenReturn(Symbols.person);
    initGlobalProviderContainer([
      featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
      loggingServiceProvider.overrideWithValue(FakeLoggingService()),
      viewableObjectServiceProvider.overrideWithValue(viewableObjects),
    ]);
  });

  tearDown(defaultTearDown);

  testWidgets('two disciplines of one name show what each is linked to in a '
      'search filter', (tester) async {
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: Scaffold(
          body: MultiObjectSelectionField<ViewableWithID>(
            labelText: 'التخصص',
            initialValue: const {},
            listController: (_) => ViewableObjectListController(
              objectsPaginatableStream: PaginatableStream.simple(
                factory: (_) => Stream.value(
                  const PaginatableStreamResponse(
                    data: [ofBachelor, ofCommerce],
                  ),
                ),
              ),
            ),
            builder: (_, state) => SelectedNamesText<ViewableWithID>(
              selected: state.value ?? const {},
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(MultiObjectSelectionField<ViewableWithID>));
    await tester.pumpAndSettle();

    for (final (discipline, linkName) in [
      (ofBachelor, bachelor.name),
      (ofCommerce, commerce.name),
    ]) {
      expect(
        find.descendant(
          of: find.byWidgetPredicate(
            (widget) =>
                widget is ViewableObjectWidget && widget.object == discipline,
          ),
          matching: find.text(linkName),
        ),
        findsOneWidget,
      );
    }

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  });

  testWidgets('two chosen disciplines of one name are told apart', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: SelectedNamesText(selected: {ofBachelor, ofCommerce}),
      ),
    );

    expect(find.text('محاسبة (بكالوريوس), محاسبة (تجارة)'), findsOneWidget);
  });
}
