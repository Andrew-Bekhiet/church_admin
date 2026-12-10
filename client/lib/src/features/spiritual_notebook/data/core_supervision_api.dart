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
}
