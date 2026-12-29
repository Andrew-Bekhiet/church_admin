import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/split_verses_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/split_verses_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/split_verses_error_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/bible_books_chooser.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/picked_book_row.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/push_hour_field.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/verses_message_field.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/weekday_chips.dart';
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
  ) {
    final texts = Translations.of(context);

    return AdvancedFieldBuilder<BibleBook?, SplitVersesError>(
      field: form.book,
      builder: (_, picked, _) => switch (picked.value) {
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
                  labelText: texts.notebookVerses.split.chapter,
                  keyboardType: TextInputType.number,
                  translateError: (error) => error.messageIn(texts, book),
                  errorKey: SplitVersesFieldsKeys.chapterError,
                ),
                AdvancedTextInput<SplitVersesError>(
                  key: SplitVersesFieldsKeys.perDay,
                  field: form.perDay,
                  labelText: texts.notebookVerses.split.perDay,
                  keyboardType: TextInputType.number,
                  translateError: (error) => error.messageIn(texts, book),
                  errorKey: SplitVersesFieldsKeys.perDayError,
                ),
              ],
            ),
            AdvancedFieldBuilder<Set<CoreWeekday>, SplitVersesError>(
              key: sections.days,
              field: form.days,
              builder: (_, days, _) => WeekdayChips(
                days: days.value,
                error: days.error?.messageIn(texts, book),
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
                  translateError: (error) => error.messageIn(texts, book),
                ),
              ),
            PushHourField(form.remindAt),
            preview,
          ],
        ),
      },
    );
  }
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
