import 'package:test/test.dart';

import '../tool/src/last_declarations.dart';

void main() {
  group('LastDeclarations', () {
    const declarations = LastDeclarations();

    test('moves dispose() with its comments below every other member', () {
      const source = '''
class Timers {
  final int count = 0;

  // The framework calls it.
  @override
  void dispose() {
    super.dispose();
  }

  /// Starts.
  void start() {}
}
''';

      expect(declarations.movedLastIn(source), '''
class Timers {
  final int count = 0;

  /// Starts.
  void start() {}

  // The framework calls it.
  @override
  void dispose() {
    super.dispose();
  }
}
''');
    });

    test('moves widget keys below every other declaration', () {
      const source = '''
abstract final class CardKeys extends WidgetKeys {}

class Card {}

abstract final class RowKeys extends WidgetKeys {}
''';

      expect(declarations.movedLastIn(source), '''
class Card {}

abstract final class RowKeys extends WidgetKeys {}

abstract final class CardKeys extends WidgetKeys {}
''');
    });

    test('leaves a file in order as it is', () {
      const source = '''
class Timers {
  void start() {}

  void dispose() {}
}

abstract final class TimersKeys extends WidgetKeys {}
''';

      expect(declarations.movedLastIn(source), source);
    });
  });
}
