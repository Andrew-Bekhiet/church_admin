import 'package:church_admin/church_admin.dart';

class CoreQuestionsApi {
  static const int _maxPage = 50;

  final CoreHttpClient _http;

  /// Read once a session: the same for everyone, and changed only by a Core
  /// release.
  RuleQuestionsCatalog? _catalog;

  CoreQuestionsApi({required this._http});

  Future<RuleQuestionsCatalog> getRuleQuestions() async {
    if (_catalog case final catalog?) return catalog;
    final catalog = RuleQuestionsCatalog.fromJson(
      await _request('GET', const ['rule-questions']),
    );
    if (catalog.standing.isNotEmpty) _catalog = catalog;

    return catalog;
  }

  /// An [opId] belongs to one [draft]: the Core answers a used one with what
  /// it first took.
  Future<DayView> writeAnswer({
    required String profileId,
    required String day,
    required String itemKey,
    required String opId,
    required AnswerDraft draft,
    required SeenQuestion seen,
  }) async => DayView.fromJson(
    await _request(
      'PUT',
      ['profiles', profileId, 'days', day, 'answers', itemKey],
      body: {
        'op_id': opId,
        'text': draft.keptText,
        'verse': ?draft.verse?.toWriteJson(),
        'seen_visibility': seen.visibility.wireName,
        'seen_question': seen.text,
      },
    ),
  );

  Future<OwnAnswersPage> getOwnAnswers(
    String profileId, {
    String? cursor,
  }) async => OwnAnswersPage.fromJson(
    await _request(
      'GET',
      ['profiles', profileId, 'answers'],
      query: {'limit': _maxPage, 'cursor': ?cursor},
    ),
  );

  Future<PersonAnswersPage> getPersonAnswers(
    String personRef, {
    String? cursor,
  }) async => PersonAnswersPage.fromJson(
    await _request(
      'GET',
      ['people', personRef, 'answers'],
      query: {'limit': _maxPage, 'cursor': ?cursor},
    ),
  );

  Future<List<CohortQuestion>> getCohortQuestions(String cohortId) async =>
      (await _request('GET', [
        'cohorts',
        cohortId,
        'questions',
      ])).itemsOf(CohortQuestion.fromJson);

  Future<CohortAnswers> getCohortAnswers(
    String cohortId, {
    required String itemKey,
    required String day,
  }) async => CohortAnswers.fromJson(
    await _request(
      'GET',
      ['cohorts', cohortId, 'answers'],
      query: {'item_key': itemKey, 'day': day},
    ),
  );

  Future<Json> _request(
    String method,
    List<String> path, {
    Map<String, dynamic>? query,
    Json? body,
  }) async {
    final response = await _http.request<Json>(
      method,
      CoreHttpClient.pathOf(path),
      queryParameters: query,
      data: body,
    );

    return response.data ?? const {};
  }
}
