import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answers_filter.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

typedef _Pages = ({
  List<OwnAnswer> answers,
  String? nextCursor,
  bool hasReadAPage,
  CoreApiException? error,
});

class OwnAnswersCubit extends Cubit<OwnAnswersState> {
  final String _profileId;
  final CoreQuestionsApi _questionsApi;
  Future<void>? _running;

  OwnAnswersLoaded? get _shown => switch (state) {
    final OwnAnswersLoaded loaded => loaded,
    _ => null,
  };

  OwnAnswersCubit({required this._profileId, CoreQuestionsApi? questionsApi})
    : _questionsApi =
          questionsApi ??
          globalProviderContainer.read(coreQuestionsApiProvider),
      super(const OwnAnswersLoading());

  Future<void> load() => _running ??= _readAll().whenComplete(_forgetRunning);

  Future<void> retry() => switch (state) {
    OwnAnswersLoaded(
      readStatus: OwnAnswersReadFailed(isOfTheWholeList: true),
    ) =>
      load(),
    OwnAnswersLoaded(nextCursor: final cursor?) => _running ??= _readRest(
      cursor,
    ).whenComplete(_forgetRunning),
    _ => load(),
  };

  /// A read already on its way may have left before the latest change.
  Future<void> reload() async {
    await _running;
    if (!isClosed) await load();
  }

  void filterBy(OwnAnswersFilter filter) {
    if (state case final OwnAnswersLoaded loaded) {
      emit(loaded.copyWith(filter: filter));
    }
  }

  void search(String query) {
    if (state case final OwnAnswersLoaded loaded) {
      emit(loaded.copyWith(query: query));
    }
  }

  void _forgetRunning() => _running = null;

  Future<void> _readAll() async {
    if (state is OwnAnswersLoadFailed) emit(const OwnAnswersLoading());
    final isFirstRead = state is! OwnAnswersLoaded;
    _markReading();
    final pages = await _readFrom(
      null,
      onPage: isFirstRead ? _showSoFar : null,
    );
    if (isClosed) return;
    final shown = _shown;
    emit(switch (pages.error) {
      final error? when !isFirstRead && shown != null => shown.copyWith(
        readStatus: OwnAnswersReadFailed(error, isOfTheWholeList: true),
      ),
      final error? when !pages.hasReadAPage => OwnAnswersLoadFailed(error),
      _ => _loaded(pages.answers, pages.nextCursor, _statusAfter(pages), shown),
    });
  }

  Future<void> _readRest(String cursor) async {
    _markReading();
    final pages = await _readFrom(cursor);
    if (isClosed) return;
    if (state case final OwnAnswersLoaded shown) {
      emit(
        _loaded(
          [...shown.answers, ...pages.answers],
          pages.nextCursor,
          _statusAfter(pages),
          shown,
        ),
      );
    }
  }

  void _markReading() {
    if (state case final OwnAnswersLoaded loaded) {
      emit(loaded.copyWith(readStatus: const OwnAnswersReadRunning()));
    }
  }

  void _showSoFar(List<OwnAnswer> answers, String nextCursor) => emit(
    _loaded(answers, nextCursor, const OwnAnswersReadRunning(), _shown),
  );

  OwnAnswersReadStatus _statusAfter(_Pages pages) => switch (pages.error) {
    final error? => OwnAnswersReadFailed(error),
    null => const OwnAnswersReadIdle(),
  };

  OwnAnswersLoaded _loaded(
    List<OwnAnswer> answers,
    String? nextCursor,
    OwnAnswersReadStatus readStatus,
    OwnAnswersLoaded? shown,
  ) => OwnAnswersLoaded(
    answers: EqualitySet.from(
      EqualityBy<OwnAnswer, (String, String)>(
        (answer) => (answer.day, answer.itemKey),
      ),
      answers,
    ).toList(),
    nextCursor: nextCursor,
    readStatus: readStatus,
    filter: shown?.filter ?? OwnAnswersFilter.all,
    query: shown?.query ?? '',
  );

  // Stops at a cursor already asked for, which would read for ever.
  Future<_Pages> _readFrom(
    String? start, {
    void Function(List<OwnAnswer> answers, String nextCursor)? onPage,
  }) async {
    final answers = <OwnAnswer>[];
    final asked = <String?>{};
    String? cursor = start;
    CoreApiException? failure;
    try {
      bool hasNext;
      do {
        final page = await _questionsApi.getOwnAnswers(
          _profileId,
          cursor: cursor,
        );
        asked.add(cursor);
        answers.addAll(page.items);
        cursor = page.nextCursor;
        hasNext = !isClosed && cursor != null && !asked.contains(cursor);
        if (hasNext) onPage?.call(answers, cursor);
      } while (hasNext);
    } on CoreApiException catch (error) {
      failure = error;
    }

    return (
      answers: answers,
      nextCursor: cursor,
      hasReadAPage: asked.isNotEmpty,
      error: failure,
    );
  }
}
