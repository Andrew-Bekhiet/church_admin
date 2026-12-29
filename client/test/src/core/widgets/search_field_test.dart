import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/widgets/search_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart_ext/single.dart';

import '../../material_ui_test_app.dart';
import '../../shown_texts.dart';

void main() {
  group(
    'SearchField =>',
    () {
      testWidgets(
        'canHide => true',
        (tester) async {
          final sink = BehaviorSubject<String?>.seeded('');
          addTearDown(sink.close);

          await tester.pumpWidget(
            MaterialUiTestApp.withThemeAndLocale(
              child: Scaffold(
                body: SearchField(
                  searchSink: sink,
                  canHide: true,
                ),
              ),
            ),
          );

          expect(find.byType(TextField), findsOneWidget);
          expect(find.byKey(SearchFieldKeys.clearButton), findsOneWidget);

          await tester.enterText(find.byType(TextField), 'test');
          expect(
            tester.inputIn(find.byType(SearchField)),
            'test',
          );
          expect(sink.value, 'test');

          await tester.tap(find.byKey(SearchFieldKeys.clearButton));
          expect(sink.value, isNull);
        },
      );

      testWidgets(
        'canHide => false',
        (tester) async {
          final sink = BehaviorSubject<String?>.seeded('');
          addTearDown(sink.close);

          await tester.pumpWidget(
            MaterialUiTestApp(
              theme: ThemingService.getDefault(
                isDarkOverride: false,
                greatFeastThemeOverride: false,
              ),
              child: Scaffold(
                body: SearchField(
                  searchSink: sink,
                ),
              ),
            ),
          );

          expect(find.byType(TextField), findsOneWidget);
          expect(find.byKey(SearchFieldKeys.clearButton), findsNothing);

          await tester.enterText(find.byType(TextField), 'test');
          expect(
            tester.inputIn(find.byType(SearchField)),
            'test',
          );
          expect(sink.value, 'test');
        },
      );
    },
  );
}
