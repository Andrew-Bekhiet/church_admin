import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft_problem.dart';
import 'package:equatable/equatable.dart';

sealed class GroupRuleEditorState extends Equatable {
  final GroupRuleDraft draft;
  final GroupRuleDraft openedDraft;
  final BibleBooksState bibleBooks;

  /// Set by the first try to save.
  final bool showsProblem;

  bool get isSaving => false;

  bool get acceptsEdits => true;

  bool get hasUnsavedChanges => draft.isChangedFrom(openedDraft);

  CoreApiException? get saveError => null;

  GroupRuleDraftProblem? get datesProblem =>
      _shownProblem?.isAboutDates ?? false ? _shownProblem : null;

  GroupRuleDraftProblem? get itemsProblem =>
      datesProblem == null ? _shownProblem : null;

  GroupRuleDraftProblem? get _shownProblem =>
      showsProblem ? draft.problem : null;

  @override
  List<Object?> get props => [draft, openedDraft, bibleBooks, showsProblem];

  const GroupRuleEditorState({
    required this.draft,
    required this.openedDraft,
    this.bibleBooks = const BibleBooksNotAsked(),
    this.showsProblem = false,
  });

  GroupRuleEditorState.from(
    GroupRuleEditorState state, {
    BibleBooksState? bibleBooks,
  }) : this(
         draft: state.draft,
         openedDraft: state.openedDraft,
         bibleBooks: bibleBooks ?? state.bibleBooks,
         showsProblem: state.showsProblem,
       );

  GroupRuleEditorEditing editedWith({
    GroupRuleDraft? draft,
    bool? showsProblem,
  }) => GroupRuleEditorEditing(
    draft: draft ?? this.draft,
    openedDraft: openedDraft,
    bibleBooks: bibleBooks,
    showsProblem: showsProblem ?? this.showsProblem,
  );

  /// The same edit once [today] is the present day.
  GroupRuleEditorEditing withToday(CairoDay today) => GroupRuleEditorEditing(
    draft: draft.withToday(today),
    openedDraft: openedDraft.withToday(today),
    bibleBooks: bibleBooks,
    showsProblem: showsProblem,
  );

  GroupRuleEditorState withBooks(BibleBooksState books);
}

final class GroupRuleEditorEditing extends GroupRuleEditorState {
  const GroupRuleEditorEditing({
    required super.draft,
    required super.openedDraft,
    super.bibleBooks,
    super.showsProblem,
  });

  const GroupRuleEditorEditing.opening(GroupRuleDraft draft)
    : super(draft: draft, openedDraft: draft);

  GroupRuleEditorEditing.from(super.state, {super.bibleBooks}) : super.from();

  @override
  GroupRuleEditorEditing withBooks(BibleBooksState books) =>
      GroupRuleEditorEditing.from(this, bibleBooks: books);
}

final class GroupRuleEditorSaving extends GroupRuleEditorState {
  @override
  bool get isSaving => true;

  @override
  bool get acceptsEdits => false;

  GroupRuleEditorSaving.from(super.state, {super.bibleBooks}) : super.from();

  @override
  GroupRuleEditorSaving withBooks(BibleBooksState books) =>
      GroupRuleEditorSaving.from(this, bibleBooks: books);
}

final class GroupRuleEditorSaved extends GroupRuleEditorState {
  final GroupRule saved;

  @override
  bool get acceptsEdits => false;

  @override
  bool get hasUnsavedChanges => false;

  @override
  List<Object?> get props => [...super.props, saved];

  GroupRuleEditorSaved.from(super.state, this.saved) : super.from();

  /// Nothing more to show: a second state would tell of the save again.
  @override
  GroupRuleEditorSaved withBooks(BibleBooksState books) => this;
}

/// The Core did not take it; the draft stays as it was.
final class GroupRuleEditorSaveFailed extends GroupRuleEditorState {
  @override
  final CoreApiException saveError;

  @override
  List<Object?> get props => [...super.props, saveError];

  GroupRuleEditorSaveFailed.from(
    super.state,
    this.saveError, {
    super.bibleBooks,
  }) : super.from();

  @override
  GroupRuleEditorSaveFailed withBooks(BibleBooksState books) =>
      GroupRuleEditorSaveFailed.from(this, saveError, bibleBooks: books);
}
