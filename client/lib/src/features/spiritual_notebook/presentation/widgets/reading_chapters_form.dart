import 'package:church_admin/church_admin.dart';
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
  Widget build(BuildContext context) => ListenableBuilder(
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
            title: Text(book.name, key: ReadingItemFormKeys.bookName),
            trailing: TextButton(
              key: ReadingItemFormKeys.changeBook,
              onPressed: () => form.book.setValue(null),
              child: const Text('تغيير'),
            ),
          ),
          if (form.typedRange case final typed?)
            Text(
              ReadingSpec(
                book: book.code,
                fromChapter: typed.from,
                toChapter: typed.to,
              ).chaptersInWords,
              key: ReadingItemFormKeys.chapters,
              style: textTheme.bodyLarge,
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: AdvancedTextInput<ReadingRangeError>(
                  key: ReadingItemFormKeys.fromChapter,
                  field: form.fromChapter,
                  translateError: (_) => '',
                  labelText: 'من إصحاح',
                  keyboardType: TextInputType.number,
                ),
              ),
              Expanded(
                child: AdvancedTextInput<ReadingRangeError>(
                  key: ReadingItemFormKeys.toChapter,
                  field: form.toChapter,
                  translateError: (_) => '',
                  labelText: 'لحد إصحاح',
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                ),
              ),
            ],
          ),
          if (form.rangeError case final error?)
            Semantics(
              liveRegion: true,
              child: Text(
                error.messageFor(book),
                key: ReadingItemFormKeys.chaptersError,
                style: textTheme.bodySmall?.copyWith(
                  color: ColorScheme.of(context).error,
                ),
              ),
            ),
          if (book.chapters > 1)
            RangeSlider(
              key: ReadingItemFormKeys.chapterRange,
              values: RangeValues(from.toDouble(), to.toDouble()),
              min: 1,
              max: book.chapters.toDouble(),
              divisions: book.chapters - 1,
              labels: RangeLabels(from.inArabicDigits, to.inArabicDigits),
              onChanged: (range) => form.showChapters(
                from: range.start.round(),
                to: range.end.round(),
              ),
            ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Text('إصحاحات في اليوم', style: textTheme.bodyMedium),
              ),
              IconButton(
                key: ReadingItemFormKeys.decrementPerDay,
                tooltip: 'أقل',
                icon: const Icon(Symbols.remove),
                onPressed: perDay <= 1 ? null : () => form.stepPerDay(-1),
              ),
              Text(
                perDay.inArabicDigits,
                key: ReadingItemFormKeys.perDay,
                style: textTheme.titleMedium,
              ),
              IconButton(
                key: ReadingItemFormKeys.incrementPerDay,
                tooltip: 'أكتر',
                icon: const Icon(Symbols.add),
                onPressed: perDay >= ReadingSpec.maxChaptersPerDay
                    ? null
                    : () => form.stepPerDay(1),
              ),
            ],
          ),
          FilledButton(
            key: ReadingItemFormKeys.submit,
            style: SpiritualNotebookColors.of(context).doneButtonStyle,
            onPressed: reading == null ? null : () => onSubmit(reading),
            child: const Text('ضيف القراية'),
          ),
        ],
      );
    },
  );
}
