import 'dart:io' show HttpStatus;

import 'package:church_admin/src/features/spiritual_notebook/data/core_http_client.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/claim_code_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/follower_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/inbox_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/inbox_page.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_reminder.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notification_pref.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_items.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/queued_mark.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/sacrament_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_answer_items.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_notebook_reads.dart';

class CoreNotebookApi {
  final CoreHttpClient _http;

  // The last program answer per program id, with the `ETag` it came with.
  final Map<String, ({String etag, ProgramCatalog catalog})> _cachedPrograms =
      {};

  CoreNotebookApi({required this._http});

  Future<void> clearCache() async {
    _cachedPrograms.clear();
  }

  Future<List<CoreProfile>> getProfiles() async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      CoreHttpClient.pathOf(const ['profiles']),
    );

    return response.data.itemsOf(CoreProfile.fromJson);
  }

  /// The program, asked with `If-None-Match` once it is cached: a 304 then
  /// answers the cached catalog.
  Future<ProgramCatalog> getProgram(String programId) async {
    final cached = _cachedPrograms[programId];
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      CoreHttpClient.pathOf(['programs', programId]),
      extraHeaders: cached != null ? {'If-None-Match': cached.etag} : null,
      allowNotModified: cached != null,
    );
    if (cached != null && response.statusCode == HttpStatus.notModified) {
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

  Future<OwnItems> getOwnItems(String profileId) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      _profilePath(profileId, ['own-rule']),
    );

    return OwnItems.fromJson(response.data ?? const {});
  }

  /// Replaces what he added, from [effectiveDate] (today or later) on. The
  /// Core takes all seven weekdays.
  Future<OwnItems> setOwnItems({
    required String profileId,
    required String opId,
    required String effectiveDate,
    required List<RuleWeekday> weekdays,
  }) async {
    final response = await _http.request<Map<String, dynamic>>(
      'PUT',
      _profilePath(profileId, ['own-rule']),
      data: {
        'op_id': opId,
        'effective_date': effectiveDate,
        'weekdays': [
          for (final day in RuleWeek.of(weekdays).weekdays) day.toWriteJson(),
        ],
      },
    );

    return OwnItems.fromJson(response.data ?? const {});
  }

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

    return response.data.itemsOf(NotificationPref.fromJson);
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

    return response.data.itemsOf(NotificationPref.fromJson);
  }

  Future<List<ItemReminder>> getItemReminders(String profileId) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      _profilePath(profileId, ['item-reminders']),
    );

    return response.data.itemsOf(ItemReminder.fromJson);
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

    return response.data.itemsOf(ItemReminder.fromJson);
  }

  Future<List<FollowerView>> getFollowers(String profileId) async {
    final response = await _http.request<Map<String, dynamic>>(
      'GET',
      _profilePath(profileId, ['followers']),
    );

    return response.data.itemsOf(FollowerView.fromJson);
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

  // `/v1/profiles/{profileId}/…`, each segment percent-encoded.
  String _profilePath(String profileId, [List<String> rest = const []]) =>
      CoreHttpClient.pathOf(['profiles', profileId, ...rest]);
}
