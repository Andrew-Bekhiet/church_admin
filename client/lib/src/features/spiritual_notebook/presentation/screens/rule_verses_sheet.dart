import 'dart:async';

import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class RuleVersesSheet extends StatefulWidget {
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
    builder: (context) => HeldRuleVersesSheet(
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
    builder: (context) => RuleVersesSheet(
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
  State<RuleVersesSheet> createState() => _RuleVersesSheetState();
}

class _RuleVersesSheetState extends State<RuleVersesSheet> {
  late final _form = SplitVersesFormController(
    isOwn: widget.isOwn,
    held: _heldSplit,
    saved: widget.saved,
  );
  final _books = BibleBooksCubit();
  final _split = VerseSplitCubit();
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

  String get _submitLabel => widget.entry == null ? 'ضيف الآيات' : 'تمام';

  @override
  void initState() {
    super.initState();
    _form.onValuesChanged.addListener(_askSplit);
    _askSplit();
    unawaited(_books.load());
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_form, _dated]),
    builder: (context, child) => UnsavedChangesGuard(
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
                    label: way.label,
                    isSelected: _way == way,
                    onSelected: (_) => setState(() => _way = way),
                  ),
              ],
            ),
            ...switch (_way) {
              VersesWay.split => [
                BlocBuilder<BibleBooksCubit, BibleBooksState>(
                  bloc: _books,
                  builder: (context, books) => SplitVersesFields(
                    form: _form,
                    books: books,
                    onRetryBooks: () => unawaited(_books.load()),
                    sections: _sections,
                    preview: ListenableBuilder(
                      listenable: _form.onValuesChanged,
                      builder: (context, _) =>
                          BlocBuilder<VerseSplitCubit, VerseSplitState>(
                            bloc: _split,
                            builder: (context, state) => SplitVersesOutcome(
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
                  builder: (context, _) =>
                      switch (_dated.passages.fieldValue.firstOrNull) {
                        final passage? => VersesDayPreview(
                          words: passage.inWords,
                          message: passage.message,
                          isOwn: widget.isOwn,
                        ),
                        null => const SizedBox.shrink(),
                      },
                ),
                FilledButton(
                  key: RuleVersesSheetKeys.submit,
                  style: SpiritualNotebookColors.of(context).submitButtonStyle,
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
