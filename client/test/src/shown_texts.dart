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

  String? labelIn(Finder field) => _decorationIn(field).labelText;

  String? errorIn(Finder field) => _decorationIn(field).errorText;

  String inputIn(Finder field) => widget<EditableText>(
    find.descendant(of: field, matching: find.byType(EditableText)),
  ).controller.text;

  InputDecoration _decorationIn(Finder field) => widget<InputDecorator>(
    find.descendant(of: field, matching: find.byType(InputDecorator)),
  ).decoration;
}
