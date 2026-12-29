import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/dated_passage_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/verse_counts_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/verse_counts_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_verses_window.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/bring_into_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_picker.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/leaving_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/dated_passage_fields.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/retryable_error_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_inline_progress.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/unsaved_changes_guard.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class DatedPassageSheet extends ConsumerStatefulWidget {
  static Future<DatedPassage?> show(
    BuildContext context, {
    required BibleBooksCubit books,
    required DatedVersesWindow window,
    required Set<String> takenDates,
    bool isOwn = false,
    DatedPassage? editing,
  }) => showModalBottomSheet<DatedPassage>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: false,
    enableDrag: false,
    builder: (_) => DatedPassageSheet(
      books: books,
      window: window,
      takenDates: takenDates,
      editing: editing,
      isOwn: isOwn,
    ),
  );

  final BibleBooksCubit books;
  final DatedVersesWindow window;
  final Set<String> takenDates;
  final DatedPassage? editing;
  final bool isOwn;

  const DatedPassageSheet({
    required this.books,
    required this.window,
    required this.takenDates,
    this.isOwn = false,
    this.editing,
    super.key,
  });

  @override
  ConsumerState<DatedPassageSheet> createState() => _DatedPassageSheetState();
}

class _DatedPassageSheetState extends ConsumerState<DatedPassageSheet> {
  late final _counts = VerseCountsCubit(
    api: ref.read(coreGroupRulesApiProvider),
  );
  final PassageSections _sections = (
    date: GlobalKey(),
    book: GlobalKey(),
    chapter: GlobalKey(),
    from: GlobalKey(),
    to: GlobalKey(),
    message: GlobalKey(),
  );
  late final _form = DatedPassageFormController(
    window: widget.window,
    takenDates: widget.takenDates,
    editing: widget.editing,
    editingBook: widget.books.state.books?.firstWhereOrNull(
      (book) => book.code == widget.editing?.book,
    ),
    isOwn: widget.isOwn,
    readCounts: () => switch (_counts.state) {
      VerseCountsLoaded(:final counts) => counts,
      _ => const [],
    },
  );

  @override
  void initState() {
    super.initState();
    unawaited(_counts.load());
    unawaited(widget.books.load());
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return ValueListenableBuilder(
      valueListenable: _form,
      builder: (_, form, child) => UnsavedChangesGuard(
        hasUnsavedChanges: form.wasModified,
        isSaving: false,
        words: LeavingWords.ruleEditor(isSaving: false),
        child: child ?? const SizedBox.shrink(),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.only(
            start: 20,
            top: 12,
            end: 20,
            bottom: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.editing == null
                          ? texts.notebookVerses.dated.addDay
                          : texts.notebookVerses.dated.editDay,
                      style: TextTheme.of(context).titleLarge,
                    ),
                  ),
                  IconButton(
                    key: DatedPassageSheetKeys.close,
                    tooltip: texts.notebook.actions.close,
                    icon: const Icon(Symbols.close),
                    onPressed: () {
                      if (context.isCurrentRoute) Navigator.maybePop(context);
                    },
                  ),
                ],
              ),
              BlocBuilder<BibleBooksCubit, BibleBooksState>(
                bloc: widget.books,
                builder: (_, books) => DatedPassageFields(
                  form: _form,
                  books: books,
                  onRetryBooks: () => unawaited(widget.books.load()),
                  onPickDate: () => unawaited(_pickDate()),
                  sections: _sections,
                ),
              ),
              BlocBuilder<VerseCountsCubit, VerseCountsState>(
                bloc: _counts,
                builder: (context, counts) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    switch (counts) {
                      VerseCountsNotAsked() ||
                      VerseCountsLoading() => const Center(
                        child: ServantInlineProgress(
                          progressKey: DatedPassageSheetKeys.countsLoading,
                          dimension: 24,
                        ),
                      ),
                      VerseCountsFailed(:final error) => RetryableErrorText(
                        message: error.userMessage,
                        textKey: DatedPassageSheetKeys.countsError,
                        retryKey: DatedPassageSheetKeys.countsRetry,
                        onRetry: () => unawaited(_counts.load()),
                      ),
                      VerseCountsLoaded() => const SizedBox.shrink(),
                    },
                    FilledButton(
                      key: DatedPassageSheetKeys.submit,
                      style: SpiritualNotebookColors.of(context)
                          .submitButtonStyle,
                      onPressed: counts is VerseCountsLoaded
                          ? () => unawaited(_submit())
                          : null,
                      child: Text(
                        widget.editing == null
                            ? texts.notebookVerses.dated.submitDay
                            : texts.notebook.actions.done,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final window = widget.window;
    if (!context.isCurrentRoute || window.isEmpty) return;
    final day = await CairoDayPicker.show(
      context,
      first: window.first,
      initial: window.clamp(_form.date.fieldValue ?? window.first),
      last: window.last,
    );
    if (day != null && mounted) _form.date.setValue(day);
  }

  Future<void> _submit() async {
    final passage = await _form.validatedPassage();
    if (!mounted) return;
    if (passage != null) {
      return context.popIfCurrent<DatedPassage?>(passage);
    }
    await [
      (_form.date.error, _sections.date),
      (_form.book.error, _sections.book),
      (_form.chapter.error, _sections.chapter),
      (_form.fromVerse.error, _sections.from),
      (_form.toVerse.error, _sections.to),
      (_form.message.error, _sections.message),
    ].firstWhereOrNull((field) => field.$1 != null)?.$2.bringIntoView();
  }

  @override
  void dispose() {
    unawaited(_counts.close());
    _form.dispose();

    super.dispose();
  }
}

abstract final class DatedPassageSheetKeys extends WidgetKeys {
  static const Key close = ValueKey((DatedPassageSheetKeys, #close));
  static const Key submit = ValueKey((DatedPassageSheetKeys, #submit));
  static const Key countsLoading = ValueKey(
    (DatedPassageSheetKeys, #countsLoading),
  );
  static const Key countsError = ValueKey(
    (DatedPassageSheetKeys, #countsError),
  );
  static const Key countsRetry = ValueKey(
    (DatedPassageSheetKeys, #countsRetry),
  );
}
