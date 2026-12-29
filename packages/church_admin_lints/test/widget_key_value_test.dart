// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/widget_key_value/widget_key_value_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(WidgetKeyValueTest);
  });
}

@reflectiveTest
class WidgetKeyValueTest extends HouseRuleTestBase {
  static const _header = '''
import 'package:flutter/foundation.dart';
abstract class WidgetKeys {}
''';

  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      WidgetKeyValueRule(optionsLoader: optionsLoader);

  Future<void> test_recordKeysPass() => assertNoDiagnostics('''
$_header
abstract final class TileKeys extends WidgetKeys {
  static const Key self = ValueKey((TileKeys, #self));
  static const String label = 'not a key';
  static Key rowFor(int id) => ValueKey((TileKeys, #rowFor, id));
}
''');

  Future<void> test_stringKeyInAKeysClass() => assertDiagnosticsInRanges(
    r"""
import 'package:flutter/foundation.dart';
abstract class WidgetKeys {}
abstract final class TileKeys extends WidgetKeys {
  static const Key title = /*[0*/ValueKey('Title Key')/*0]*/;
  static const Key subtitle = /*[1*/Key('subtitle')/*1]*/;
  static Key cellFor(int id) => /*[2*/ValueKey('cell $id')/*2]*/;
}
""",
    messageContainsAll: ['string key'],
  );

  Future<void> test_stringKeyWrittenInline() => assertDiagnosticsInRanges(r"""
import 'package:flutter/widgets.dart';
Key keyOf(int id) => /*[0*/ValueKey('row_$id')/*0]*/;
const Widget empty = SizedBox(key: /*[1*/ValueKey('empty')/*1]*/);
""");

  Future<void> test_keyOfDataWrittenInline() => assertNoDiagnostics('''
import 'package:flutter/foundation.dart';
Key keyOf(String id) => ValueKey(id);
const Key opener = ValueKey(#opener);
''');

  Future<void> test_valueThatIsNotTheRecordOfItsMember() =>
      assertDiagnosticsInRanges(
        """
$_header
class Tile {}
abstract final class TileKeys extends WidgetKeys {
  static const Key icon = /*[0*/ValueKey((TileKeys, #badge))/*0]*/;
  static const Key badge = /*[1*/ValueKey((Tile, #badge))/*1]*/;
  static const Key trailing = /*[2*/ValueKey(#trailing)/*2]*/;
}
""",
        messageContainsAll: ['must be'],
      );

  Future<void> test_oneOfTheReturnsNamesAnotherMember() =>
      assertDiagnosticsInRanges('''
$_header
abstract final class TileKeys extends WidgetKeys {
  static Key headerFor(int id) {
    if (id < 0) {
      return ValueKey((TileKeys, #headerFor, 0));
    }
    return [!ValueKey((TileKeys, #rowFor, id))!];
  }
}
''');

  Future<void> test_staticKeyOnAWidgetClass() => assertDiagnosticsInRanges(
    '''
$_header
class Tile {
  static const Key [!rootKey = ValueKey((Tile, #rootKey))!];
}
''',
    messageContainsAll: ['outside'],
  );

  Future<void> test_keysClassNotExtendingWidgetKeys() =>
      assertDiagnosticsInRanges(
        '''
$_header
abstract final class [!TileKeys!] {
  static const Key self = ValueKey((TileKeys, #self));
}
''',
        messageContainsAll: ['must extend WidgetKeys'],
      );
}
