import 'dart:async';

import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/dated_verses_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/split_verses_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/verse_split_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/verse_split_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_verses_window.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_by_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/split_verses_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verses_way.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/weekday_set.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/dated_passage_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/held_rule_verses_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/bring_into_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/dated_passage_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/leaving_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/dated_verses_fields.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_choice_chip.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/remove_rule_item_button.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_verses_header.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/split_verses_fields.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/split_verses_outcome.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/unsaved_changes_guard.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/verses_day_preview.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class RuleVersesSheet extends ConsumerStatefulWidget {
  /// Closes with a [SetRuleVerses], a [RemoveRuleItem] or nothing. [saved] is
  /// the item as the Core holds it.
  static Future<RuleItemEdit?> show(
    BuildContext context, {
    required RuleEntry entry,
    required CairoDay startsOn,
    bool isOwn = false,
    RuleItemByDay? saved,
    CairoDay? endsOn,
  }) => showModalBottomSheet<RuleItemEdit>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: false,
    enableDrag: false,
    builder: (_) => HeldRuleVersesSheet(
      entry: entry,
      sheetWith: (books) => RuleVersesSheet(
        entry: entry,
        saved: saved,
        books: books,
        startsOn: startsOn,
        endsOn: endsOn,
        isOwn: isOwn,
      ),
    ),
  );

  static Future<NewVersesItem?> showNew(
    BuildContext context, {
    required CairoDay startsOn,
    bool isOwn = false,
    CairoDay? endsOn,
  }) => showModalBottomSheet<NewVersesItem>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: false,
    enableDrag: false,
    builder: (_) => RuleVersesSheet(
      startsOn: startsOn,
      endsOn: endsOn,
      isOwn: isOwn,
    ),
  );

  final CairoDay startsOn;
  final CairoDay? endsOn;
  final bool isOwn;

  /// The item to edit; none for a new one.
  final RuleEntry? entry;

  final RuleItemByDay? saved;

  /// The books, read before an item of the rule is filled in.
  final List<BibleBook> books;

  const RuleVersesSheet({
    required this.startsOn,
    this.isOwn = false,
    this.books = const [],
    this.endsOn,
    this.entry,
    this.saved,
    super.key,
  });

  @override
  ConsumerState<RuleVersesSheet> createState() => _RuleVersesSheetState();
}

class _RuleVersesSheetState extends ConsumerState<RuleVersesSheet> {
  late final _form = SplitVersesFormController(
    isOwn: widget.isOwn,
    held: _heldSplit,
    saved: widget.saved,
  );
  late final _books = BibleBooksCubit(
    api: ref.read(coreGroupRulesApiProvider),
  );
  late final _split = VerseSplitCubit(
    api: ref.read(coreGroupRulesApiProvider),
  );
  late final _dated = DatedVersesFormController(
    held: switch (widget.entry?.item.verses) {
      final DatedVerses dated => dated,
      _ => null,
    },
  );
  late final _window = DatedVersesWindow.of(
    today: CairoDay.today(),
    startsOn: widget.startsOn,
    endsOn: widget.endsOn,
  );
  final SplitSections _sections = (
    numbers: GlobalKey(),
    days: GlobalKey(),
    message: GlobalKey(),
  );
  late VersesWay _way = switch (widget.entry?.item.verses) {
    DatedVerses() => VersesWay.byDay,
    _ => VersesWay.split,
  };

  HeldSplit? get _heldSplit => switch (widget.entry?.item.verses) {
    final SplitVerses split => (
      split: split,
      book: widget.books.firstWhereOrNull((book) => book.code == split.book),
      days: widget.entry?.lastHeld?.days ?? WeekdaySet.everyDay.days,
    ),
    _ => null,
  };

  String get _submitLabel {
    final texts = Translations.of(context);

    return widget.entry == null
        ? texts.notebookVerses.sheet.add
        : texts.notebook.actions.done;
  }

  @override
  void initState() {
    super.initState();
    _form.onValuesChanged.addListener(_askSplit);
    _askSplit();
    unawaited(_books.load());
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([_form, _dated]),
      builder: (_, child) => UnsavedChangesGuard(
        hasUnsavedChanges: _form.value.wasModified || _dated.value.wasModified,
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
              RuleVersesHeader(onClose: _close),
              Wrap(
                spacing: 6,
                children: [
                  for (final way in VersesWay.values)
                    NotebookChoiceChip(
                      key: RuleVersesSheetKeys.wayFor(way),
                      label: texts.notebookVerses.way(way: way),
                      isSelected: _way == way,
                      onSelected: (_) => setState(() => _way = way),
                    ),
                ],
              ),
              ...switch (_way) {
                VersesWay.split => [
                  BlocBuilder<BibleBooksCubit, BibleBooksState>(
                    bloc: _books,
                    builder: (_, books) => SplitVersesFields(
                      form: _form,
                      books: books,
                      onRetryBooks: () => unawaited(_books.load()),
                      sections: _sections,
                      preview: ListenableBuilder(
                        listenable: _form.onValuesChanged,
                        builder: (_, _) =>
                            BlocBuilder<VerseSplitCubit, VerseSplitState>(
                              bloc: _split,
                              builder: (_, state) => SplitVersesOutcome(
                                state: state,
                                onRetry: _split.retry,
                                recountedFrom: _form.recountedFrom,
                                bookName: _form.book.fieldValue?.name,
                                message: _form.writtenMessage,
                                isOwn: widget.isOwn,
                                endsOn: widget.endsOn,
                              ),
                            ),
                      ),
                    ),
                  ),
                  AdvancedFieldBuilder<BibleBook?, SplitVersesError>(
                    field: _form.book,
                    builder: (context, book, _) => book.value == null
                        ? const SizedBox.shrink()
                        : FilledButton(
                            key: RuleVersesSheetKeys.submit,
                            style: SpiritualNotebookColors.of(
                              context,
                            ).submitButtonStyle,
                            onPressed: () => unawaited(_submitSplit()),
                            child: Text(_submitLabel),
                          ),
                  ),
                ],
                VersesWay.byDay => [
                  DatedVersesFields(
                    form: _dated,
                    window: _window,
                    onAdd: () => unawaited(_writeDay()),
                    onEdit: (passage) => unawaited(_writeDay(passage)),
                  ),
                  ListenableBuilder(
                    listenable: _dated.onValuesChanged,
                    builder: (_, _) =>
                        switch (_dated.passages.fieldValue.firstOrNull) {
                          final passage? => VersesDayPreview(
                            words: passage.passageIn(texts),
                            message: passage.message,
                            isOwn: widget.isOwn,
                          ),
                          null => const SizedBox.shrink(),
                        },
                  ),
                  FilledButton(
                    key: RuleVersesSheetKeys.submit,
                    style: SpiritualNotebookColors.of(context)
                        .submitButtonStyle,
                    onPressed: () => unawaited(_submitDated()),
                    child: Text(_submitLabel),
                  ),
                ],
              },
              if (widget.entry case final HeldRuleEntry entry)
                RemoveRuleItemButton(
                  key: RuleVersesSheetKeys.remove,
                  onPressed: () => _remove(entry.item),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _close() {
    // Through the guard, as the back button goes.
    if (context.isCurrentRoute) Navigator.maybePop(context);
  }

  void _remove(RuleItem item) =>
      context.popIfCurrent<RuleItemEdit?>(RemoveRuleItem(item));

  void _askSplit() => _split.ask(_form.choiceFrom(widget.startsOn.wire));

  Future<void> _writeDay([DatedPassage? editing]) async {
    if (!context.isCurrentRoute) return;
    final passage = await DatedPassageSheet.show(
      context,
      books: _books,
      window: _window,
      takenDates: _dated.takenDates(except: editing),
      editing: editing,
      isOwn: widget.isOwn,
    );
    if (passage != null && mounted) _dated.put(passage, replacing: editing);
  }

  Future<void> _submitDated() async {
    final chosen = await _dated.validatedVerses();
    if (chosen != null && mounted) _popChosen(chosen);
  }

  Future<void> _submitSplit() async {
    final chosen = await _form.validatedVerses();
    if (!mounted) return;
    if (chosen != null) return _popChosen(chosen);
    final isNumberWrong =
        _form.chapter.error != null || _form.perDay.error != null;
    await (isNumberWrong
            ? _sections.numbers
            : _form.days.error != null
            ? _sections.days
            : _sections.message)
        .bringIntoView();
  }

  void _popChosen(NewVersesItem chosen) {
    switch (widget.entry) {
      case final entry?:
        context.popIfCurrent<RuleItemEdit?>(
          SetRuleVerses(entry.item, chosen.verses, days: chosen.days),
        );

      case null:
        context.popIfCurrent<NewVersesItem?>(chosen);
    }
  }

  @override
  void dispose() {
    unawaited(_split.close());
    unawaited(_books.close());
    _form.dispose();
    _dated.dispose();

    super.dispose();
  }
}

abstract final class RuleVersesSheetKeys extends WidgetKeys {
  static const Key close = ValueKey((RuleVersesSheetKeys, #close));
  static const Key submit = ValueKey((RuleVersesSheetKeys, #submit));
  static const Key remove = ValueKey((RuleVersesSheetKeys, #remove));
  static const Key recounted = ValueKey((RuleVersesSheetKeys, #recounted));

  static Key wayFor(VersesWay way) =>
      ValueKey((RuleVersesSheetKeys, #wayFor, way));
}
