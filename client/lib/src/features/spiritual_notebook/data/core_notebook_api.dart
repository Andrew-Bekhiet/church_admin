import 'package:church_admin/church_admin.dart';

class CoreNotebookApi {
  static const int _notModifiedStatus = 304;

  final CoreHttpClient _http;

  /// The last program answer per program id, with the `ETag` it came with.
  final Map<String, ({String etag, ProgramCatalog catalog})> _cachedPrograms =
      {};

  CoreNotebookApi({required this._http});

  Future<void> clearCache() async {
    _cachedPrograms.clear();
  }

  Future<List<CoreProfile>> getProfiles() async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      _path(const ['profiles']),
    );
    final rawItems = response.data?['items'];
    if (rawItems is! List) return const [];

    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(CoreProfile.fromJson)
        .toList();
  }

  /// The program, asked with `If-None-Match` once it is cached: a 304 then
  /// answers the cached catalog.
  Future<ProgramCatalog> getProgram(String programId) async {
    final cached = _cachedPrograms[programId];
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      _path(['programs', programId]),
      extraHeaders: cached != null ? {'If-None-Match': cached.etag} : null,
      allowNotModified: cached != null,
    );
    if (cached != null && response.statusCode == _notModifiedStatus) {
      return cached.catalog;
    }

    final catalog = ProgramCatalog.fromJson(response.data ?? const {});
    final etag = response.headers.value('etag');
    if (etag != null && etag.isNotEmpty) {
      _cachedPrograms[programId] = (etag: etag, catalog: catalog);
    } else {
      _cachedPrograms.remove(programId);
    }

    return catalog;
  }

  Future<DayView> getDay(String profileId, String day) =>
      _http.getDayOf(['profiles', profileId], day);

  Future<List<DayRangeItem>> getDayRange(
    String profileId, {
    required String from,
    required String to,
  }) => _http.getDayRangeOf(
    ['profiles', profileId],
    from: from,
    to: to,
  );

  /// Sends a mark kept offline, with the `op_id` of the tap that made it.
  Future<DayView> sendQueuedMark(QueuedMark mark) => markItem(
    profileId: mark.profileId,
    day: mark.day,
    opId: mark.opId,
    item: mark.item,
    value: mark.value,
  );

  Future<DayView> markItem({
    required String profileId,
    required String day,
    required String opId,
    required String item,
    required int value,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'POST',
      _profilePath(profileId, ['days', day, 'marks']),
      data: {
        'op_id': opId,
        'item': item,
        'value': value,
      },
    );

    return DayView.fromJson(response.data ?? const {});
  }

  Future<MedalCollection> getMedals(String profileId) =>
      _http.getMedalsOf(['profiles', profileId]);

  Future<RuleView> getRule(String profileId) =>
      _http.getRuleOf(['profiles', profileId]);

  Future<SacramentResult> recordSacrament({
    required String profileId,
    required String opId,
    required String kind,
    required String date,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'POST',
      _profilePath(profileId, ['sacraments']),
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
      _profilePath(profileId, ['inbox']),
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
      _profilePath(profileId, ['inbox', itemId, 'read']),
      data: {'op_id': opId},
    );

    return InboxItem.fromJson(response.data ?? const {});
  }

  Future<List<NotificationPref>> getNotificationPrefs(String profileId) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      _profilePath(profileId, ['notification-prefs']),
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
      _profilePath(profileId, ['notification-prefs']),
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
      _profilePath(profileId, ['item-reminders']),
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
      _profilePath(profileId, ['item-reminders']),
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
      _profilePath(profileId, ['followers']),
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
      _profilePath(profileId, ['claim-code']),
      data: {'op_id': opId},
    );

    return ClaimCodeResult.fromJson(response.data ?? const {});
  }

  /// `/v1/profiles/{profileId}/…`, each segment percent-encoded.
  String _profilePath(String profileId, [List<String> rest = const []]) =>
      _path(['profiles', profileId, ...rest]);

  String _path(List<String> segments) =>
      Uri(pathSegments: ['', 'v1', ...segments]).path;
}
