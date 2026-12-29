import 'package:church_admin/src/features/spiritual_notebook/application/verse_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_testament.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const john = BibleBook(
    code: 'JHN',
    name: 'يوحنا',
    testament: BibleTestament.newTestament,
    chapters: 21,
  );
  const matthew = BibleBook(
    code: 'MAT',
    name: 'متى',
    testament: BibleTestament.newTestament,
    chapters: 28,
  );

  late VerseFormController form;

  setUp(() => form = VerseFormController());

  tearDown(() => form.dispose());

  test(
    'a chapter past one book is taken once a longer one is picked',
    () async {
      form.book.setValue(john);
      form.chapter.textController.text = '22';
      form.verse.textController.text = '1';
      expect(await form.validatedVerse(), isNull);

      form.book.setValue(matthew);
      await pumpEventQueue();

      expect(form.chapter.error, isNull);
    },
  );
}
