import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_http_client.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_answers.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answers_page.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_answers_page.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_questions_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/seen_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_answer_items.dart';

class CoreQuestionsApi {
  static const int _maxPage = 50;

  final CoreHttpClient _http;

  // Read once a session: the same for everyone, and changed only by a Core
  // release.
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
