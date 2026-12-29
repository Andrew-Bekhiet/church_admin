import 'package:church_admin/src/features/spiritual_notebook/data/core_http_client.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_answer_items.dart';

/// The reads a servant's own notebook and a followed person's notebook
/// share: the same paths under `/v1/profiles/{id}` and `/v1/people/{ref}`.
extension CoreNotebookReads on CoreHttpClient {
  Future<DayView> getDayOf(List<String> owner, String day) async {
    final response = await request<Map<String, dynamic>>(
      'GET',
      CoreHttpClient.pathOf([...owner, 'days', day]),
    );

    return DayView.fromJson(response.data ?? const {});
  }

  Future<List<DayRangeItem>> getDayRangeOf(
    List<String> owner, {
    required String from,
    required String to,
  }) async {
    final response = await request<Map<String, dynamic>>(
      'GET',
      CoreHttpClient.pathOf([...owner, 'days']),
      queryParameters: {'from': from, 'to': to},
    );

    return response.data.itemsOf(DayRangeItem.fromJson);
  }

  Future<MedalCollection> getMedalsOf(List<String> owner) async {
    final response = await request<Map<String, dynamic>>(
      'GET',
      CoreHttpClient.pathOf([...owner, 'medals']),
    );

    return MedalCollection.fromJson(response.data ?? const {});
  }

  Future<RuleView> getRuleOf(List<String> owner) async {
    final response = await request<Map<String, dynamic>>(
      'GET',
      CoreHttpClient.pathOf([...owner, 'rule']),
    );

    return RuleView.fromJson(response.data ?? const {});
  }
}
