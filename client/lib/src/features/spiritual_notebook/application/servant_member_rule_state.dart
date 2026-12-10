import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

sealed class ServantMemberRuleState extends Equatable {
  const ServantMemberRuleState();
}

final class ServantMemberRuleLoading extends ServantMemberRuleState {
  @override
  List<Object?> get props => [];

  const ServantMemberRuleLoading();
}

/// Follow-up is off (`spiritual_notebook_supervision`): «قريبا», and nothing
/// was asked of the Core.
final class ServantMemberRuleComingSoon extends ServantMemberRuleState {
  @override
  List<Object?> get props => [];

  const ServantMemberRuleComingSoon();
}

final class ServantMemberRuleLoadFailed extends ServantMemberRuleState {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const ServantMemberRuleLoadFailed(this.error);
}

/// A member's rule and level.
class ServantMemberRuleLoaded extends ServantMemberRuleState {
  final RuleView rule;

  /// His level and part as last known; null when not known.
  final int? level;
  final int? part;

  /// Whether the servant may change the rule and the level (`set_rule`).
  final bool canSetRule;

  /// The free items and readings «+ بند» added since the rule was read,
  /// each with its key; the editor puts each on every day of the week.
  final List<RuleItem> addedItems;

  /// The books a reading can take, once read.
  final List<BibleBook>? books;
  final bool isLoadingBooks;
  final CoreApiException? booksError;

  @override
  List<Object?> get props => [
    rule,
    level,
    part,
    canSetRule,
    addedItems,
    books,
    isLoadingBooks,
    booksError,
  ];

  const ServantMemberRuleLoaded({
    required this.rule,
    required this.canSetRule,
    this.addedItems = const [],
    this.isLoadingBooks = false,
    this.level,
    this.part,
    this.books,
    this.booksError,
  });

  ServantMemberRuleLoaded.from(ServantMemberRuleLoaded loaded)
    : this(
        rule: loaded.rule,
        level: loaded.level,
        part: loaded.part,
        canSetRule: loaded.canSetRule,
        addedItems: loaded.addedItems,
        books: loaded.books,
        isLoadingBooks: loaded.isLoadingBooks,
        booksError: loaded.booksError,
      );

  ServantMemberRuleLoaded copyWith({
    RuleView? rule,
    int? level,
    int? part,
    bool? canSetRule,
    List<RuleItem>? addedItems,
  }) => ServantMemberRuleLoaded(
    rule: rule ?? this.rule,
    level: level ?? this.level,
    part: part ?? this.part,
    canSetRule: canSetRule ?? this.canSetRule,
    addedItems: addedItems ?? this.addedItems,
    books: books,
    isLoadingBooks: isLoadingBooks,
    booksError: booksError,
  );

  /// The same rule with the book list as it now stands.
  ServantMemberRuleLoaded withBooks({
    bool isLoading = false,
    List<BibleBook>? books,
    CoreApiException? error,
  }) => ServantMemberRuleLoaded(
    rule: rule,
    level: level,
    part: part,
    canSetRule: canSetRule,
    addedItems: addedItems,
    books: books ?? this.books,
    isLoadingBooks: isLoading,
    booksError: error,
  );
}

/// A rule or a level is on its way: every change waits for it.
final class ServantMemberRuleSaving extends ServantMemberRuleLoaded {
  ServantMemberRuleSaving.from(super.loaded) : super.from();

  /// Still on its way: books that arrive meanwhile do not end it.
  @override
  ServantMemberRuleSaving withBooks({
    bool isLoading = false,
    List<BibleBook>? books,
    CoreApiException? error,
  }) => ServantMemberRuleSaving.from(
    super.withBooks(isLoading: isLoading, books: books, error: error),
  );
}

final class ServantMemberRuleSaved extends ServantMemberRuleLoaded {
  ServantMemberRuleSaved.from(super.loaded) : super.from();
}

/// The new level and part start on [levelSince].
final class ServantMemberLevelSaved extends ServantMemberRuleLoaded {
  final String levelSince;

  @override
  List<Object?> get props => [...super.props, levelSince];

  ServantMemberLevelSaved.from(super.loaded, this.levelSince) : super.from();
}

final class ServantMemberRuleSaveFailed extends ServantMemberRuleLoaded {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  ServantMemberRuleSaveFailed.from(super.loaded, this.error) : super.from();
}
