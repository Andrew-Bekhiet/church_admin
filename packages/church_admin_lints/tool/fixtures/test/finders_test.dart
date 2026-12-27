import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('finds widgets by key, not by content', (tester) async {
    // expect_lint: avoid_finders_by_content
    expect(find.text('Save'), findsNothing);
    // expect_lint: avoid_finders_by_content
    expect(find.byIcon(const IconData(0xe000)), findsNothing);
    // expect_lint: avoid_finders_by_content
    expect(find.byTooltip('Save'), findsNothing);
    // expect_lint: avoid_finders_by_content
    expect(find.widgetWithText(Row, 'Save'), findsNothing);
    expect(find.byKey(const ValueKey(#save)), findsNothing);
    expect(find.byType(Row), findsNothing);
  });
}
