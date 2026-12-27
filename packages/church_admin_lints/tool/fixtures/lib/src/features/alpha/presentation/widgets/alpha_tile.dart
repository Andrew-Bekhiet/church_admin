import 'package:church_admin_lints_fixtures/src/core/widgets/widget_keys.dart';
import 'package:flutter/widgets.dart';

class AlphaTile extends StatelessWidget {
  // expect_lint: widget_key_value(static key outside)
  static const Key rootKey = ValueKey((AlphaTileKeys, #rootKey));

  final bool isEmpty;

  const AlphaTile({required this.isEmpty, super.key});

  @override
  Widget build(BuildContext context) => isEmpty
      // expect_lint: widget_key_value(is a string key)
      ? const SizedBox(key: ValueKey('empty'))
      : const Placeholder();
}

// expect_lint: widget_key_value(must extend WidgetKeys)
abstract final class BareTileKeys {
  static const Key self = ValueKey((BareTileKeys, #self));
}

abstract final class AlphaTileKeys extends WidgetKeys {
  static const Key self = ValueKey((AlphaTileKeys, #self));
  static const String label = 'not a key';
  // expect_lint: widget_key_value(is a string key)
  static const Key title = ValueKey('Title Key');
  // expect_lint: widget_key_value(is a string key)
  static const Key subtitle = Key('subtitle');
  // expect_lint: widget_key_value(must be)
  static const Key icon = ValueKey((AlphaTileKeys, #wrongName));
  // expect_lint: widget_key_value(must be)
  static const Key badge = ValueKey((AlphaTile, #badge));
  // expect_lint: widget_key_value(must be)
  static const Key trailing = ValueKey(#trailing);

  static Key rowFor(int id) => ValueKey((AlphaTileKeys, #rowFor, id));

  // expect_lint: widget_key_value(is a string key)
  static Key cellFor(int id) => ValueKey('cell $id');

  static Key headerFor(int id) {
    if (id < 0) {
      return ValueKey((AlphaTileKeys, #headerFor, 0));
    }
    // expect_lint: widget_key_value(must be)
    return ValueKey((AlphaTileKeys, #rowFor, id));
  }
}
