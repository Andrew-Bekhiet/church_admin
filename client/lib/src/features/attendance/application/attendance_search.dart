import 'package:rxdart/rxdart.dart';

/// The search text of a roster, once the user has stopped typing for a while.
class AttendanceSearch {
  final Duration _debounce;
  final BehaviorSubject<String?> _typed = BehaviorSubject.seeded(null);

  String _settledQuery = '';

  String get settledQuery => _settledQuery;

  Stream<String> get settledQueries => _typed
      .debounceTime(_debounce)
      .map((query) => query?.trim().toLowerCase() ?? '')
      .distinct()
      .doOnData((query) => _settledQuery = query);

  AttendanceSearch({required this._debounce});

  void type(String? query) => _typed.add(query);

  Future<void> close() => _typed.close();
}
