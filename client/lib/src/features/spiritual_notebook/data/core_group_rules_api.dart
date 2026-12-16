import 'package:church_admin/church_admin.dart';

/// A class's or service's rules («قانون <الفصل>») and the books a reading
/// takes.
class CoreGroupRulesApi {
  final CoreHttpClient _http;

  /// The book list, read once a session: it is the same for everyone and
  /// changes only with a Core release.
  List<BibleBook>? _bibleBooks;

  CoreGroupRulesApi({required this._http});

  /// The rules of the cohort and of the service above it, the ended ones
  /// only when [includeEnded], with the program items a rule on it may hold.
  Future<CohortRules> getCohortRules(
    String cohortId, {
    bool includeEnded = false,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      CoreHttpClient.pathOf(['cohorts', cohortId, 'rules']),
      queryParameters: {'include_ended': includeEnded},
    );

    return CohortRules.fromJson(response.data ?? const {});
  }

  Future<GroupRule> createCohortRule({
    required String cohortId,
    required String opId,
    required List<GroupAudience> audiences,
    required GroupRuleMode mode,
    required String startsOn,
    required List<RuleWeekday> weekdays,
    String? endsOn,
  }) => _writeCohortRule(
    'POST',
    ['cohorts', cohortId, 'rules'],
    {
      'op_id': opId,
      'audiences': [for (final audience in audiences) audience.wireName],
      'mode': mode.wireName,
      'starts_on': startsOn,
      'ends_on': ?endsOn,
      'weekdays': [for (final day in weekdays) day.toWriteJson()],
    },
  );

  /// A new version of the same rule from [effectiveDate], of kind [mode];
  /// [endsOn] keeps, clears or moves its last day.
  Future<GroupRule> editCohortRule({
    required String cohortId,
    required String ruleId,
    required String opId,
    required String effectiveDate,
    required List<RuleWeekday> weekdays,
    required GroupRuleMode mode,
    EndsOnChange endsOn = const KeepEndsOn(),
  }) => _writeCohortRule(
    'PUT',
    ['cohorts', cohortId, 'rules', ruleId],
    {
      'op_id': opId,
      'effective_date': effectiveDate,
      ...endsOn.toWriteJson(),
      'mode': mode.wireName,
      'weekdays': [for (final day in weekdays) day.toWriteJson()],
    },
  );

  Future<GroupRule> endCohortRule({
    required String cohortId,
    required String ruleId,
    required String opId,
    required String endsOn,
  }) => _writeCohortRule(
    'POST',
    ['cohorts', cohortId, 'rules', ruleId, 'end'],
    {'op_id': opId, 'ends_on': endsOn},
  );

  /// The books a reading can take, asked of the Core once a session.
  Future<List<BibleBook>> getBibleBooks() async {
    if (_bibleBooks case final books?) return books;
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      CoreHttpClient.pathOf(const ['bible', 'books']),
    );
    final books = response.data.itemsOf(BibleBook.fromJson);
    if (books.isNotEmpty) _bibleBooks = books;

    return books;
  }

  Future<GroupRule> _writeCohortRule(
    String method,
    List<String> segments,
    Map<String, dynamic> body,
  ) async {
    final response = await _http.request<Map<String, dynamic>>(
      method,
      CoreHttpClient.pathOf(segments),
      data: body,
    );

    return GroupRule.fromJson(response.data ?? const {});
  }
}
