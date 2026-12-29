import 'package:church_admin/src/features/spiritual_notebook/data/core_http_client.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_book_sheet_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/approved_link_requests.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_invite.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/encouragement_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_data.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_period.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/level_update_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/library_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_answer_items.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_notebook_reads.dart';

class CoreSupervisionApi {
  final CoreHttpClient _http;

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
    required AddBookSheetResult book,
  }) async {
    final author = book.author;
    final category = book.category;
    final pages = book.pages;
    final note = book.note;
    final notifyText = book.notifyText;
    final response = await _http.request<Map<String, dynamic>>(
      'POST',
      CoreHttpClient.pathOf(const ['library', 'books']),
      data: {
        'op_id': opId,
        'title': book.title,
        'drive_url': book.driveUrl,
        'stages': [for (final stage in book.stages) stage.wireName],
        'notify': book.notify,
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
}
