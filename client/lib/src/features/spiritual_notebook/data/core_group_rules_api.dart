import 'package:church_admin/src/features/spiritual_notebook/data/core_http_client.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/book_verse_counts.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_rules.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/ends_on_change.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verse_split.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_answer_items.dart';
import 'package:collection/collection.dart';

/// A class's or service's rules («قانون <الفصل>») and the books a reading
/// takes.
class CoreGroupRulesApi {
  final CoreHttpClient _http;

  // The book list, read once a session: it is the same for everyone and
  // changes only with a Core release.
  List<BibleBook>? _bibleBooks;

  // Read once a session, as the books are.
  List<BookVerseCounts>? _verseCounts;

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

  Future<List<BookVerseCounts>> getVerseCounts() async {
    if (_verseCounts case final counts?) return counts;
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      CoreHttpClient.pathOf(const ['bible', 'verse-counts']),
    );
    final counts = response.data.itemsOf(BookVerseCounts.fromJson);
    if (counts.isNotEmpty) _verseCounts = counts;

    return counts;
  }

  /// What a split would give each day of [weekdays] (0 for Sunday) from
  /// [startDate].
  Future<VerseSplit> getVerseSplit({
    required String book,
    required int chapter,
    required int perDay,
    required String startDate,
    required Set<CoreWeekday> weekdays,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      CoreHttpClient.pathOf(const ['bible', 'split']),
      queryParameters: {
        'book': book,
        'chapter': chapter,
        'per_day': perDay,
        'start_date': startDate,
        'weekdays': weekdays
            .map((weekday) => weekday.number)
            .sorted((a, b) => a.compareTo(b))
            .join(','),
      },
    );

    return VerseSplit.fromJson(response.data ?? const {});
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
