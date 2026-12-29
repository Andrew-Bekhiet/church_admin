import 'package:church_admin/src/features/spiritual_notebook/application/add_book_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_book_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_book_sheet_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/library_stage.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/add_book_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('AddBookFormController', () {
    test(
      'a link that is not a Google Drive file over https is refused',
      () async {
        final form = AddBookFormController();
        addTearDown(form.dispose);
        form.title.setValue('حياة الصلاة');
        form.driveUrl.setValue('http://drive.google.com/file/d/abc/view');

        expect(await form.validatedBook(), isNull);
        expect(form.driveUrl.value.error, AddBookError.driveUrlInvalid);
      },
    );

    test('a book without a title is refused', () async {
      final form = AddBookFormController();
      addTearDown(form.dispose);
      form.driveUrl.setValue('https://drive.google.com/file/d/abc/view');

      expect(await form.validatedBook(), isNull);
      expect(form.title.value.error, AddBookError.titleMissing);
    });

    test('pages beyond what the Core takes are refused', () async {
      final form = AddBookFormController();
      addTearDown(form.dispose);
      form.title.setValue('حياة الصلاة');
      form.driveUrl.setValue('https://drive.google.com/file/d/abc/view');
      form.pages.setValue('10001');

      expect(await form.validatedBook(), isNull);
      expect(form.pages.value.error, AddBookError.pagesInvalid);
    });

    test(
      'a filled-in book comes back trimmed, its empty fields left out',
      () async {
        final form = AddBookFormController();
        addTearDown(form.dispose);
        form.title.setValue('  حياة الصلاة ');
        form.driveUrl.setValue('https://drive.google.com/file/d/abc/view');
        form.pages.setValue('120');
        form.author.setValue('   ');

        expect(
          await form.validatedBook(),
          const AddBookSheetResult(
            title: 'حياة الصلاة',
            driveUrl: 'https://drive.google.com/file/d/abc/view',
            pages: 120,
            notify: true,
          ),
        );
      },
    );
  });

  group('AddBookFormController page count', () {
    late AddBookFormController form;

    setUp(() {
      form = AddBookFormController();
      form.title.setValue('حياة الصلاة');
      form.driveUrl.setValue('https://drive.google.com/file/d/abc/view');
    });

    tearDown(() => form.dispose());

    for (final (digits, typed) in [
      ('Arabic-Indic', '٣٢٠'),
      ('Persian', '۳۲۰'),
    ]) {
      test('a page count typed in $digits digits comes back as its '
          'number', () async {
        form.pages.setValue(typed);

        expect((await form.validatedBook())?.pages, 320);
      });
    }

    for (final (kind, typed) in [
      ('digits and letters', '٣٢٠ص'),
      ('words', 'تلتمية'),
    ]) {
      test('a page count in $kind is refused', () async {
        form.pages.setValue(typed);

        expect(await form.validatedBook(), isNull);
        expect(form.pages.value.error, AddBookError.pagesInvalid);
      });
    }
  });

  group('AddBookFormController stages and push text', () {
    late AddBookFormController form;

    setUp(() {
      form = AddBookFormController();
      form.title.setValue('حياة الصلاة');
      form.driveUrl.setValue('https://drive.google.com/file/d/abc/view');
    });

    tearDown(() => form.dispose());

    test(
      'the stages picked and the push text come back with the book',
      () async {
        form.stages.toggleElement(LibraryStage.prep);
        form.notifyText.setValue(' كتاب جميل للصوم ');

        final book = await form.validatedBook();

        expect(book?.stages, {LibraryStage.prep});
        expect(book?.notifyText, 'كتاب جميل للصوم');
      },
    );

    test('a book sent with no push carries no push text', () async {
      form.notify.setValue(false);
      form.notifyText.setValue('كتاب جميل للصوم');

      final book = await form.validatedBook();

      expect(book?.notifyText, isNull);
    });
  });

  group('AddBookSheet', () {
    const opener = ValueKey(#opener);

    testWidgets('submitting a filled-in book gives it back', (tester) async {
      AddBookSheetResult? submitted;
      await SpiritualNotebookTestApp.pump(
        tester,
        Builder(
          builder: (context) => FilledButton(
            key: opener,
            onPressed: () async {
              submitted = await AddBookSheet.show(context);
            },
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.byKey(opener));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(AddBookSheetKeys.driveUrlField),
        'https://drive.google.com/file/d/abc/view',
      );
      await tester.enterText(
        find.byKey(AddBookSheetKeys.titleField),
        'حياة الصلاة',
      );
      await tester.ensureVisible(find.byKey(AddBookSheetKeys.submitButton));
      await tester.tap(find.byKey(AddBookSheetKeys.submitButton));
      await tester.pumpAndSettle();

      expect(submitted?.title, 'حياة الصلاة');
    });
  });
}
