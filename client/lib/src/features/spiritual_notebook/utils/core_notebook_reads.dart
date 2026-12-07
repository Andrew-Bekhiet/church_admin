import 'package:church_admin/church_admin.dart';

/// The reads a servant's own notebook and a followed person's notebook
/// share: the same paths under `/v1/profiles/{id}` and `/v1/people/{ref}`.
extension CoreNotebookReads on CoreHttpClient {
  Future<DayView> getDayOf(List<String> owner, String day) async {
    final response = await request<Map<String, dynamic>>(
      'GET',
      _pathOf(owner, ['days', day]),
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
      _pathOf(owner, const ['days']),
      queryParameters: {'from': from, 'to': to},
    );
    final rawItems = response.data?['items'];
    if (rawItems is! List) return const [];

    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(DayRangeItem.fromJson)
        .toList();
  }

  Future<MedalCollection> getMedalsOf(List<String> owner) async {
    final response = await request<Map<String, dynamic>>(
      'GET',
      _pathOf(owner, const ['medals']),
    );

    return MedalCollection.fromJson(response.data ?? const {});
  }

  Future<RuleView> getRuleOf(List<String> owner) async {
    final response = await request<Map<String, dynamic>>(
      'GET',
      _pathOf(owner, const ['rule']),
    );

    return RuleView.fromJson(response.data ?? const {});
  }

  String _pathOf(List<String> owner, List<String> rest) =>
      Uri(pathSegments: ['', 'v1', ...owner, ...rest]).path;
}
