import 'package:church_admin/church_admin.dart';

class CoreSupervisionApi {
  final CoreHttpClient _http;

  /// The book list, read once a session: it is the same for everyone and
  /// changes only with a Core release.
  List<BibleBook>? _bibleBooks;

  CoreSupervisionApi({required this._http});

  Future<List<CoreCohort>> getCohorts() async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      CoreHttpClient.pathOf(const ['cohorts']),
    );

    return response.data.itemsOf(CoreCohort.fromJson);
  }

  Future<CohortSummary> getCohortSummary(String cohortId) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      CoreHttpClient.pathOf(['cohorts', cohortId, 'summary']),
    );

    return CohortSummary.fromJson(response.data ?? const {});
  }

  Future<PersonSummary> getPersonSummary(String personRef) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      CoreHttpClient.pathOf(['people', personRef, 'summary']),
    );

    return PersonSummary.fromJson(response.data ?? const {});
  }

  Future<List<DayRangeItem>> getPersonDayRange(
    String personRef, {
    required String from,
    required String to,
  }) => _http.getDayRangeOf(
    ['people', personRef],
    from: from,
    to: to,
  );

  Future<DayView> getPersonDay(String personRef, String day) =>
      _http.getDayOf(['people', personRef], day);

  Future<MedalCollection> getPersonMedals(String personRef) =>
      _http.getMedalsOf(['people', personRef]);

  Future<RuleView> getPersonRule(String personRef) =>
      _http.getRuleOf(['people', personRef]);

  Future<RuleView> setPersonRule({
    required String personRef,
    required String opId,
    required String effectiveDate,
    required List<RuleWeekday> weekdays,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'PUT',
      CoreHttpClient.pathOf(['people', personRef, 'rule']),
      data: {
        'op_id': opId,
        'effective_date': effectiveDate,
        'weekdays': [for (final day in weekdays) day.toWriteJson()],
      },
    );

    return RuleView.fromJson(response.data ?? const {});
  }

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

    return CohortRules.fromJson(response.data);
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

  /// A new version of the same rule from [effectiveDate]; [endsOn] keeps,
  /// clears or moves its last day, and [mode], when given, changes its kind
  /// (none keeps it).
  Future<GroupRule> editCohortRule({
    required String cohortId,
    required String ruleId,
    required String opId,
    required String effectiveDate,
    required List<RuleWeekday> weekdays,
    EndsOnChange endsOn = const KeepEndsOn(),
    GroupRuleMode? mode,
  }) => _writeCohortRule(
    'PUT',
    ['cohorts', cohortId, 'rules', ruleId],
    {
      'op_id': opId,
      'effective_date': effectiveDate,
      ...endsOn.toWriteJson(),
      'mode': ?mode?.wireName,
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

  Future<LevelUpdateResult> setPersonLevel({
    required String personRef,
    required String opId,
    required int level,
    required int part,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'PUT',
      CoreHttpClient.pathOf(['people', personRef, 'level']),
      data: {
        'op_id': opId,
        'level': level,
        'part': part,
      },
    );

    return LevelUpdateResult.fromJson(response.data ?? const {});
  }

  Future<EncouragementResult> encourage({
    required String cohortId,
    required String opId,
    bool allNeeding = false,
    List<String>? personRefs,
    String? text,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'POST',
      CoreHttpClient.pathOf(['cohorts', cohortId, 'encourage']),
      data: {
        'op_id': opId,
        if (allNeeding) 'all_needing': true,
        if (!allNeeding && personRefs != null) 'person_refs': personRefs,
        if (text != null && text.trim().isNotEmpty) 'text': text.trim(),
      },
    );

    return EncouragementResult.fromJson(response.data ?? const {});
  }

  Future<List<LinkRequest>> getLinkRequests(String cohortId) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      CoreHttpClient.pathOf(['cohorts', cohortId, 'link-requests']),
    );

    return response.data.itemsOf(LinkRequest.fromJson);
  }

  Future<LinkRequest> approveLinkRequest({
    required String requestId,
    required String opId,
    String? personRef,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'POST',
      CoreHttpClient.pathOf(['link-requests', requestId, 'approve']),
      data: {
        'op_id': opId,
        if (personRef != null) 'person_ref': personRef,
      },
    );

    return LinkRequest.fromJson(response.data ?? const {});
  }

  Future<LinkRequest> rejectLinkRequest({
    required String requestId,
    required String opId,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'POST',
      CoreHttpClient.pathOf(['link-requests', requestId, 'reject']),
      data: {'op_id': opId},
    );

    return LinkRequest.fromJson(response.data ?? const {});
  }

  Future<int> approveAllLinkRequests({
    required String cohortId,
    required String opId,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'POST',
      CoreHttpClient.pathOf([
        'cohorts',
        cohortId,
        'link-requests',
        'approve-all',
      ]),
      data: {'op_id': opId},
    );

    return ApprovedLinkRequests.fromJson(response.data ?? const {}).count;
  }

  Future<CohortInvite> createCohortInvite({
    required String cohortId,
    required String opId,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'POST',
      CoreHttpClient.pathOf(['cohorts', cohortId, 'invite']),
      data: {'op_id': opId},
    );

    return CohortInvite.fromJson(response.data ?? const {});
  }

  Future<List<EditRequest>> getEditRequests(String cohortId) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      CoreHttpClient.pathOf(['cohorts', cohortId, 'edit-requests']),
    );

    return response.data.itemsOf(EditRequest.fromJson);
  }

  Future<EditRequest> approveEditRequest({
    required String requestId,
    required String opId,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'POST',
      CoreHttpClient.pathOf(['edit-requests', requestId, 'approve']),
      data: {'op_id': opId},
    );

    return EditRequest.fromJson(response.data ?? const {});
  }

  Future<EditRequest> rejectEditRequest({
    required String requestId,
    required String opId,
    String? reason,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'POST',
      CoreHttpClient.pathOf(['edit-requests', requestId, 'reject']),
      data: {
        'op_id': opId,
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      },
    );

    return EditRequest.fromJson(response.data ?? const {});
  }

  Future<List<LibraryBook>> getLibraryBooks() async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      CoreHttpClient.pathOf(const ['library', 'books']),
    );

    return response.data.itemsOf(LibraryBook.fromJson);
  }

  Future<LibraryBook> addLibraryBook({
    required String opId,
    required String title,
    required String driveUrl,
    List<String> stages = const [],
    bool notify = false,
    String? author,
    String? category,
    int? pages,
    String? note,
    String? notifyText,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'POST',
      CoreHttpClient.pathOf(const ['library', 'books']),
      data: {
        'op_id': opId,
        'title': title,
        'drive_url': driveUrl,
        'stages': stages,
        'notify': notify,
        if (author != null && author.trim().isNotEmpty) 'author': author.trim(),
        if (category != null && category.trim().isNotEmpty)
          'category': category.trim(),
        if (pages != null) 'pages': pages,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
        if (notifyText != null && notifyText.trim().isNotEmpty)
          'notify_text': notifyText.trim(),
      },
    );

    return LibraryBook.fromJson(response.data ?? const {});
  }

  Future<void> deleteLibraryBook(String bookId) async {
    await _http.request<void>(
      'DELETE',
      CoreHttpClient.pathOf(['library', 'books', bookId]),
    );
  }

  Future<LeaderboardData> getLeaderboard({
    LeaderboardPeriod period = LeaderboardPeriod.year,
    int? studyYear,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      CoreHttpClient.pathOf(const ['leaderboard']),
      queryParameters: {
        'period': period.wireName,
        if (studyYear != null) 'study_year': studyYear,
      },
    );

    return LeaderboardData.fromJson(response.data ?? const {});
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
