import 'package:church_admin/church_admin.dart';

class CoreSupervisionApi {
  final CoreHttpClient _http;

  const CoreSupervisionApi({required this._http});

  Future<List<CoreCohort>> getCohorts() async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      CoreHttpClient.pathOf(const ['cohorts']),
    );

    return response.data.itemsOf(CoreCohort.fromJson);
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
}
