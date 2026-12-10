import 'package:uuid/uuid.dart';

extension UuidRuleItemKey on Uuid {
  static const int _keyHexLength = 8;

  /// What follows a new free item's or reading's key prefix: 8 lowercase
  /// hex.
  String ruleItemKeyHex() =>
      v4().replaceAll('-', '').substring(0, _keyHexLength);
}
