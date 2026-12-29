import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_item_add_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_rule_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/rule_questions_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_items.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/rule_suggestions.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/rule_verses_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/leaving_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/own_rule_save_error_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/add_rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/own_items_editor.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/unsaved_changes_guard.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/rule_questions_access.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Where the servant changes the items he added to his own rule.
class OwnItemsScreen extends ConsumerStatefulWidget {
  final String profileId;

  /// The item to open once his items are read.
  final String? itemKey;

  final ValueChanged<OwnItems> onSaved;

  const OwnItemsScreen({
    required this.profileId,
    required this.onSaved,
    this.itemKey,
    super.key,
  });

  @override
  ConsumerState<OwnItemsScreen> createState() => _OwnItemsScreenState();
}

class _OwnItemsScreenState extends ConsumerState<OwnItemsScreen> {
  late final OwnRuleCubit _cubit = OwnRuleCubit(
    profileId: widget.profileId,
    notebookApi: ref.read(coreNotebookApiProvider),
  );

  late final BibleBooksCubit _books = BibleBooksCubit(
    api: ref.read(coreGroupRulesApiProvider),
  );

  // None while questions are off, so nothing is asked of the Core.
  RuleQuestionsCubit? _questions;

  late final _suggestions = switch (_questions) {
    final questions? => (ValueChanged<String> onChosen) => RuleSuggestions(
      questions: questions,
      onChosen: onChosen,
    ),
    null => null,
  };

  bool _isItemOpened = false;

  // Nothing opens over a save, and nothing is saved under what is open.
  bool get _isOpenToTaps =>
      context.isCurrentRoute && _cubit.state is! OwnRuleSaving;

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load());
    if (ref
        .read(spiritualNotebookBootstrapCubitProvider)
        .state
        .hasRuleQuestionsWith(ref.read(featureFlagsRepoProvider))) {
      final questions = _questions = RuleQuestionsCubit(
        questionsApi: ref.read(coreQuestionsApiProvider),
      );
      unawaited(questions.load());
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final bibleBooks = _books;

    return BlocConsumer<OwnRuleCubit, OwnRuleState>(
      bloc: _cubit,
      listener: _onState,
      builder: (_, state) => UnsavedChangesGuard(
        hasUnsavedChanges: state is OwnRuleEditing && state.hasUnsavedChanges,
        isSaving: state is OwnRuleSaving,
        words: LeavingWords.ruleEditor(isSaving: state is OwnRuleSaving),
        child: Scaffold(
          appBar: AppBar(title: Text(texts.notebookRules.ownItems.title)),
          bottomNavigationBar: switch (state) {
            final OwnRuleEditing own => RuleSaveBar(
              label: texts.notebook.actions.saveNow,
              isSaving: own is OwnRuleSaving,
              error: switch ((own.overfullDay, own)) {
                (final day?, _) => texts.notebookRules.ownItems.dayOverfull(
                  day: texts.notebook.weekday(weekday: day),
                  max: OwnRuleEditing.maxItemsPerDay,
                ),
                (null, final OwnRuleNotSaved notSaved) => notSaved.inWords,
                _ => null,
              },
              onSave: own.canSave ? _save : null,
            ),
            _ => null,
          },
          body: switch (state) {
            OwnRuleLoading() => const NotebookSkeleton.page(
              key: OwnItemsScreenKeys.loading,
              shape: NotebookSkeletonShape.rule,
            ),
            OwnRuleHidden() => CoreStatusView(
              key: OwnItemsScreenKeys.hidden,
              icon: Symbols.info,
              title: texts.notebookRules.ownItems.unavailableTitle,
              subtitle: texts.notebookRules.ownItems.unavailableHint,
            ),
            OwnRuleLoadFailed(:final error) => CoreStatusView.retryableError(
              key: OwnItemsScreenKeys.loadFailed,
              title: texts.notebookRules.ownItems.loadFailed,
              message: error.userMessage,
              onRetry: () => unawaited(_cubit.load()),
            ),
            final OwnRuleEditing own => OwnItemsEditor(
              key: OwnItemsScreenKeys.editor,
              entries: own.entries,
              isSaving: own is OwnRuleSaving,
              asksQuestions: _questions != null,
              locksVerses: !ref
                  .read(spiritualNotebookBootstrapCubitProvider)
                  .state
                  .hasRuleVersesWith(ref.read(featureFlagsRepoProvider)),
              onEditItem: (entry) => unawaited(_editItem(entry)),
              onAddItem: () => unawaited(_addItem(bibleBooks)),
            ),
          },
        ),
      ),
    );
  }

  void _onState(BuildContext _, OwnRuleState state) {
    final texts = Translations.of(context);

    switch (state) {
      case OwnRuleSaved(:final leftOut):
        _say(switch (leftOut) {
          [] => texts.notebookRules.ownItems.saved,
          [final item] => texts.notebookRules.ownItems.savedWithoutOne(
            item: item.nameInRuleIn(texts),
          ),
          _ => texts.notebookRules.ownItems.savedWithoutSome(
            items: leftOut
                .map((item) => item.nameInRuleIn(texts))
                .join(texts.notebook.listSeparator),
          ),
        });
        widget.onSaved(state.saved);
      case OwnRuleEditing() when !_isItemOpened:
        _isItemOpened = true;
        final entry = state.entries.firstWhereOrNull(
          (entry) => entry.item.key == widget.itemKey,
        );
        if (entry != null) unawaited(_editItem(entry));
      case _:
    }
  }

  void _say(String message) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message, key: OwnItemsScreenKeys.outcome)),
  );

  void _save() {
    if (context.isCurrentRoute) unawaited(_cubit.save());
  }

  Future<void> _editItem(RuleEntry entry) async {
    final state = _cubit.state;
    if (!_isOpenToTaps || state is! OwnRuleEditing) return;
    final item = entry.item;
    final isLocked = switch (item) {
      RuleItem(question: _?) => _questions == null,
      RuleItem(verses: UnknownVerses()) => true,
      RuleItem(verses: _?) =>
        !ref
            .read(spiritualNotebookBootstrapCubitProvider)
            .state
            .hasRuleVersesWith(ref.read(featureFlagsRepoProvider)),
      _ => false,
    };
    if (isLocked) return;
    final edit = await switch (item) {
      RuleItem(question: _?) => QuestionSheet.show(
        context,
        entry: entry,
        suggestions: _suggestions,
        isOwn: true,
      ),
      RuleItem(verses: _?) => RuleVersesSheet.show(
        context,
        entry: entry,
        saved: state.savedWeek.itemWith(item.key),
        startsOn: CairoDay.today(),
        isOwn: true,
      ),
      _ => RuleItemSheet.show(context, entry: entry),
    };
    if (edit != null) _cubit.editItem(edit);
  }

  Future<void> _addItem(BibleBooksCubit bibleBooks) async {
    if (!_isOpenToTaps) return;
    final bootstrap = ref.read(spiritualNotebookBootstrapCubitProvider);
    final featureFlags = ref.read(featureFlagsRepoProvider);
    final item = await AddRuleItemSheet.pickNewItem(
      context,
      writeQuestion: () => QuestionSheet.showNew(
        context,
        isOwn: true,
        suggestions: _suggestions,
      ),
      writeVerses: () => RuleVersesSheet.showNew(
        context,
        isOwn: true,
        startsOn: CairoDay.today(),
      ),
      sheet: (_) => BlocBuilder<OwnRuleCubit, OwnRuleState>(
        bloc: _cubit,
        builder: (_, state) {
          final own = switch (state) {
            final OwnRuleEditing own => own,
            _ => null,
          };

          return BlocBuilder<BibleBooksCubit, BibleBooksState>(
            bloc: bibleBooks,
            builder: (_, books) => AddRuleItemSheet(
              programItems: own?.programItemsToAdd ?? const [],
              books: books.books,
              booksFailed: books is BibleBooksFailed,
              onLoadBooks: () => unawaited(bibleBooks.load()),
              offersQuestions: _questions != null,
              offersVerses: bootstrap.state.hasRuleVersesWith(featureFlags),
            ),
          );
        },
      ),
    );
    if (item != null) _add(item);
  }

  void _add(NewRuleItem item) {
    final texts = Translations.of(context).notebookRules;
    final result = _cubit.addItem(item);
    if (!mounted) return;
    switch (result) {
      case OwnItemAdded():
        break;
      case OwnItemDayFull(:final weekday):
        _say(
          texts.ownItems.dayFull(
            day: Translations.of(context).notebook.weekday(weekday: weekday),
            max: OwnRuleEditing.maxItemsPerDay,
          ),
        );
      case OwnItemNotTaken():
        _say(texts.ownItems.notAdded);
    }
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    unawaited(_books.close());
    unawaited(_questions?.close());

    super.dispose();
  }
}

abstract final class OwnItemsScreenKeys extends WidgetKeys {
  static const Key loading = ValueKey((OwnItemsScreenKeys, #loading));
  static const Key hidden = ValueKey((OwnItemsScreenKeys, #hidden));
  static const Key loadFailed = ValueKey((OwnItemsScreenKeys, #loadFailed));
  static const Key editor = ValueKey((OwnItemsScreenKeys, #editor));
  static const Key outcome = ValueKey((OwnItemsScreenKeys, #outcome));
}
