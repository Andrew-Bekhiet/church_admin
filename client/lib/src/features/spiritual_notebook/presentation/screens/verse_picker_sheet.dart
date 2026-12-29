import 'dart:async';

import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// A book, then the chapter and the verse by number: the app holds the list
/// of books, not their text.
class VersePickerSheet extends StatefulWidget {
  static Future<AnswerVerse?> show(BuildContext context) =>
      showModalBottomSheet<AnswerVerse>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (context) => const VersePickerSheet(),
      );

  const VersePickerSheet({super.key});

  @override
  State<VersePickerSheet> createState() => _VersePickerSheetState();
}

class _VersePickerSheetState extends State<VersePickerSheet> {
  final _books = BibleBooksCubit();
  final _form = VerseFormController();
  final _error = GlobalKey();

  @override
  void initState() {
    super.initState();
    unawaited(_books.load());
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsetsDirectional.only(
      start: 20,
      end: 20,
      bottom: 24 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: AdvancedFieldBuilder<BibleBook?, VerseNumberError>(
      field: _form.book,
      builder: (context, picked, _) => switch (picked.value) {
        null => BlocBuilder<BibleBooksCubit, BibleBooksState>(
          bloc: _books,
          builder: (context, state) => switch (state) {
            BibleBooksLoaded(:final books) => BibleBookPicker(
              books: books,
              onPicked: _form.book.setValue,
            ),
            BibleBooksFailed(:final error) => CoreStatusView.retryableError(
              key: VersePickerSheetKeys.loadFailed,
              title: 'تعذر تحميل أسفار الكتاب',
              message: error.userMessage,
              onRetry: () => unawaited(_books.load()),
            ),
            BibleBooksNotAsked() || BibleBooksLoading() => const Padding(
              padding: EdgeInsetsDirectional.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          },
        ),
        final book => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    book.name,
                    style: TextTheme.of(context).titleLarge,
                  ),
                ),
                TextButton(
                  key: VersePickerSheetKeys.changeBook,
                  onPressed: () => _form.book.setValue(null),
                  child: const Text('تغيير'),
                ),
              ],
            ),
            Row(
              spacing: 12,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AdvancedTextInput<VerseNumberError>(
                    key: VersePickerSheetKeys.chapter,
                    field: _form.chapter,
                    translateError: (_) => '',
                    labelText: 'الأصحاح',
                    keyboardType: TextInputType.number,
                  ),
                ),
                Expanded(
                  child: AdvancedTextInput<VerseNumberError>(
                    key: VersePickerSheetKeys.verse,
                    field: _form.verse,
                    translateError: (_) => '',
                    labelText: 'الآية',
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                  ),
                ),
              ],
            ),
            ListenableBuilder(
              listenable: Listenable.merge([_form.chapter, _form.verse]),
              builder: (context, _) {
                final wrong = [
                  if (_form.chapter.error != null)
                    _range('الأصحاح', book.chapters),
                  if (_form.verse.error != null)
                    _range('الآية', AnswerVerse.maxVerse),
                ];
                if (wrong.isEmpty) return const SizedBox.shrink();

                return AnnouncedErrorText(
                  wrong.join('\n'),
                  key: _error,
                  textKey: VersePickerSheetKeys.error,
                );
              },
            ),
            FilledButton(
              key: VersePickerSheetKeys.done,
              style: SpiritualNotebookColors.of(context).submitButtonStyle,
              onPressed: () => unawaited(_finish()),
              child: const Text('تمام'),
            ),
          ],
        ),
      },
    ),
  );

  String _range(String what, int last) =>
      '$what من ${1.inArabicDigits} لـ ${last.inArabicDigits}';

  Future<void> _finish() async {
    final verse = await _form.validatedVerse();
    if (!mounted) return;
    if (verse != null) return context.popIfCurrent(verse);
    await _error.bringIntoView();
  }

  @override
  void dispose() {
    unawaited(_books.close());
    _form.dispose();

    super.dispose();
  }
}

abstract final class VersePickerSheetKeys extends WidgetKeys {
  static const Key loadFailed = ValueKey((VersePickerSheetKeys, #loadFailed));
  static const Key changeBook = ValueKey((VersePickerSheetKeys, #changeBook));
  static const Key chapter = ValueKey((VersePickerSheetKeys, #chapter));
  static const Key verse = ValueKey((VersePickerSheetKeys, #verse));
  static const Key error = ValueKey((VersePickerSheetKeys, #error));
  static const Key done = ValueKey((VersePickerSheetKeys, #done));
}
