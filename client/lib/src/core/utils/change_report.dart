import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';

/// What an error report may say about a record. The values are people's
/// details, which must not reach the services that collect the reports.
extension ChangeReport<T extends ViewableWithID> on T {
  Json identifyForReport() => {'objectType': '$T', 'objectId': id};

  Json describeChangeForReport({required T? from}) => {
    ...identifyForReport(),
    'changedFields': _namesOfFieldsChangedSince(from),
  };

  List<String> _namesOfFieldsChangedSince(T? before) {
    const equality = DeepCollectionEquality();
    final fieldsBefore = _fieldsOf(before);

    return [
      for (final MapEntry(key: name, :value) in _fieldsOf(this).entries)
        if (!equality.equals(value, fieldsBefore[name])) name,
    ];
  }

  Json _fieldsOf(T? object) => switch (object) {
    final ToJson serializable => serializable.toJson(),
    _ => const {},
  };
}
