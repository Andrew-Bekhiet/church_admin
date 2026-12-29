import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/dated_passage_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_verses_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/dated_verses_error_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/announced_error_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/bible_books_chooser.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/picked_book_row.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/verses_message_field.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

typedef PassageSections = ({
  GlobalKey date,
  GlobalKey book,
  GlobalKey chapter,
  GlobalKey from,
  GlobalKey to,
  GlobalKey message,
});

class DatedPassageFields extends StatelessWidget {
  final DatedPassageFormController form;
  final BibleBooksState books;
  final VoidCallback onRetryBooks;
  final VoidCallback onPickDate;
  final PassageSections sections;

  const DatedPassageFields({
    required this.form,
    required this.books,
    required this.onRetryBooks,
    required this.onPickDate,
    required this.sections,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookVerses;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        AdvancedFieldBuilder<CairoDay?, DatedVersesError>(
          key: sections.date,
          field: form.date,
          builder: (context, date, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton.icon(
                key: DatedPassageFieldsKeys.date,
                style: OutlinedButton.styleFrom(
                  foregroundColor: ColorScheme.of(context).onSurface,
                ),
                onPressed: onPickDate,
                icon: const Icon(Symbols.calendar_month),
                label: Text(
                  date.value?.dayNameMonthAndYear ?? texts.dated.pickDate,
                ),
              ),
              if (date.error case final error?)
                AnnouncedErrorText(
                  error.messageFor(window: form.window),
                  textKey: DatedPassageFieldsKeys.dateError,
                ),
            ],
          ),
        ),
        AdvancedFieldBuilder<BibleBook?, DatedVersesError>(
          field: form.book,
          builder: (_, picked, _) => switch (picked.value) {
            null => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (picked.error case final error?)
                  KeyedSubtree(
                    key: sections.book,
                    child: AnnouncedErrorText(
                      error.messageFor(window: form.window),
                      textKey: DatedPassageFieldsKeys.bookError,
                    ),
                  ),
                BibleBooksChooser(
                  books: books,
                  onPicked: form.book.setValue,
                  onRetry: onRetryBooks,
                ),
              ],
            ),
            final book => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                PickedBookRow(
                  name: book.name,
                  changeKey: DatedPassageFieldsKeys.changeBook,
                  onChange: () => form.book.setValue(null),
                ),
                for (final (section, field, label, key, errorKey) in [
                  (
                    sections.chapter,
                    form.chapter,
                    texts.split.chapter,
                    DatedPassageFieldsKeys.chapter,
                    DatedPassageFieldsKeys.chapterError,
                  ),
                  (
                    sections.from,
                    form.fromVerse,
                    texts.dated.fromVerse,
                    DatedPassageFieldsKeys.from,
                    DatedPassageFieldsKeys.fromError,
                  ),
                  (
                    sections.to,
                    form.toVerse,
                    texts.dated.toVerse,
                    DatedPassageFieldsKeys.to,
                    DatedPassageFieldsKeys.toError,
                  ),
                ])
                  KeyedSubtree(
                    key: section,
                    child: AdvancedTextInput<DatedVersesError>(
                      key: key,
                      field: field,
                      labelText: label,
                      keyboardType: TextInputType.number,
                      translateError: (error) => error.messageFor(
                        window: form.window,
                        book: book,
                        lastVerse: form.lastVerse,
                      ),
                      errorKey: errorKey,
                    ),
                  ),
                if (!form.isOwn)
                  KeyedSubtree(
                    key: sections.message,
                    child: VersesMessageField<DatedVersesError>(
                      field: form.message,
                      inputKey: DatedPassageFieldsKeys.message,
                      errorKey: DatedPassageFieldsKeys.messageError,
                      translateError: (error) =>
                          error.messageFor(window: form.window),
                    ),
                  ),
              ],
            ),
          },
        ),
      ],
    );
  }
}

abstract final class DatedPassageFieldsKeys extends WidgetKeys {
  static const Key date = ValueKey((DatedPassageFieldsKeys, #date));
  static const Key dateError = ValueKey((DatedPassageFieldsKeys, #dateError));
  static const Key bookError = ValueKey((DatedPassageFieldsKeys, #bookError));
  static const Key changeBook = ValueKey((DatedPassageFieldsKeys, #changeBook));
  static const Key chapter = ValueKey((DatedPassageFieldsKeys, #chapter));
  static const Key chapterError = ValueKey(
    (DatedPassageFieldsKeys, #chapterError),
  );
  static const Key from = ValueKey((DatedPassageFieldsKeys, #from));
  static const Key fromError = ValueKey((DatedPassageFieldsKeys, #fromError));
  static const Key to = ValueKey((DatedPassageFieldsKeys, #to));
  static const Key toError = ValueKey((DatedPassageFieldsKeys, #toError));
  static const Key message = ValueKey((DatedPassageFieldsKeys, #message));
  static const Key messageError = ValueKey(
    (DatedPassageFieldsKeys, #messageError),
  );
}
