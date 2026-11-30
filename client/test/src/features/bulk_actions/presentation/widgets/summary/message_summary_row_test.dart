import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../../material_ui_test_app.dart';
import '../../../../../utils.dart';

void main() {
  final mina = Person(id: 'p1', name: 'مينا');

  setUp(
    () => initGlobalProviderContainer([
      imageUrlCacheServiceProvider.overrideWithValue(
        MockImageUrlCacheService(),
      ),
      viewableObjectServiceProvider.overrideWith(
        (_) => ViewableObjectService(
          router: KaiselRouter<AppRoute>(initial: const HomeScreenRoute()),
        ),
      ),
    ]),
  );

  tearDown(defaultTearDown);

  testWidgets('a summary row names its person', (tester) async {
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: MessageSummaryRow(person: mina),
      ),
    );

    expect(
      tester.widget<Text>(find.byKey(MessageSummaryRowKeys.nameFor(mina))).data,
      mina.name,
    );
  });
}
