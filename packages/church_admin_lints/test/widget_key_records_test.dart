import 'package:test/test.dart';

import '../tool/src/widget_key_records.dart';

void main() {
  group('WidgetKeyRecords', () {
    const keys = WidgetKeyRecords();

    test('turns string keys into records of the class and the member', () {
      const source = r'''
import 'package:church_admin/church_admin.dart';

abstract final class CardKeys {
  static const title = Key('Card Title');
  static const Key row = ValueKey('row');
  static Key itemFor(int id) => ValueKey('item $id');
  static Key choiceFor(Choice choice) => ValueKey(choice.name);
  static Key cellFor(int row, int column) => const Key('cell');
}
''';

      expect(keys.recordedIn(source), '''
import 'package:church_admin/church_admin.dart';

abstract final class CardKeys extends WidgetKeys {
  static const title = ValueKey((CardKeys, #title));
  static const Key row = ValueKey((CardKeys, #row));
  static Key itemFor(int id) => ValueKey((CardKeys, #itemFor, id));
  static Key choiceFor(Choice choice) => ValueKey(choice.name);
  static Key cellFor(int row, int column) => ValueKey((CardKeys, #cellFor, row, column));
}
''');
    });

    test('imports WidgetKeys where the library cannot see it', () {
      const source = '''
import 'package:material_ui/material_ui.dart';

abstract final class CardKeys {}
''';

      expect(
        keys.recordedIn(source),
        startsWith(
          "import 'package:church_admin/src/core/widgets/widget_keys.dart';\n",
        ),
      );
    });

    test('leaves record keys as they are', () {
      const source = '''
abstract final class CardKeys extends WidgetKeys {
  static const title = ValueKey((CardKeys, #title));
}
''';

      expect(keys.recordedIn(source), source);
    });
  });
}
