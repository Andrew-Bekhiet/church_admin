import 'package:church_admin/church_admin.dart';

class CoreNotebookApi {
  final CoreHttpClient _http;
  final Map<String, String> _programEtags = {};
  final Map<String, ProgramCatalog> _cachedPrograms = {};

  CoreNotebookApi({required CoreHttpClient http}) : _http = http;

  Future<List<CoreProfile>> getProfiles() async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      '/v1/profiles',
    );
    final rawItems = response.data?['items'];
    if (rawItems is! List) return const [];

    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(CoreProfile.fromJson)
        .toList();
  }

  Future<ProgramCatalog> getProgram(String programId) async {
    final etag = _programEtags[programId];
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      '/v1/programs/$programId',
      extraHeaders: etag != null ? {'If-None-Match': etag} : null,
      allowNotModified: etag != null,
    );

    if (response.statusCode == 304) {
      final cached = _cachedPrograms[programId];
      if (cached != null) return cached;
    }

    final catalog = ProgramCatalog.fromJson(response.data ?? const {});
    final responseEtag = response.headers.value('etag');
    if (responseEtag != null && responseEtag.isNotEmpty) {
      _programEtags[programId] = responseEtag;
    }
    _cachedPrograms[programId] = catalog;

    return catalog;
  }

  Future<DayView> getDay(String profileId, String day) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      '/v1/profiles/$profileId/days/$day',
    );

    return DayView.fromJson(response.data ?? const {});
  }

  Future<List<DayRangeItem>> getDayRange(
    String profileId, {
    required String from,
    required String to,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      '/v1/profiles/$profileId/days',
      queryParameters: {'from': from, 'to': to},
    );
    final rawItems = response.data?['items'];
    if (rawItems is! List) return const [];

    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(DayRangeItem.fromJson)
        .toList();
  }

  Future<DayView> markItem({
    required String profileId,
    required String day,
    required String opId,
    required String item,
    required int value,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'POST',
      '/v1/profiles/$profileId/days/$day/marks',
      data: {
        'op_id': opId,
        'item': item,
        'value': value,
      },
    );

    return DayView.fromJson(response.data ?? const {});
  }

  Future<ProgressSnapshot> getProgress(String profileId) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      '/v1/profiles/$profileId/progress',
    );

    return ProgressSnapshot.fromJson(response.data ?? const {});
  }

  Future<MedalCollection> getMedals(String profileId) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      '/v1/profiles/$profileId/medals',
    );

    return MedalCollection.fromJson(response.data ?? const {});
  }

  Future<RuleView> getRule(String profileId) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      '/v1/profiles/$profileId/rule',
    );

    return RuleView.fromJson(response.data ?? const {});
  }

  Future<SacramentResult> recordSacrament({
    required String profileId,
    required String opId,
    required String kind,
    required String date,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'POST',
      '/v1/profiles/$profileId/sacraments',
      data: {
        'op_id': opId,
        'kind': kind,
        'date': date,
      },
    );

    return SacramentResult.fromJson(response.data ?? const {});
  }

  Future<InboxPage> getInbox(
    String profileId, {
    int limit = 50,
    String? cursor,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      '/v1/profiles/$profileId/inbox',
      queryParameters: {
        'limit': limit,
        if (cursor != null) 'cursor': cursor,
      },
    );

    return InboxPage.fromJson(response.data ?? const {});
  }

  Future<InboxItem> markInboxItemRead({
    required String profileId,
    required String itemId,
    required String opId,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'POST',
      '/v1/profiles/$profileId/inbox/$itemId/read',
      data: {'op_id': opId},
    );

    return InboxItem.fromJson(response.data ?? const {});
  }

  Future<List<NotificationPref>> getNotificationPrefs(String profileId) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      '/v1/profiles/$profileId/notification-prefs',
    );
    final rawItems = response.data?['items'];
    if (rawItems is! List) return const [];

    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(NotificationPref.fromJson)
        .toList();
  }

  Future<List<NotificationPref>> updateNotificationPrefs({
    required String profileId,
    required String opId,
    required List<NotificationPref> items,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'PUT',
      '/v1/profiles/$profileId/notification-prefs',
      data: {
        'op_id': opId,
        'items': [for (final item in items) item.toWriteJson()],
      },
    );
    final rawItems = response.data?['items'];
    if (rawItems is! List) return const [];

    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(NotificationPref.fromJson)
        .toList();
  }

  Future<List<ItemReminder>> getItemReminders(String profileId) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      '/v1/profiles/$profileId/item-reminders',
    );
    final rawItems = response.data?['items'];
    if (rawItems is! List) return const [];

    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(ItemReminder.fromJson)
        .toList();
  }

  Future<List<ItemReminder>> updateItemReminders({
    required String profileId,
    required String opId,
    required List<ItemReminder> items,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'PUT',
      '/v1/profiles/$profileId/item-reminders',
      data: {
        'op_id': opId,
        'items': [for (final item in items) item.toWriteJson()],
      },
    );
    final rawItems = response.data?['items'];
    if (rawItems is! List) return const [];

    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(ItemReminder.fromJson)
        .toList();
  }

  Future<List<FollowerView>> getFollowers(String profileId) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      '/v1/profiles/$profileId/followers',
    );
    final rawItems = response.data?['items'];
    if (rawItems is! List) return const [];

    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(FollowerView.fromJson)
        .toList();
  }

  Future<ClaimCodeResult> createClaimCode({
    required String profileId,
    required String opId,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'POST',
      '/v1/profiles/$profileId/claim-code',
      data: {'op_id': opId},
    );

    return ClaimCodeResult.fromJson(response.data ?? const {});
  }
}
