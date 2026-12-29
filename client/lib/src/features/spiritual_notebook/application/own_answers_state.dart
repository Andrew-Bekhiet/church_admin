import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answers_empty_reason.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answers_filter.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/arabic_search_text.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

sealed class OwnAnswersState extends Equatable {
  @override
  List<Object?> get props => const [];

  @override
  bool get stringify => false;

  const OwnAnswersState();
}

final class OwnAnswersLoading extends OwnAnswersState {
  const OwnAnswersLoading();
}

final class OwnAnswersLoadFailed extends OwnAnswersState {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const OwnAnswersLoadFailed(this.error);
}

final class OwnAnswersLoaded extends OwnAnswersState {
  final List<OwnAnswer> answers;

  final String? nextCursor;

  final OwnAnswersReadStatus readStatus;
  final OwnAnswersFilter filter;
  final String query;

  bool get isAllRead => nextCursor == null;

  int get versesCount => answers.where(OwnAnswersFilter.verses.includes).length;

  bool get isNothingWritten => answers.isEmpty && isAllRead;

  /// Keyed by the first day of the month; null for days that cannot be read.
  Map<CairoDay?, List<OwnAnswer>> get shownByMonth {
    final searched = query.normalizedForSearch;

    return answers
        .where(
          (answer) =>
              filter.includes(answer) &&
              [
                answer.text,
                answer.questionText,
                ?answer.verse?.inWords,
              ].any((text) => text.normalizedForSearch.contains(searched)),
        )
        .groupListsBy(
          (answer) => switch (CairoDay.tryParseWire(answer.day)) {
            CairoDay(:final year, :final month) => CairoDay(
              year: year,
              month: month,
              day: 1,
            ),
            null => null,
          },
        );
  }

  @override
  List<Object?> get props => [answers, nextCursor, readStatus, filter, query];

  const OwnAnswersLoaded({
    required this.answers,
    this.readStatus = const OwnAnswersReadIdle(),
    this.filter = OwnAnswersFilter.all,
    this.query = '',
    this.nextCursor,
  });

  /// Null while [shown] has answers.
  OwnAnswersEmptyReason? emptyReasonFor(
    Map<CairoDay?, List<OwnAnswer>> shown,
  ) {
    if (isNothingWritten) return OwnAnswersEmptyReason.nothingWritten;
    if (shown.isNotEmpty) return null;

    return query.trim().isEmpty
        ? OwnAnswersEmptyReason.nothingUnderChip
        : OwnAnswersEmptyReason.nothingFound;
  }

  OwnAnswersLoaded copyWith({
    OwnAnswersReadStatus? readStatus,
    OwnAnswersFilter? filter,
    String? query,
  }) => OwnAnswersLoaded(
    answers: answers,
    nextCursor: nextCursor,
    readStatus: readStatus ?? this.readStatus,
    filter: filter ?? this.filter,
    query: query ?? this.query,
  );
}

sealed class OwnAnswersReadStatus extends Equatable {
  @override
  List<Object?> get props => const [];

  const OwnAnswersReadStatus();
}

final class OwnAnswersReadIdle extends OwnAnswersReadStatus {
  const OwnAnswersReadIdle();
}

final class OwnAnswersReadRunning extends OwnAnswersReadStatus {
  const OwnAnswersReadRunning();
}

final class OwnAnswersReadFailed extends OwnAnswersReadStatus {
  final CoreApiException error;

  /// The list shown is from an earlier read, so the next one starts over.
  final bool isOfTheWholeList;

  @override
  List<Object?> get props => [error, isOfTheWholeList];

  const OwnAnswersReadFailed(this.error, {this.isOfTheWholeList = false});
}
