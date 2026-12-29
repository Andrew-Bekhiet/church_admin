import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/reading_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_range_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/reading_range_error_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/reading_spec_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/announced_error_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_stepper.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/reading_item_form.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// [ReadingItemForm] once a book is picked.
class ReadingChaptersForm extends StatelessWidget {
  final ReadingFormController form;
  final BibleBook book;
  final ValueChanged<NewReadingItem> onSubmit;

  const ReadingChaptersForm({
    required this.form,
    required this.book,
    required this.onSubmit,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([
        form.fromChapter,
        form.toChapter,
        form.perDay,
      ]),
      builder: (context, _) {
        final textTheme = TextTheme.of(context);
        final (:from, :to) = form.sliderRange;
        final perDay = form.perDay.fieldValue;
        final reading = form.reading;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            ListTile(
              contentPadding: EdgeInsetsDirectional.zero,
              leading: const Icon(Symbols.menu_book),
              title: Text(book.name, key: ReadingChaptersFormKeys.bookName),
              trailing: TextButton(
                key: ReadingChaptersFormKeys.changeBook,
                onPressed: () => form.book.setValue(null),
                child: Text(texts.notebook.actions.change),
              ),
            ),
            if (form.validRange case final typed?)
              Text(
                ReadingSpec(
                  book: book.code,
                  fromChapter: typed.from,
                  toChapter: typed.to,
                ).chaptersIn(texts),
                key: ReadingChaptersFormKeys.chapters,
                style: textTheme.bodyLarge,
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(
                  child: AdvancedTextInput<ReadingRangeError>(
                    key: ReadingChaptersFormKeys.fromChapter,
                    field: form.fromChapter,
                    translateError: (_) => '',
                    labelText: texts.notebookRules.readingItem.fromChapter,
                    keyboardType: TextInputType.number,
                  ),
                ),
                Expanded(
                  child: AdvancedTextInput<ReadingRangeError>(
                    key: ReadingChaptersFormKeys.toChapter,
                    field: form.toChapter,
                    translateError: (_) => '',
                    labelText: texts.notebookRules.readingItem.toChapter,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                  ),
                ),
              ],
            ),
            if (form.rangeError case final error?)
              AnnouncedErrorText(
                error.messageIn(texts, book),
                textKey: ReadingChaptersFormKeys.chaptersError,
              ),
            if (book.chapters > 1)
              RangeSlider(
                key: ReadingChaptersFormKeys.chapterRange,
                values: RangeValues(from.toDouble(), to.toDouble()),
                min: 1,
                max: book.chapters.toDouble(),
                divisions: book.chapters - 1,
                labels: RangeLabels(from.inArabicDigits, to.inArabicDigits),
                onChanged: (range) => form.setChapters(
                  from: range.start.round(),
                  to: range.end.round(),
                ),
              ),
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Text(
                    texts.notebookRules.readingItem.chaptersPerDay,
                    style: textTheme.bodyMedium,
                  ),
                ),
                NotebookStepper(
                  decrementKey: ReadingChaptersFormKeys.decrementPerDay,
                  incrementKey: ReadingChaptersFormKeys.incrementPerDay,
                  decrementTooltip: texts.notebookRules.readingItem.less,
                  incrementTooltip: texts.notebookRules.readingItem.more,
                  onDecrement: form.canStepPerDay(-1)
                      ? () => form.stepPerDay(-1)
                      : null,
                  onIncrement: form.canStepPerDay(1)
                      ? () => form.stepPerDay(1)
                      : null,
                  child: Text(
                    perDay.inArabicDigits,
                    key: ReadingChaptersFormKeys.perDay,
                    style: textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            FilledButton(
              key: ReadingChaptersFormKeys.submit,
              style: SpiritualNotebookColors.of(context).submitButtonStyle,
              onPressed: reading == null ? null : () => onSubmit(reading),
              child: Text(texts.notebookRules.readingItem.submit),
            ),
          ],
        );
      },
    );
  }
}

abstract final class ReadingChaptersFormKeys extends WidgetKeys {
  static const Key bookName = ValueKey((ReadingChaptersFormKeys, #bookName));
  static const Key changeBook = ValueKey((
    ReadingChaptersFormKeys,
    #changeBook,
  ));
  static const Key chapters = ValueKey((ReadingChaptersFormKeys, #chapters));
  static const Key chapterRange = ValueKey(
    (ReadingChaptersFormKeys, #chapterRange),
  );
  static const Key fromChapter = ValueKey((
    ReadingChaptersFormKeys,
    #fromChapter,
  ));
  static const Key toChapter = ValueKey((ReadingChaptersFormKeys, #toChapter));
  static const Key chaptersError = ValueKey(
    (ReadingChaptersFormKeys, #chaptersError),
  );
  static const Key perDay = ValueKey((ReadingChaptersFormKeys, #perDay));
  static const Key decrementPerDay = ValueKey(
    (ReadingChaptersFormKeys, #decrementPerDay),
  );
  static const Key incrementPerDay = ValueKey(
    (ReadingChaptersFormKeys, #incrementPerDay),
  );
  static const Key submit = ValueKey((ReadingChaptersFormKeys, #submit));
}
