import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

class ServantLibraryState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final bool featureDisabled;
  final bool canManageBooks;
  final List<LibraryBook> books;
  final String? errorMessage;

  int get totalOpened => books.map((b) => b.openedCount).sum;

  int get totalFinished => books.map((b) => b.finishedCount).sum;

  @override
  List<Object?> get props => [
    isLoading,
    isSubmitting,
    featureDisabled,
    canManageBooks,
    books,
    errorMessage,
  ];

  const ServantLibraryState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.featureDisabled = false,
    this.canManageBooks = true,
    this.books = const [],
    this.errorMessage,
  });

  ServantLibraryState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    bool? featureDisabled,
    bool? canManageBooks,
    List<LibraryBook>? books,
    String? Function()? errorMessage,
  }) => ServantLibraryState(
    isLoading: isLoading ?? this.isLoading,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    featureDisabled: featureDisabled ?? this.featureDisabled,
    canManageBooks: canManageBooks ?? this.canManageBooks,
    books: books ?? this.books,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );
}
