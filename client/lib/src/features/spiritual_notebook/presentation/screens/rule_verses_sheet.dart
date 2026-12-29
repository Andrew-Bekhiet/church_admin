import 'dart:async';

import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class RuleVersesSheet extends StatefulWidget {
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
    builder: (context) =>
        RuleVersesSheet(startsOn: startsOn, endsOn: endsOn, isOwn: isOwn),
  );

  final CairoDay startsOn;
  final CairoDay? endsOn;
  final bool isOwn;

  const RuleVersesSheet({
    required this.startsOn,
    this.isOwn = false,
    this.endsOn,
    super.key,
  });

  @override
  State<RuleVersesSheet> createState() => _RuleVersesSheetState();
}

class _RuleVersesSheetState extends State<RuleVersesSheet> {
  late final _form = SplitVersesFormController(isOwn: widget.isOwn);
  final _books = BibleBooksCubit();
  final _split = VerseSplitCubit();
  final _dated = DatedVersesFormController();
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
  VersesWay _way = VersesWay.split;

  @override
  void initState() {
    super.initState();
    _form.onValuesChanged.addListener(_askSplit);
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
            Row(
              children: [
                Expanded(
                  child: Text(
                    AddRuleItemChoice.verses.label,
                    style: TextTheme.of(context).titleLarge,
                  ),
                ),
                IconButton(
                  key: RuleVersesSheetKeys.close,
                  tooltip: 'إغلاق',
                  icon: const Icon(Symbols.close),
                  onPressed: () {
                    // Through the guard, as the back button goes.
                    if (context.isCurrentRoute) Navigator.maybePop(context);
                  },
                ),
              ],
            ),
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
                    preview: BlocBuilder<VerseSplitCubit, VerseSplitState>(
                      bloc: _split,
                      builder: (context, state) => VerseSplitPreview(
                        state: state,
                        onRetry: _split.retry,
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
                          child: const Text('ضيف الآيات'),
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
                FilledButton(
                  key: RuleVersesSheetKeys.submit,
                  style: SpiritualNotebookColors.of(context).submitButtonStyle,
                  onPressed: () => unawaited(_submitDated()),
                  child: const Text('ضيف الآيات'),
                ),
              ],
            },
          ],
        ),
      ),
    ),
  );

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
    if (chosen != null && mounted) {
      context.popIfCurrent<NewVersesItem?>(chosen);
    }
  }

  Future<void> _submitSplit() async {
    final chosen = await _form.validatedVerses();
    if (!mounted) return;
    if (chosen != null) return context.popIfCurrent<NewVersesItem?>(chosen);
    final isNumberWrong =
        _form.chapter.error != null || _form.perDay.error != null;
    await (isNumberWrong
            ? _sections.numbers
            : _form.days.error != null
            ? _sections.days
            : _sections.message)
        .bringIntoView();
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

  static Key wayFor(VersesWay way) =>
      ValueKey((RuleVersesSheetKeys, #wayFor, way));
}
