import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Every read is logged as the reader's, so what was read is kept and one
/// read at a time is on its way.
class PersonAnswersCubit extends Cubit<PersonAnswersState> {
  static bool _always() => true;

  final String _personRef;
  final CoreQuestionsApi? _givenQuestionsApi;
  late final CoreQuestionsApi _questionsApi =
      _givenQuestionsApi ??
      globalProviderContainer.read(coreQuestionsApiProvider);

  /// Asked at each request: what turns them off may do so under an open page.
  final bool Function() _areAnswersAsked;
  Future<void>? _reading;

  PersonAnswersCubit({
    required this._personRef,
    this._areAnswersAsked = _always,
    CoreQuestionsApi? questionsApi,
  }) : _givenQuestionsApi = questionsApi,
       super(
         _areAnswersAsked()
             ? const PersonAnswersLoading()
             : const PersonAnswersHidden(),
       );

  /// Reads the first page unless it was read already.
  Future<void> load() => switch (state) {
    PersonAnswersLoaded() || PersonAnswersHidden() => Future.value(),
    _ => _oneAtATime(_readFirstPage),
  };

  Future<void> reload() async {
    await _reading;
    if (isClosed) return;

    return _oneAtATime(
      () => switch (state) {
        final PersonAnswersLoaded shown => _readFirstPageOver(shown),
        PersonAnswersHidden() => _readWhileHidden(),
        _ => _readFirstPage(),
      },
    );
  }

  Future<void> loadMore() =>
      _reading ??
      switch (state) {
        final PersonAnswersLoaded shown when shown.nextCursor != null =>
          _oneAtATime(() => _readNextPage(shown)),
        _ => Future.value(),
      };

  /// A screen may outlive the page that owns this cubit, and ask after it
  /// is closed.
  Future<void> _oneAtATime(Future<void> Function() read) => isClosed
      ? Future.value()
      : _reading ??= (_areAnswersAsked() ? read() : _hide()).whenComplete(() {
          _reading = null;
        });

  Future<void> _hide() async {
    if (state is! PersonAnswersHidden) emit(const PersonAnswersHidden());
  }

  Future<void> _readFirstPage() {
    emit(switch (state) {
      PersonAnswersLoadFailed(:final error) => PersonAnswersRetrying(error),
      _ => const PersonAnswersLoading(),
    });

    return _emitPage(onFailure: PersonAnswersLoadFailed.new);
  }

  Future<void> _readFirstPageOver(PersonAnswersLoaded shown) {
    emit(PersonAnswersReloading.from(shown));

    return _emitPage(
      onFailure: (error) => PersonAnswersReloadFailed.from(shown, error),
    );
  }

  Future<void> _readWhileHidden() =>
      _emitPage(onFailure: (_) => const PersonAnswersHidden());

  Future<void> _readNextPage(PersonAnswersLoaded shown) {
    emit(PersonAnswersLoadingMore.from(shown));

    return _emitPage(
      cursor: shown.nextCursor,
      kept: shown.answers,
      onFailure: (error) => PersonAnswersMoreFailed.from(shown, error),
    );
  }

  Future<void> _emitPage({
    required PersonAnswersState Function(CoreApiException error) onFailure,
    List<FollowedAnswer> kept = const [],
    String? cursor,
  }) async {
    PersonAnswersState next;
    try {
      final page = await _questionsApi.getPersonAnswers(
        _personRef,
        cursor: cursor,
      );
      next = PersonAnswersLoaded(
        answers: [...kept, ...page.items],
        nextCursor: page.nextCursor,
      );
    } on CoreFeatureDisabledException {
      next = const PersonAnswersHidden();
    } on CoreForbiddenException catch (error) {
      next = PersonAnswersLoadFailed(error);
    } on CoreApiException catch (error) {
      next = onFailure(error);
    }
    if (!isClosed) emit(next);
  }
}
