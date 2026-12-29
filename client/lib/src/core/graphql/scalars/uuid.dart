import 'package:uuid/uuid.dart';

export 'package:uuid/uuid.dart' show UuidValue;

String uuidToString(UuidValue data) => data.toString();
UuidValue stringToUuid(dynamic data) =>
    UuidValue.withValidation(data as String, ValidationMode.nonStrict);
