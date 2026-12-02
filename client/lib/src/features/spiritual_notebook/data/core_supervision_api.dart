import 'package:church_admin/church_admin.dart';

class CoreSupervisionApi {
  final CoreHttpClient _http;

  const CoreSupervisionApi({required this._http});

  Future<List<CoreCohort>> getCohorts() async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      '/v1/cohorts',
    );
    final rawItems = response.data?['items'];
    if (rawItems is! List) return const [];

    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(CoreCohort.fromJson)
        .toList();
  }

  Future<CohortSummary> getCohortSummary(String cohortId) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      '/v1/cohorts/$cohortId/summary',
    );

    return CohortSummary.fromJson(response.data ?? const {});
  }

  Future<PersonSummary> getPersonSummary(String personRef) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      '/v1/people/$personRef/summary',
    );

    return PersonSummary.fromJson(response.data ?? const {});
  }

  Future<List<DayRangeItem>> getPersonDayRange(
    String personRef, {
    required String from,
    required String to,
  }) => _http.getDayRangeAt('/v1/people/$personRef', from: from, to: to);

  Future<DayView> getPersonDay(String personRef, String day) =>
      _http.getDayAt('/v1/people/$personRef', day);

  Future<MedalCollection> getPersonMedals(String personRef) =>
      _http.getMedalsAt('/v1/people/$personRef');

  Future<RuleView> getPersonRule(String personRef) =>
      _http.getRuleAt('/v1/people/$personRef');

  Future<RuleView> setPersonRule({
    required String personRef,
    required String opId,
    required String effectiveDate,
    required List<RuleWeekday> weekdays,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'PUT',
      '/v1/people/$personRef/rule',
      data: {
        'op_id': opId,
        'effective_date': effectiveDate,
        'weekdays': [for (final day in weekdays) day.toWriteJson()],
      },
    );

    return RuleView.fromJson(response.data ?? const {});
  }

  Future<LevelUpdateResult> setPersonLevel({
    required String personRef,
    required String opId,
    required int level,
    required int part,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'PUT',
      '/v1/people/$personRef/level',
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
      '/v1/cohorts/$cohortId/encourage',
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
      '/v1/cohorts/$cohortId/link-requests',
    );
    final rawItems = response.data?['items'];
    if (rawItems is! List) return const [];

    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(LinkRequest.fromJson)
        .toList();
  }

  Future<LinkRequest> approveLinkRequest({
    required String requestId,
    required String opId,
    String? personRef,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'POST',
      '/v1/link-requests/$requestId/approve',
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
      '/v1/link-requests/$requestId/reject',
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
      '/v1/cohorts/$cohortId/link-requests/approve-all',
      data: {'op_id': opId},
    );

    return (response.data?['approved'] as num?)?.toInt() ?? 0;
  }

  Future<CohortInvite> createCohortInvite({
    required String cohortId,
    required String opId,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'POST',
      '/v1/cohorts/$cohortId/invite',
      data: {'op_id': opId},
    );

    return CohortInvite.fromJson(response.data ?? const {});
  }

  Future<List<EditRequest>> getEditRequests(String cohortId) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      '/v1/cohorts/$cohortId/edit-requests',
    );
    final rawItems = response.data?['items'];
    if (rawItems is! List) return const [];

    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(EditRequest.fromJson)
        .toList();
  }

  Future<EditRequest> approveEditRequest({
    required String requestId,
    required String opId,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'POST',
      '/v1/edit-requests/$requestId/approve',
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
      '/v1/edit-requests/$requestId/reject',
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
      '/v1/library/books',
    );
    final rawItems = response.data?['items'];
    if (rawItems is! List) return const [];

    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(LibraryBook.fromJson)
        .toList();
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
      '/v1/library/books',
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
    await _http.request<void>('DELETE', '/v1/library/books/$bookId');
  }

  Future<LeaderboardData> getLeaderboard({
    String period = 'year',
    int? studyYear,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      '/v1/leaderboard',
      queryParameters: {
        'period': period,
        if (studyYear != null) 'study_year': studyYear,
      },
    );

    return LeaderboardData.fromJson(response.data ?? const {});
  }

  Future<AdminFeatureTable> getAdminFeatures() async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      '/v1/admin/features',
    );

    return AdminFeatureTable.fromJson(response.data ?? const {});
  }

  Future<void> setAdminFeature({
    required String scope,
    required String ref,
    required String key,
    required String opId,
    required bool enabled,
  }) async {
    final path = switch (scope) {
      'church' => '/v1/admin/church/features/$key',
      'stage' => '/v1/admin/stages/$ref/features/$key',
      _ => '/v1/admin/cohorts/$ref/features/$key',
    };
    await _http.request<void>(
      'PUT',
      path,
      data: {'op_id': opId, 'enabled': enabled},
    );
  }

  Future<AdminSetting> getAdminSetting(String key) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      '/v1/admin/settings/$key',
    );

    return AdminSetting.fromJson(response.data ?? const {});
  }

  Future<AdminSetting> setAdminSetting({
    required String key,
    required String opId,
    required Object value,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'PUT',
      '/v1/admin/settings/$key',
      data: {'op_id': opId, 'value': value},
    );

    return AdminSetting.fromJson(response.data ?? const {});
  }
}
