import 'package:church_admin_lints_fixtures/src/core/widgets/widget_keys.dart';

// expect_lint: widget_keys_last
abstract final class EarlyKeys extends WidgetKeys {}

class KeyedThing {}

abstract final class LateKeys extends WidgetKeys {}
