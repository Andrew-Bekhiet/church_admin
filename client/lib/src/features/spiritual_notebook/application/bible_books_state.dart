import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:equatable/equatable.dart';

/// Where the books a reading is picked from stand.
sealed class BibleBooksState extends Equatable {
  /// None until they are read.
  List<BibleBook>? get books => null;

  /// Whether to ask the Core for them.
  bool get needsLoading => false;

  @override
  List<Object?> get props => [books];

  const BibleBooksState();
}

final class BibleBooksNotAsked extends BibleBooksState {
  @override
  bool get needsLoading => true;

  const BibleBooksNotAsked();
}

final class BibleBooksLoading extends BibleBooksState {
  const BibleBooksLoading();
}

final class BibleBooksLoaded extends BibleBooksState {
  @override
  final List<BibleBook> books;

  const BibleBooksLoaded(this.books);
}

final class BibleBooksFailed extends BibleBooksState {
  final CoreApiException error;

  @override
  bool get needsLoading => true;

  @override
  List<Object?> get props => [error];

  const BibleBooksFailed(this.error);
}
