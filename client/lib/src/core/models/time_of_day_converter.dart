import 'package:church_admin/src/core/graphql/scalars/time.dart';
import 'package:json_annotation/json_annotation.dart';

class TimeOfDayConverter implements JsonConverter<TimeOfDay, String> {
  const TimeOfDayConverter();

  @override
  TimeOfDay fromJson(String json) => timeFromString(json);

  @override
  String toJson(TimeOfDay object) => timeToString(object);
}
