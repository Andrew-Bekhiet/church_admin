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
      null => switch (books) {
        BibleBooksLoaded(:final books) => BibleBookPicker(
          books: books,
          onPicked: form.book.setValue,
        ),
        BibleBooksFailed(:final error) => CoreStatusView.retryableError(
          title: 'تعذر تحميل أسفار الكتاب',
          message: error.userMessage,
          onRetry: onRetryBooks,
        ),
        BibleBooksNotAsked() || BibleBooksLoading() => const Padding(
          padding: EdgeInsetsDirectional.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      },
      final book => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  book.name,
                  style: TextTheme.of(context).titleMedium,
                ),
              ),
              TextButton(
                key: SplitVersesFieldsKeys.changeBook,
                style: TextButton.styleFrom(
                  foregroundColor: ColorScheme.of(context).onSurface,
                ),
                onPressed: () => form.book.setValue(null),
                child: const Text('تغيير'),
              ),
            ],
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
              child: AdvancedFieldBuilder<String, SplitVersesError>(
                field: form.message,
                builder: (context, message, _) =>
                    AdvancedTextInput<SplitVersesError>(
                      key: SplitVersesFieldsKeys.message,
                      field: form.message,
                      labelText: 'رسالة (لو حابب)',
                      maxLines: null,
                      textInputAction: TextInputAction.newline,
                      counterText:
                          '${message.value.coreLength.inArabicDigits} من '
                          '${SplitVersesError.maxMessageLength.inArabicDigits}',
                      translateError: (error) => error.messageFor(book),
                      errorKey: SplitVersesFieldsKeys.messageError,
                    ),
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
