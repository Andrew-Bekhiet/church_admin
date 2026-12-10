import 'package:church_admin/church_admin.dart';

class CoreNotebookApi {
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
    if (cached != null && response.statusCode == CoreHttpClient.notModified) {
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
}
