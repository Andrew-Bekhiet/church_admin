import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

typedef SplitSections = ({
  GlobalKey numbers,
  GlobalKey days,
  GlobalKey message,
});

class SplitVersesFields extends StatelessWidget {
  final SplitVersesFormController form;
  final BibleBooksState books;
  final VoidCallback onRetryBooks;
  final SplitSections sections;

  final Widget preview;

  const SplitVersesFields({
    required this.form,
    required this.books,
    required this.onRetryBooks,
    required this.sections,
    required this.preview,
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
  ) => AdvancedFieldBuilder<BibleBook?, SplitVersesError>(
    field: form.book,
    builder: (context, picked, _) => switch (picked.value) {
      null => BibleBooksChooser(
        books: books,
        onPicked: form.book.setValue,
        onRetry: onRetryBooks,
      ),
      final book => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          PickedBookRow(
            name: book.name,
            changeKey: SplitVersesFieldsKeys.changeBook,
            onChange: () => form.book.setValue(null),
          ),
          Column(
            key: sections.numbers,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              AdvancedTextInput<SplitVersesError>(
                key: SplitVersesFieldsKeys.chapter,
                field: form.chapter,
                labelText: 'الإصحاح',
                keyboardType: TextInputType.number,
                translateError: (error) => error.messageFor(book),
                errorKey: SplitVersesFieldsKeys.chapterError,
              ),
              AdvancedTextInput<SplitVersesError>(
                key: SplitVersesFieldsKeys.perDay,
                field: form.perDay,
                labelText: 'كام آية في اليوم',
                keyboardType: TextInputType.number,
                translateError: (error) => error.messageFor(book),
                errorKey: SplitVersesFieldsKeys.perDayError,
              ),
            ],
          ),
          AdvancedFieldBuilder<Set<CoreWeekday>, SplitVersesError>(
            key: sections.days,
            field: form.days,
            builder: (context, days, _) => WeekdayChips(
              days: days.value,
              error: days.error?.messageFor(book),
              onChanged: form.days.setValue,
            ),
          ),
          if (!form.isOwn)
            KeyedSubtree(
              key: sections.message,
              child: VersesMessageField<SplitVersesError>(
                field: form.message,
                inputKey: SplitVersesFieldsKeys.message,
                errorKey: SplitVersesFieldsKeys.messageError,
                translateError: (error) => error.messageFor(book),
              ),
            ),
          PushHourField(form.remindAt),
          preview,
        ],
      ),
    },
  );
}

abstract final class SplitVersesFieldsKeys extends WidgetKeys {
  static const Key changeBook = ValueKey((SplitVersesFieldsKeys, #changeBook));
  static const Key chapter = ValueKey((SplitVersesFieldsKeys, #chapter));
  static const Key chapterError = ValueKey(
    (SplitVersesFieldsKeys, #chapterError),
  );
  static const Key perDay = ValueKey((SplitVersesFieldsKeys, #perDay));
  static const Key perDayError = ValueKey(
    (SplitVersesFieldsKeys, #perDayError),
  );
  static const Key message = ValueKey((SplitVersesFieldsKeys, #message));
  static const Key messageError = ValueKey(
    (SplitVersesFieldsKeys, #messageError),
  );
}
