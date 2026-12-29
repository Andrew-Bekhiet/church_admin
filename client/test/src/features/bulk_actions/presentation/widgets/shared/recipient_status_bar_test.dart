import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/shared/recipient_status_bar.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../material_ui_test_app.dart';

void main() {
  testWidgets('the first recipient of the pass sits at the start, on the '
      'right in Arabic', (tester) async {
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: const RecipientStatusBar(
          statuses: [
            RecipientStatus.sent,
            RecipientStatus.pending,
            RecipientStatus.pending,
          ],
          currentIndex: 1,
        ),
      ),
    );

    expect(
      tester.getCenter(find.byKey(RecipientStatusBarKeys.segmentFor(0))).dx,
      greaterThan(
        tester.getCenter(find.byKey(RecipientStatusBarKeys.segmentFor(1))).dx,
      ),
    );
  });

  testWidgets('the current recipient stands taller than the others', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: const RecipientStatusBar(
          statuses: [RecipientStatus.sent, RecipientStatus.pending],
          currentIndex: 1,
        ),
      ),
    );

    expect(
      tester.getSize(find.byKey(RecipientStatusBarKeys.segmentFor(1))).height,
      greaterThan(
        tester.getSize(find.byKey(RecipientStatusBarKeys.segmentFor(0))).height,
      ),
    );
  });
}
