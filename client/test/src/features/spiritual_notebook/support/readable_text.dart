import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../contrast_ratio.dart';
import 'notebook_contrast.dart';

abstract final class ReadableText {
  /// WCAG 2.x: text of 24 px, or bold text of 18.66 px, is large.
  static const double _largeTextSize = 24;
  static const double _largeBoldTextSize = 18.66;

  /// Each text under [finder] that does not reach WCAG's contrast for its
  /// size, with its ratio; icons are left out.
  static List<String> unreadableUnder(WidgetTester tester, Finder finder) => [
    for (final element
        in find
            .descendant(of: finder, matching: find.byType(RichText))
            .evaluate())
      if (element.renderObject case final RenderParagraph paragraph
          when !_isIcon(paragraph) && !_isInThemedControl(element))
        if (_ratioOf(element, paragraph) case final ratio
            when ratio < _needed(paragraph))
          '«${paragraph.text.toPlainText()}» ${ratio.toStringAsFixed(2)}',
  ];

  static bool _isIcon(RenderParagraph paragraph) =>
      paragraph.text.style?.fontFamily?.contains('Material') ?? false;

  static bool _isInThemedControl(Element element) {
    bool isInControl = false;
    element.visitAncestorElements((ancestor) {
      isInControl =
          ancestor.widget is ButtonStyleButton || ancestor.widget is RawChip;

      return !isInControl;
    });

    return isInControl;
  }

  static double _needed(RenderParagraph paragraph) {
    final style = paragraph.text.style;
    final size = style?.fontSize ?? 14;
    final bold = (style?.fontWeight ?? FontWeight.normal).value >= 700;

    return size >= _largeTextSize || (bold && size >= _largeBoldTextSize)
        ? NotebookContrast.forGraphics
        : ContrastRatio.readableTextRatio;
  }

  static double _ratioOf(Element element, RenderParagraph paragraph) {
    final color =
        paragraph.text.style?.color ??
        DefaultTextStyle.of(element).style.color ??
        Colors.black;

    return color.contrastAgainst(_surfaceUnder(element));
  }

  static Color _surfaceUnder(Element element) {
    final layers = <Color>[];
    element.visitAncestorElements((ancestor) {
      final painted = switch (ancestor.widget) {
        Material(:final color?, :final type)
            when type != MaterialType.transparency =>
          color,
        DecoratedBox(decoration: BoxDecoration(:final color?)) ||
        DecoratedBox(decoration: ShapeDecoration(:final color?)) ||
        ColoredBox(:final color) => color,
        _ => null,
      };
      if (painted != null) layers.add(painted);

      return painted == null || painted.a < 1;
    });

    return layers.reversed.fold(
      Colors.white,
      (under, layer) => Color.alphaBlend(layer, under),
    );
  }
}
