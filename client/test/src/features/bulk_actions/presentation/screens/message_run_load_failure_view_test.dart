import 'package:church_admin/src/features/bulk_actions/presentation/screens/message_run_load_failure_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../material_ui_test_app.dart';

void main() {
  testWidgets('the failed load message sits centred below the app bar', (
    tester,
  ) async {
    const phoneSize = Size(390, 844);
    tester.view
      ..physicalSize = phoneSize
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: const MessageRunLoadFailureView(
          title: 'واتساب',
          selectedCount: 3,
        ),
      ),
    );

    final bodyTop = tester.getRect(find.byType(AppBar)).bottom;
    final contentTop = tester.getRect(find.byType(CircleAvatar)).top;
    final contentBottom = tester
        .getRect(find.byKey(MessageRunLoadFailureViewKeys.retryButton))
        .bottom;
    expect(
      (contentTop + contentBottom) / 2,
      moreOrLessEquals((bodyTop + phoneSize.height) / 2, epsilon: 1),
    );
  });
}
