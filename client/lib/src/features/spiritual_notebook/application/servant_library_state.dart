import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/library_book.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

sealed class ServantLibraryState extends Equatable {
  const ServantLibraryState();
}

final class ServantLibraryLoading extends ServantLibraryState {
  @override
  List<Object?> get props => [];

  const ServantLibraryLoading();
}

/// 403 `feature_disabled`: the library is off everywhere he serves, so its tab
/// is hidden.
final class ServantLibraryFeatureDisabled extends ServantLibraryState {
  @override
  List<Object?> get props => [];

  const ServantLibraryFeatureDisabled();
}

final class ServantLibraryLoadFailed extends ServantLibraryState {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const ServantLibraryLoadFailed(this.error);
}

/// The church's books, newest first.
class ServantLibraryLoaded extends ServantLibraryState {
  final List<LibraryBook> books;

  /// Whether he may add and remove books: the priest only.
  final bool canManageBooks;

  int get totalOpened => books.map((b) => b.openedCount).sum;

  int get totalFinished => books.map((b) => b.finishedCount).sum;

  @override
  List<Object?> get props => [books, canManageBooks];

  const ServantLibraryLoaded({
    required this.books,
    required this.canManageBooks,
  });

  ServantLibraryLoaded.from(ServantLibraryLoaded loaded)
    : this(books: loaded.books, canManageBooks: loaded.canManageBooks);

  ServantLibraryLoaded copyWith({
    List<LibraryBook>? books,
    bool? canManageBooks,
  }) => ServantLibraryLoaded(
    books: books ?? this.books,
    canManageBooks: canManageBooks ?? this.canManageBooks,
  );
}

/// A book is being added or removed: both wait for it.
final class ServantLibrarySubmitting extends ServantLibraryLoaded {
  ServantLibrarySubmitting.from(super.loaded) : super.from();
}

final class ServantLibraryBookAdded extends ServantLibraryLoaded {
  final LibraryBook book;

  @override
  List<Object?> get props => [...super.props, book];

  ServantLibraryBookAdded.from(super.loaded, this.book) : super.from();
}

final class ServantLibraryBookDeleted extends ServantLibraryLoaded {
  final LibraryBook book;

  @override
  List<Object?> get props => [...super.props, book];

  ServantLibraryBookDeleted.from(super.loaded, this.book) : super.from();
}

final class ServantLibraryActionFailed extends ServantLibraryLoaded {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  ServantLibraryActionFailed.from(super.loaded, this.error) : super.from();
}
