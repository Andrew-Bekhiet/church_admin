import 'dart:async';

import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/verse_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_verse.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verse_number_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/bring_into_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/announced_error_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/bible_book_picker.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A book, then the chapter and the verse by number: the app holds the list
/// of books, not their text.
class VersePickerSheet extends ConsumerStatefulWidget {
  static Future<AnswerVerse?> show(BuildContext context) =>
      showModalBottomSheet<AnswerVerse>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => const VersePickerSheet(),
      );

  const VersePickerSheet({super.key});

  @override
  ConsumerState<VersePickerSheet> createState() => _VersePickerSheetState();
}

class _VersePickerSheetState extends ConsumerState<VersePickerSheet> {
  late final _books = BibleBooksCubit(
    api: ref.read(coreGroupRulesApiProvider),
  );
  final _form = VerseFormController();
  final _error = GlobalKey();

  @override
  void initState() {
    super.initState();
    unawaited(_books.load());
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return SingleChildScrollView(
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
            builder: (_, state) => switch (state) {
              BibleBooksLoaded(:final books) => BibleBookPicker(
                books: books,
                onPicked: _form.book.setValue,
              ),
              BibleBooksFailed(:final error) => CoreStatusView.retryableError(
                key: VersePickerSheetKeys.loadFailed,
                title: texts.notebookRules.readingItem.booksFailed,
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
                    child: Text(texts.notebook.actions.change),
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
                      labelText: texts.notebookVerses.picker.chapter,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  Expanded(
                    child: AdvancedTextInput<VerseNumberError>(
                      key: VersePickerSheetKeys.verse,
                      field: _form.verse,
                      translateError: (_) => '',
                      labelText: texts.notebookVerses.picker.verse,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                    ),
                  ),
                ],
              ),
              ListenableBuilder(
                listenable: Listenable.merge([_form.chapter, _form.verse]),
                builder: (_, _) {
                  final wrong = [
                    if (_form.chapter.error != null)
                      _range(
                        texts.notebookVerses.picker.chapter,
                        book.chapters,
                      ),
                    if (_form.verse.error != null)
                      _range(
                        texts.notebookVerses.picker.verse,
                        AnswerVerse.maxVerse,
                      ),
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
                child: Text(texts.notebook.actions.done),
              ),
            ],
          ),
        },
      ),
    );
  }

  String _range(String what, int last) =>
      Translations.of(context).notebookVerses.picker
          .outsideRange(field: what, first: 1, last: last);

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
