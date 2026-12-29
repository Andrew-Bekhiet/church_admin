import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/features/people/presentation/screens/edit_person/edit_person_save_button.dart';
import 'package:church_admin/src/features/people/presentation/screens/edit_person/edit_person_scroll_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_provider_scope.dart';
import '../../../../utils.dart';
import '../screens/edit_person/edit_person_screen_harness.dart';

void main() {
  Future<void> openRoute(WidgetTester tester) async {
    final router = KaiselRouterConfig<AppRoute>(
      initial: const EditPersonRoute(),
      builder: (context, route) => route.build(context),
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      TestProviderScope(
        child: TranslationProvider(
          child: MaterialApp.router(
            routerConfig: router,
            locale: const Locale('ar', 'EG'),
            theme: ThemingService.getDefault(
              isDark: false,
              greatFeastTheme: false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    EditPersonScreenHarness().install();
  });

  tearDown(defaultTearDown);

  testWidgets('opening the route without an intent edits a blank new person', (
    tester,
  ) async {
    await openRoute(tester);

    expect(find.byKey(EditPersonSaveButtonKeys.saveButton), findsOneWidget);
    expect(find.byKey(EditPersonScrollViewKeys.deleteButton), findsNothing);
  });
}
