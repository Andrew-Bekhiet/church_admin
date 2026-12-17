import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

/// The rule being written, the books a reading can take and whether a save is
/// on its way.
class GroupRuleEditorState extends Equatable {
  final GroupRuleDraft draft;

  /// The books a reading can take, once read.
  final List<BibleBook>? books;
  final bool isLoadingBooks;
  final CoreApiException? booksError;
  final bool isSaving;

  @override
  List<Object?> get props => [
    draft,
    books,
    isLoadingBooks,
    booksError,
    isSaving,
  ];

  const GroupRuleEditorState({
    required this.draft,
    this.isLoadingBooks = false,
    this.isSaving = false,
    this.books,
    this.booksError,
  });

  GroupRuleEditorState.from(GroupRuleEditorState state)
    : this(
        draft: state.draft,
        books: state.books,
        isLoadingBooks: state.isLoadingBooks,
        booksError: state.booksError,
        isSaving: state.isSaving,
      );

  GroupRuleEditorState copyWith({GroupRuleDraft? draft, bool? isSaving}) =>
      GroupRuleEditorState(
        draft: draft ?? this.draft,
        books: books,
        isLoadingBooks: isLoadingBooks,
        booksError: booksError,
        isSaving: isSaving ?? this.isSaving,
      );

  /// The same draft with the book list as it now stands.
  GroupRuleEditorState withBooks({
    bool isLoading = false,
    List<BibleBook>? books,
    CoreApiException? error,
  }) => GroupRuleEditorState(
    draft: draft,
    books: books ?? this.books,
    isLoadingBooks: isLoading,
    booksError: error,
    isSaving: isSaving,
  );
}

/// Saved: the editor closes with the rule the Core answered.
final class GroupRuleEditorSaved extends GroupRuleEditorState {
  final GroupRule saved;

  @override
  List<Object?> get props => [...super.props, saved];

  GroupRuleEditorSaved.from(super.state, this.saved) : super.from();
}

/// The Core did not take it; the draft stays as it was.
final class GroupRuleEditorSaveFailed extends GroupRuleEditorState {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  GroupRuleEditorSaveFailed.from(super.state, this.error) : super.from();
}
