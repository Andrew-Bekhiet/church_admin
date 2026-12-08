import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The texts under a widget where a «·» touches a digit: next to a digit the
/// dot reads as the Arabic zero «٠» («انضمام · ٢» reads «انضمام ٢٠»).
abstract final class DigitDots {
  static final RegExp _dotByDigit = RegExp(
    r'·[\s\u202A-\u202E\u2066-\u2069]*[0-9\u0660-\u0669]'
    r'|[0-9\u0660-\u0669][\s\u202A-\u202E\u2066-\u2069]*·',
  );

  static List<String> textsUnder(WidgetTester tester, Finder finder) => [
    for (final paragraph in tester.renderObjectList<RenderParagraph>(
      find.descendant(of: finder, matching: find.byType(RichText)),
    ))
      if (paragraph.text.toPlainText() case final text
          when text.contains(_dotByDigit))
        text,
  ];
}
