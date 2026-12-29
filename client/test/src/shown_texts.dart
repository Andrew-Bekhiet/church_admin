import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

extension ShownTexts on WidgetTester {
  /// The only text shown by the [shown] widget, which may be the text itself.
  String? textIn(Finder shown) => widget<Text>(
    find.descendant(of: shown, matching: find.byType(Text), matchRoot: true),
  ).data;

  List<String?> textsIn(Finder shown) => [
    for (final text in widgetList<Text>(
      find.descendant(of: shown, matching: find.byType(Text), matchRoot: true),
    ))
      text.data,
  ];

  String? labelIn(Finder field) => _outermostDecorationIn(field).labelText;

  String? errorIn(Finder field) => _outermostDecorationIn(field).errorText;

  String inputIn(Finder field) => widget<EditableText>(
    find.descendant(of: field, matching: find.byType(EditableText)),
  ).controller.text;

  InputDecoration _outermostDecorationIn(Finder field) =>
      widget<InputDecorator>(
        find.descendant(of: field, matching: find.byType(InputDecorator)).first,
      ).decoration;
}
