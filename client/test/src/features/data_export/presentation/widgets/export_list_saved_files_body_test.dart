import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/data_export/domain/models/data_export_file.dart';
import 'package:church_admin/src/features/data_export/presentation/widgets/export_list_saved_files_body.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_provider_scope.dart';

void main() {
  setUpAll(() => initializeDateFormatting('ar'));

  testWidgets('a saved file is listed by its name, and a data export, named '
      'after the moment it was made, by its date', (tester) async {
    const attendanceName = 'حضور اجتماع الخدمة';
    const exportedAt = '2026-10-24T17:30:00.000Z';
    final attendance = DataExportFile(
      path: '/exports/$attendanceName.xlsx',
      lastModified: DateTime(2026, 10, 24),
    );
    final dataExport = DataExportFile(
      path: '/exports/$exportedAt.xlsx',
      lastModified: DateTime(2026, 10, 24),
    );
    final sameDataExportAgain = DataExportFile(
      path: '/exports/$exportedAt (2).xlsx',
      lastModified: DateTime(2026, 10, 25),
    );
    await tester.pumpWidget(
      TestProviderScope(
        child: TranslationProvider(
          child: MaterialApp(
            home: Scaffold(
              body: ExportListSavedFilesBody(
                files: [attendance, dataExport, sameDataExportAgain],
                onTap: (_) {},
                onNewExport: () {},
              ),
            ),
          ),
        ),
      ),
    );

    String? titleFor(DataExportFile file) => tester
        .widget<Text>(find.byKey(ExportListSavedFilesBodyKeys.titleFor(file)))
        .data;

    expect(titleFor(attendance), attendanceName);
    expect(titleFor(dataExport), '٢٤ أكتوبر ٢٠٢٦ • ١٢:٠٠ ص');
    expect(titleFor(sameDataExportAgain), '٢٥ أكتوبر ٢٠٢٦ • ١٢:٠٠ ص');
  });
}
