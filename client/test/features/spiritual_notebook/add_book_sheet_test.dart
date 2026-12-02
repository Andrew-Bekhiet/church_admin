import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/pump_spiritual_notebook.dart';

void main() {
  group('AddBookSheet', () {
    testWidgets(
      'rejects empty title and non-https URL with inline validation errors',
      (tester) async {
        AddBookSheetResult? submitted;

        await pumpSpiritualNotebookApp(
          tester,
          Builder(
            builder: (context) => FilledButton(
              onPressed: () async {
                submitted = await AddBookSheet.show(context);
              },
              child: const Text('open'),
            ),
          ),
        );

        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(AddBookSheetKeys.driveUrlField),
          'http://insecure.example.com/book.pdf',
        );
        await tester.tap(find.byKey(AddBookSheetKeys.submitButton));
        await tester.pump();

        expect(find.text('اكتب عنوان الكتاب'), findsOneWidget);
        expect(find.text('اكتب رابط https صحيح للكتاب'), findsOneWidget);
        expect(submitted, isNull);
      },
    );

    testWidgets(
      'submits valid book details with https URL and optional pages',
      (tester) async {
        AddBookSheetResult? submitted;

        await pumpSpiritualNotebookApp(
          tester,
          Builder(
            builder: (context) => FilledButton(
              onPressed: () async {
                submitted = await AddBookSheet.show(context);
              },
              child: const Text('open'),
            ),
          ),
        );

        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(AddBookSheetKeys.titleField),
          'حياة الصلاة',
        );
        await tester.enterText(
          find.byKey(AddBookSheetKeys.driveUrlField),
          'https://drive.google.com/file/d/abc123/view',
        );
        await tester.enterText(
          find.byKey(AddBookSheetKeys.pagesField),
          '120',
        );
        await tester.tap(find.byKey(AddBookSheetKeys.submitButton));
        await tester.pumpAndSettle();

        expect(submitted, isNotNull);
        expect(submitted?.title, 'حياة الصلاة');
        expect(
          submitted?.driveUrl,
          'https://drive.google.com/file/d/abc123/view',
        );
        expect(submitted?.pages, 120);
      },
    );
  });
}
