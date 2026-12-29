import 'package:uuid/uuid.dart' show UuidValue;

extension StringToUuid on String {
  UuidValue toUuid() => UuidValue.fromString(this);
}
