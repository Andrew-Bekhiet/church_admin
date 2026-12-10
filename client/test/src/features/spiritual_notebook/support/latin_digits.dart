import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The texts under a widget that still write a Latin digit: the notebook
/// writes its counts, times and days in Arabic-Indic digits.
abstract final class LatinDigits {
  static final RegExp _latinDigit = RegExp('[0-9]');

  static List<String> textsUnder(WidgetTester tester, Finder finder) => [
    for (final paragraph in tester.renderObjectList<RenderParagraph>(
      find.descendant(of: finder, matching: find.byType(RichText)),
    ))
      if (paragraph.text.toPlainText() case final text
          when text.contains(_latinDigit))
        text,
  ];
}
