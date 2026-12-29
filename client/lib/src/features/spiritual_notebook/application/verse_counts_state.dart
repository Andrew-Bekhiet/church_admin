import 'package:church_admin/src/features/spiritual_notebook/domain/models/book_verse_counts.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:equatable/equatable.dart';

sealed class VerseCountsState extends Equatable {
  @override
  List<Object?> get props => const [];

  const VerseCountsState();
}

final class VerseCountsNotAsked extends VerseCountsState {
  const VerseCountsNotAsked();
}

final class VerseCountsLoading extends VerseCountsState {
  const VerseCountsLoading();
}

final class VerseCountsLoaded extends VerseCountsState {
  final List<BookVerseCounts> counts;

  @override
  List<Object?> get props => [counts];

  const VerseCountsLoaded(this.counts);
}

final class VerseCountsFailed extends VerseCountsState {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const VerseCountsFailed(this.error);
}
