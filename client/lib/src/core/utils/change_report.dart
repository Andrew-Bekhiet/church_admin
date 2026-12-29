import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/to_json.dart';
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
    final fieldsBefore = _serializedFieldsOrEmpty(before);

    return [
      for (final MapEntry(key: name, :value) in _serializedFieldsOrEmpty(
        this,
      ).entries)
        if (!equality.equals(value, fieldsBefore[name])) name,
    ];
  }

  Json _serializedFieldsOrEmpty(T? object) => switch (object) {
    final ToJson serializable => serializable.toJson(),
    _ => const {},
  };
}
