import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/data_export/presentation/widgets/export_completed_body.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_provider_scope.dart';

void main() {
  testWidgets('a finished data export opens its file or goes back to the saved '
      'files', (tester) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      TestProviderScope(
        child: TranslationProvider(
          child: MaterialApp(
            home: Scaffold(
              body: ExportCompletedBody(
                onDownload: () => chosen.add('open'),
                onDismiss: () => chosen.add('back'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(ExportCompletedBodyKeys.open));
    await tester.tap(find.byKey(ExportCompletedBodyKeys.dismiss));

    expect(chosen, ['open', 'back']);
  });
}
