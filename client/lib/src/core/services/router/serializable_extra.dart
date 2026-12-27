import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/data_entry/domain/models/to_json.dart';
import 'package:meta/meta.dart';

@immutable
abstract class SerializableExtra implements ToJson {
  String get typeName;
  const SerializableExtra();

  @override
  Json toJson();
}
