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

  Future<void> test_recordKeysPass() async {
    await assertNoDiagnostics('''
$_header
abstract final class TileKeys extends WidgetKeys {
  static const Key self = ValueKey((TileKeys, #self));
  static const String label = 'not a key';
  static Key rowFor(int id) => ValueKey((TileKeys, #rowFor, id));
}
''');
  }

  Future<void> test_stringValueKey() => assertLintAt(
    """
$_header
abstract final class TileKeys extends WidgetKeys {
  static const Key title = ValueKey('Title Key');
}
""",
    "ValueKey('Title Key')",
    messageContainsAll: ['string key'],
  );

  Future<void> test_plainStringKey() => assertLintAt(
    """
$_header
abstract final class TileKeys extends WidgetKeys {
  static const Key title = Key('title');
}
""",
    "Key('title')",
    messageContainsAll: ['string key'],
  );

  Future<void> test_stringKeyWrittenInline() => assertLintAt(
    r"""
import 'package:flutter/foundation.dart';
Key keyOf(int id) => ValueKey('row_$id');
""",
    r"ValueKey('row_$id')",
    messageContainsAll: ['string key'],
  );

  Future<void> test_keyOfDataWrittenInline() => assertNoDiagnostics('''
import 'package:flutter/foundation.dart';
Key keyOf(String id) => ValueKey(id);
const Key opener = ValueKey(#opener);
''');

  Future<void> test_recordNamingAnotherMember() => assertLintAt(
    """
$_header
abstract final class TileKeys extends WidgetKeys {
  static const Key icon = ValueKey((TileKeys, #badge));
}
""",
    'ValueKey((TileKeys, #badge))',
    messageContainsAll: ['must be'],
  );

  Future<void> test_staticKeyOnAWidgetClass() => assertLintAt(
    """
$_header
class Tile {
  static const Key rootKey = ValueKey((Tile, #rootKey));
}
""",
    'rootKey = ValueKey((Tile, #rootKey))',
    messageContainsAll: ['outside'],
  );

  Future<void> test_keysClassNotExtendingWidgetKeys() async {
    const content =
        """
$_header
abstract final class TileKeys {
  static const Key self = ValueKey((TileKeys, #self));
}
""";
    await assertDiagnostics(content, [
      lint(
        content.indexOf('TileKeys {'),
        'TileKeys'.length,
        messageContainsAll: ['must extend WidgetKeys'],
      ),
    ]);
  }
}
